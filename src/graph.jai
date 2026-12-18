Graph :: struct
{
    gcobject_repository: *GCObjectRepository;

    nodes: SimplePool(Node); @serialize
    pins: SimplePool(Pin); @serialize
    constants: SimplePool(Value); @serialize
    globals: [..]Variable; @serialize

    definitions: [..]*NodeDefinition;

    dirty_nodes: Table(s32, u8);
    has_local_modifications: bool;
}

Node :: struct
{
    graph: *Graph;

    id: s32; @serialize
    definition_id: u32; @serialize
    position: Vector2; @serialize
    first_in_pin: s32 = -1; @serialize
    first_out_pin: s32 = -1; @serialize

    // data cache
    definition: *NodeDefinition;

    // draw cache
    size: Vector2;
}

PinDirection :: enum u8
{
    IN;
    OUT;
}

Pin :: struct
{
    graph: *Graph;

    id: s32; @serialize
    node: s32 = -1; @serialize
    next_pin: s32 = -1; @serialize
    target_pin: s32 = -1; @serialize
    next_target_pin: s32 = -1; @serialize
    constant: s32 = -1; @serialize

    // data cache
    previous_target_pin: s32 = -1;
    definition: PinDefinition; @serialize // this is part of the cache, but we could use this after serialization to solve incoherent state later
    direction: PinDirection;

    // draw cache
    position: Vector2;
    constant_field_imgui_width: float;
}

Variable :: struct
{
    name: StringHash; @serialize
    constant_index: s32; @serialize

    get_definition: *GetGlobalDefinition;
    set_definition: *SetGlobalDefinition;
}

graph_shutdown :: (graph: *Graph)
{
    pool_reset(*graph.nodes);
    pool_reset(*graph.pins);
    table_reset_and_free(*graph.dirty_nodes);
    array_reset(*graph.globals);
}

graph_save :: (graph: *Graph, path: string) -> bool
{
    serializer: JsonSerializer;

    serializer_begin(*serializer, .WRITE);
    if !graph_serialize(*serializer, graph) return false;
    serializer_end(*serializer);

    if !json_serializer_write_json_file(*serializer, path) return false;
    return true;
}

graph_load :: (graph: *Graph, path: string) -> bool
{
    serializer: JsonSerializer;
    if !json_serializer_open_json_file(*serializer, path) return false;

    serializer_begin(*serializer, .READ);
    if !graph_serialize(*serializer, graph) return false;
    serializer_end(*serializer);

    return true;
}

#add_context gcobject_repository: *GCObjectRepository;
graph_serialize :: (serializer: *Serializer, graph: *Graph) -> bool
{
    ctx: #Context = context;
    ctx.gcobject_repository = graph.gcobject_repository;
    push_context ctx
    {
        if !serialize(serializer, graph) return false;
        if serializer.mode == .READ
        {
            clear_graph_node_definitions(graph);
            register_globals_definitions(graph);

            for node: graph.nodes
            {
                node.graph = graph;
                refresh_data_cache(node);
                mark_draw_cache_dirty(node);
            }

            for pin: graph.pins
            {
                if pin.next_target_pin >= 0
                {
                    next_pin: = get_pin(graph, pin.next_target_pin);
                    next_pin.previous_target_pin = pin.id;
                }
            }
        }
        graph.has_local_modifications = false;
    }

    return true;
}

add_node :: (graph: *Graph, definition: *NodeDefinition, position: Vector2) -> *Node
{
    assert(graph != null);
    assert(definition != null);

    node, id: = pool_add(*graph.nodes);
    node.graph = graph;
    node.id = id;
    node.definition_id = definition.id;
    node.position = position;

    for pin: definition.in_pins { add_pin(node, pin, .IN); }
    for pin: definition.out_pins { add_pin(node, pin, .OUT); }

    refresh_data_cache(node);
    mark_draw_cache_dirty(node);
    mark_graph_modified(graph);

    return node;
}

can_pins_connect :: (a: *Pin, b: *Pin) -> bool
{
    if a == null return false;
    if b == null return false;
    if a.node == b.node return false;
    if a.direction == b.direction return false;
    if a.definition.kind == .VALUE && b.definition.kind == .WILDCARD return true;
    if b.definition.kind == .VALUE && a.definition.kind == .WILDCARD return true;
    if a.definition.kind != b.definition.kind return false;
    if a.definition.type != b.definition.type return false;
    if can_have_multiple_targets(a) && can_have_multiple_targets(b) return false; // I don't think this will ever make sense, but it is impossible to represent with the current intrusive list model

    return true;
}

are_pins_connected :: (a: *Pin, b: *Pin) -> bool
{
    return a.target_pin == b.id || b.target_pin == a.id;
}

can_have_multiple_targets :: (pin: *Pin) -> bool
{
    if pin.definition.kind == .EXEC && pin.direction == .IN return true;
    if pin.definition.kind == .VALUE && pin.direction == .OUT return true;
    return false;
}

connect_pins :: (a: *Pin, b: *Pin) -> bool
{
    if !can_pins_connect(a, b) return false;
    if are_pins_connected(a, b) return true;

    if !can_have_multiple_targets(a) && !can_have_multiple_targets(b)
    {
        clear_pin(a, .ALL);
        clear_pin(b, .ALL);

        a.target_pin = b.id;
        b.target_pin = a.id;
        assert(a.next_target_pin < 0);
        assert(b.next_target_pin < 0);
    }
    else
    {
        many_pin: = a;
        one_pin: = b;
        if can_have_multiple_targets(b)
        {
            many_pin = b;
            one_pin = a;
        }

        clear_pin(one_pin, .ALL);
        clear_pin(many_pin, .CONSTANT);

        one_pin.target_pin = many_pin.id;

        last_target_pin_id: = many_pin.target_pin;
        last_target_pin: *Pin; 
        while last_target_pin_id >= 0
        {
            last_target_pin = get_pin(a.graph, last_target_pin_id);
            last_target_pin_id = last_target_pin.next_target_pin;
        }
        if last_target_pin == null
        {
            many_pin.target_pin = one_pin.id;
        }
        else
        {
            last_target_pin.next_target_pin = one_pin.id;
            one_pin.previous_target_pin = last_target_pin.id;
        }
    }

    mark_draw_cache_dirty(a);
    mark_draw_cache_dirty(b);
    mark_graph_modified(a.graph);

    return true;
}

ClearPinFlags :: enum_flags
{
    CONNECTION;
    CONSTANT;
    ALL :: CONNECTION|CONSTANT;
}

clear_pin :: (pin: *Pin, flags: ClearPinFlags = .CONNECTION)
{
    if flags & .CONNECTION && pin.target_pin >= 0
    {
        assert(pin.constant < 0);

        // Target pins
        target_pin_id: = pin.target_pin;
        while target_pin_id >= 0
        {
            target_pin: = pool_get(*pin.graph.pins, target_pin_id);

            if target_pin.target_pin == pin.id
            {
                target_pin.target_pin = pin.next_target_pin;
            }

            if target_pin.definition.kind == .VALUE && target_pin.direction == .IN
            {
                add_constant(target_pin);
            }

            target_pin_id = target_pin.next_target_pin;
            target_pin.next_target_pin = -1;
            target_pin.previous_target_pin = -1;

            mark_draw_cache_dirty(target_pin);
        }

        // Patch siblings list
        previous_target_pin: = get_pin(pin.graph, pin.previous_target_pin);
        next_target_pin: = get_pin(pin.graph, pin.next_target_pin);

        if previous_target_pin != null
        {
            previous_target_pin.next_target_pin = pin.next_target_pin;
        }
        if next_target_pin != null
        {
            next_target_pin.previous_target_pin = pin.previous_target_pin;
        }

        pin.target_pin = -1;
        pin.previous_target_pin = -1;
        pin.next_target_pin = -1;
        if !(flags & .CONSTANT) && pin.definition.kind == .VALUE && pin.direction == .IN
        {
            add_constant(pin);
        }
    }

    if flags & .CONSTANT
    {
        remove_constant(pin);
    }

    mark_draw_cache_dirty(pin);
    mark_graph_modified(pin.graph);
}

remove_node :: (node: *Node)
{
    remove_pins :: (graph: *Graph, first_pin: s32)
    {
        pin_id: = first_pin;
        while pin_id >= 0
        {
            pin: = pool_get(*graph.pins, pin_id);
            pin_id = pin.next_pin;
            clear_pin(pin, .ALL);
        }

        pin_id = first_pin;
        while pin_id >= 0
        {
            pin: = pool_get(*graph.pins, pin_id);
            pin_id = pin.next_pin;
            pool_remove(*graph.pins, pin.id);
        }

    }

    graph: = node.graph;
    remove_pins(node.graph, node.first_in_pin);
    remove_pins(node.graph, node.first_out_pin);

    table_remove(*node.graph.dirty_nodes, node.id);
    pool_remove(*node.graph.nodes, node.id);
    mark_graph_modified(graph);
}

remove_node :: (graph: *Graph, node_id: s32)
{
    remove_node(pool_get(*graph.nodes, node_id));
}

get_node :: (graph: *Graph, id: s32) -> *Node
{
    return pool_get(*graph.nodes, id);
}

get_pin :: (graph: *Graph, id: s32) -> *Pin
{
    return pool_get(*graph.pins, id);
}

get_pin :: (node: *Node, direction: PinDirection, index: u32) -> *Pin
{
    assert(node != null);
    pin_id: = ifx direction == .IN then node.first_in_pin else node.first_out_pin;
    i: = 0;
    while pin_id >= 0
    {
        pin: = get_pin(node.graph, pin_id);
        if i == index return pin;
        pin_id = pin.next_pin;
        i += 1;
    }
    assert(false);
    return null;
}

get_constant :: (graph: *Graph, id: s32) -> *Value
{
    return pool_get(*graph.constants, id);
}

node_name :: (node: *Node) -> string
{
    assert(node != null);
    if node.definition == null return "";
    return node.definition.name.str;
}

mark_draw_cache_dirty :: (node: *Node)
{
    table_set(*node.graph.dirty_nodes, node.id, 0);
}

mark_draw_cache_dirty :: (pin: *Pin)
{
    mark_draw_cache_dirty(get_node(pin.graph, pin.node));
}

mark_graph_modified :: (graph: *Graph)
{
    graph.has_local_modifications = true;
}

merge_graphs :: (destination_graph: *Graph, source_graph: *Graph) -> []s32
{
    nodes: [..]s32;
    nodes.allocator = temporary_allocator;
    for node: source_graph.nodes
    {
        array_add(*nodes, node.id);
    }
    return copy_nodes(destination_graph, source_graph, nodes);
}

copy_nodes :: (destination_graph: *Graph, source_graph: *Graph, nodes :[]s32) -> []s32
{
    if nodes.count == 0 return .[];

    pin_lookup: Table(s32, s32);
    pin_lookup.allocator = temporary_allocator;

    new_nodes: [..]s32;
    new_nodes.allocator = temporary_allocator;

    copy_pins :: (source_node: *Node, destination_node: *Node, first_source_pin: s32, first_target_pin: *s32, pin_lookup: *Table(s32,s32))
    {
        pin_id: = first_source_pin;
        previous_pin_id: s32 = -1;
        while pin_id >= 0
        {
            pin: = get_pin(source_node.graph, pin_id);
            new_pin, new_pin_id: = pool_add(*destination_node.graph.pins);
            new_pin.* = pin;
            new_pin.graph = destination_node.graph;
            new_pin.id = new_pin_id;
            new_pin.node = destination_node.id;
            new_pin.next_pin = -1;
            if pin.constant >= 0
            {
                new_pin.constant = add_constant(destination_node.graph, get_constant(source_node.graph, pin.constant));
            }
            if previous_pin_id < 0
            {
                first_target_pin.* = new_pin_id;
            }
            else
            {
                previous_pin: = get_pin(destination_node.graph, previous_pin_id);
                previous_pin.next_pin = new_pin_id;
            }

            table_add(pin_lookup, pin.id, new_pin_id);

            pin_id = pin.next_pin;
            previous_pin_id = new_pin.id;
        }
    }

    // copy stuff
    for source_node_id: nodes
    {
        source_node: = get_node(source_graph, source_node_id);

        new_node, new_node_id: = pool_add(*destination_graph.nodes);
        new_node.* = source_node;
        new_node.graph = destination_graph;
        new_node.id = new_node_id;
        new_node.first_in_pin = -1;
        new_node.first_out_pin = -1;

        copy_pins(source_node, new_node, source_node.first_in_pin, *new_node.first_in_pin, *pin_lookup);
        copy_pins(source_node, new_node, source_node.first_out_pin, *new_node.first_out_pin, *pin_lookup);

        mark_draw_cache_dirty(new_node);
        array_add(*new_nodes, new_node_id);
    }

    // resolve pin ids
    for destination_pin_id, source_pin_id: pin_lookup
    {
        destination_pin: = get_pin(destination_graph, destination_pin_id);
        if destination_pin.target_pin >= 0
        {
            success, value: = table_find(*pin_lookup, destination_pin.target_pin);
            destination_pin.target_pin = ifx success then value else -1;
        }

        // Resolve next target and fix holes in intrusive list
        if destination_pin.next_target_pin >= 0
        {
            source_pin: = get_pin(source_graph, source_pin_id);
            source_next_target_pin_id: = source_pin.next_target_pin;
            destination_pin.next_target_pin = -1;
            while source_next_target_pin_id >= 0
            {
                success, value: = table_find(*pin_lookup, source_next_target_pin_id);
                if success
                {
                    destination_pin.next_target_pin = value;
                    break;
                }
                source_next_target_pin: = get_pin(source_graph, source_next_target_pin_id);
                source_next_target_pin_id = source_next_target_pin.next_target_pin;
            }
        }

        // insert constants on broken value connections
        if destination_pin.direction == .IN &&
            destination_pin.definition.kind == .VALUE &&
            destination_pin.target_pin < 0 &&
            destination_pin.constant < 0
        {
            add_constant(destination_pin);
        }
    }

    mark_graph_modified(destination_graph);
    return new_nodes;
}

add_global :: (graph: *Graph, name: string, value: Value)
{
    defer mark_graph_modified(graph);

    hash: = string_hash(name);

    for *variable: graph.globals
    {
        if hash == variable.name
        {
            remove_constant(graph, variable.constant_index);
            variable.constant_index = add_constant(graph, value);
            reset_variable_definitions(graph, variable);
            return;
        }
    }
    array_add(*graph.globals, .{
        name = hash,
        constant_index = add_constant(graph, value),
    });

    reset_variable_definitions(graph, array_back(graph.globals));
    mark_graph_modified(graph);
}

remove_global :: (graph: *Graph, index: s64)
{
    if index < 0 || index >= graph.globals.count return;
    variable: = *graph.globals[index];

    unregister_graph_node_definition(graph, variable.set_definition);
    shutdown_node_definition(variable.set_definition);
    free(variable.set_definition);

    unregister_graph_node_definition(graph, variable.get_definition);
    shutdown_node_definition(variable.get_definition);
    free(variable.get_definition);

    array_ordered_remove_by_index(*graph.globals, index);
    mark_graph_modified(graph);
}

does_global_exists :: (graph: *Graph, name: string) -> bool
{
    hash: = string_hash(name);

    for *variable: graph.globals
    {
        if hash == variable.name
        {
            return true;
        }
    }
    return false;
}

refresh_data_cache :: (node: *Node)
{
    node.definition = get_node_definition(node.definition_id);

    traverse_pins :: (node: *Node, first_index: s32, direction: PinDirection)
    {
        pin_id: = first_index;
        i: s32 = 0;
        while pin_id >= 0
        {
            pin: = pool_get(*node.graph.pins, pin_id);
            refresh_data_cache(node, pin, direction, i);

            pin_id = pin.next_pin;
            i += 1;
        }
    }
    traverse_pins(node, node.first_in_pin, .IN);
    traverse_pins(node, node.first_out_pin, .OUT);
}


SetGlobalDefinition :: struct
{
    #as using base: NodeDefinition;
    type = type_info(SetGlobalDefinition);

    variable_name: StringHash;
    variable_default_value: Value;

    add_pins = (d: *NodeDefinition)
    {
        definition: = d.(*SetGlobalDefinition);

        exec_pin(d, .IN);
        value_pin(d, .IN, "value", definition.variable_default_value);

        exec_pin(d, .OUT);
    }

    compile = (c: *Compiler, d:*NodeDefinition)
    {
        definition: = d.(*SetGlobalDefinition);

        name_index: = get_or_add_constant(c.chunk, string_value(definition.variable_name.str, c.gcobject_repository));
        evaluate_in_pin(c, 1);
        emit_instruction(c, .SET_GLOBAL, name_index);
        compile_out_pin(c, 0);
    }
}

GetGlobalDefinition :: struct
{
    #as using base: NodeDefinition;
    type = type_info(SetGlobalDefinition);

    variable_name: StringHash;
    variable_default_value: Value;

    add_pins = (d: *NodeDefinition)
    {
        definition: = d.(*SetGlobalDefinition);

        value_pin(d, .OUT, "", definition.variable_default_value);
    }

    compile = (c: *Compiler, d:*NodeDefinition)
    {
        definition: = d.(*SetGlobalDefinition);

        name_index: = get_or_add_constant(c.chunk, string_value(definition.variable_name.str, c.gcobject_repository));
        emit_instruction(c, .GET_GLOBAL, name_index);
    }
}

register_globals_definitions :: (graph: *Graph)
{
    for *variable: graph.globals
    {
        reset_variable_definitions(graph, variable);
    }
}

reset_variable_definitions :: (graph: *Graph, variable: *Variable)
{
    old_set_definition: = variable.set_definition;
    old_get_definition: = variable.get_definition;

    if old_set_definition != null
    {
        assert(old_get_definition != null);
        unregister_graph_node_definition(graph, old_set_definition);
        unregister_graph_node_definition(graph, old_get_definition);
    }

    constant: = get_constant(graph, variable.constant_index);
    assert(constant != null);

    set: = New(SetGlobalDefinition);
    set.variable_name = variable.name;
    set.variable_default_value = constant.*;
    initialize_node_definition(tprint("Set %", variable.name.str), set);
    register_graph_node_definition(graph, set);
    variable.set_definition = set;

    get: = New(GetGlobalDefinition);
    get.variable_name = variable.name;
    get.variable_default_value = constant.*;
    initialize_node_definition(tprint("Get %", variable.name.str), get);
    register_graph_node_definition(graph, get);
    variable.get_definition = get;

    if old_set_definition != null
    {
        for node: graph.nodes
        {
            if node.definition_id == old_set_definition.id
            {
                node.definition_id = set.id;
                refresh_data_cache(node);
                mark_draw_cache_dirty(node);
            }
            else if node.definition_id == old_get_definition.id
            {
                node.definition_id = get.id;
                refresh_data_cache(node);
                mark_draw_cache_dirty(node);
            }
        }

        shutdown_node_definition(old_set_definition);
        free(old_set_definition);

        shutdown_node_definition(old_get_definition);
        free(old_get_definition);
    }
}

register_graph_node_definition :: (using graph: *Graph, definition: *NodeDefinition)
{
    array_add(*graph.definitions, definition);
    table_add(*node_definition_by_id, definition.id, definition);
}

unregister_graph_node_definition :: (using graph: *Graph, definition: *NodeDefinition)
{
    array_unordered_remove_by_value(*graph.definitions, definition);
    table_remove(*node_definition_by_id, definition.id);
}

clear_graph_node_definitions :: (using graph: *Graph)
{
    for definition: definitions
    {
        table_remove(*node_definition_by_id, definition.id);
        shutdown_node_definition(definition);
        free(definition);
    }
    definitions.count = 0;

    for *variable: globals
    {
        variable.set_definition = null;
        variable.get_definition = null;
    }
}

#scope_file

add_pin :: (node: *Node, definition: PinDefinition, direction: PinDirection) -> *Pin
{
    pin, id: = pool_add(*node.graph.pins);
    pin.graph = node.graph;
    pin.id = id;
    pin.node = node.id;
    pin.direction = direction;
    pin.definition = definition;

    if direction == .IN && definition.kind == .VALUE
    {
        add_constant(pin);
    }

    first_ptr: *s32;
    if direction ==
    {
        case .IN; first_ptr = *node.first_in_pin;
        case .OUT; first_ptr = *node.first_out_pin;
    }

    if first_ptr.* < 0
    {
        first_ptr.* = id;
    }
    else
    {
        pin_id: = first_ptr.*;
        pin: *Pin;
        while pin_id >= 0
        {
            pin = pool_get(*node.graph.pins, pin_id);
            pin_id = pin.next_pin;
        }
        pin.next_pin = id;
    }
    mark_graph_modified(node.graph);

    return pin;
}

refresh_data_cache :: (parent: *Node, pin: *Pin, direction: PinDirection, index: s32)
{
    assert(parent != null);
    assert(pin != null);
    assert(pin.node == parent.id);

    pin.graph = parent.graph;
    pin.direction = direction;
    pin.definition = .{};
    if parent.definition != null
    {
        definitions: []PinDefinition = ifx direction == .IN then parent.definition.in_pins else parent.definition.out_pins;
        if index >= 0 && index < definitions.count
        {
            pin.definition = definitions[index];
        }
    }
}

add_constant :: (graph: *Graph, value: Value) -> s32
{
    constant, id: = pool_add(*graph.constants);
    constant.* = value;
    mark_graph_modified(graph);
    return id;
}

add_constant :: (graph: *Graph, value: StringHash) -> s32
{
    constant, id: = pool_add(*graph.constants);
    constant.* = string_value(value.str, graph.gcobject_repository);
    mark_graph_modified(graph);
    return id;
}

add_constant :: (pin: *Pin)
{
    if pin.constant >= 0 return;

    if pin.definition.type == .STRING
    {
        pin.constant = add_constant(pin.graph, pin.definition.default_string_value);
    }
    else
    {
        pin.constant = add_constant(pin.graph, pin.definition.default_value);
    }
}

remove_constant :: (graph: *Graph, index: s32)
{
    pool_remove(*graph.constants, index);
    mark_graph_modified(graph);
}

remove_constant :: (pin: *Pin)
{
    if pin.constant < 0 return;
    assert(pin.target_pin < 0);

    remove_constant(pin.graph, pin.constant);
    pin.constant = -1;
}

#import "Hash_Table";
#import "Hash";
#import "String";
