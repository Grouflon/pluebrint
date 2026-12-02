NODE_ROUNDING :: 1;
NODE_HEADER_HEIGHT :: 2.0;
NODE_X_PADDING :: 0.8;
NODE_Y_PADDING :: 1.0;
NODE_MIN_WIDTH :: 4;
NODE_COLUMN_MARGIN :: 0.8;
PIN_RADIUS :: 0.4;
PIN_LINE_HEIGHT :: 1.5;
PIN_TEXT_MARGIN :: 0.4;
PIN_CONSTANT_MARGIN :: 0.1;

Graph :: struct
{
    nodes: SimplePool(Node); @serialize
    pins: SimplePool(Pin); @serialize
    constants: SimplePool(Value); @serialize

    dirty_nodes: Table(s32, u8);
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

PinKind :: enum u8
{
    EXEC;
    VALUE;
}

ValueType :: enum u8
{
    NONE;
    BOOL;
    INTEGER;
    FLOAT;
}

Pin :: struct
{
    graph: *Graph;

    id: s32; @serialize
    node: s32 = -1; @serialize
    next_pin: s32 = -1; @serialize
    target_pin: s32 = -1; @serialize
    constant: s32 = -1; @serialize

    // data cache
    definition: PinDefinition; @serialize // this is part of the cache, but we could use this after serialization to solve incoherent state later
    direction: PinDirection;

    // draw cache
    position: Vector2;
    constant_field_imgui_width: float;
}

Value :: union type: ValueType
{ 
    .NONE    ,, none: void;
    .BOOL    ,, boolean: bool;
    .INTEGER ,, integer: s32;
    .FLOAT   ,, _float: float;
}

PinDefinition :: struct
{
    kind: PinKind; @serialize
    type: ValueType; @serialize
    name: StringHash; @serialize

    default_value: Value;
    name_width: float;
}

NodeDefinition :: struct
{
    id: u32;
    name: StringHash;
    in_pins: [..]PinDefinition;
    out_pins: [..]PinDefinition;
    compile_function: CompileFunction;
    
    name_width: float;
}

default_definition : NodeDefinition;
node_definitions: [..]*NodeDefinition;
node_definition_by_id: Table(u32, *NodeDefinition);

graph_shutdown :: (graph: *Graph)
{
    pool_reset(*graph.nodes);
    pool_reset(*graph.pins);
    table_reset_and_free(*graph.dirty_nodes);
}

graph_save :: (graph: *Graph, path: string) -> bool
{
    serializer: JsonSerializer;

    serializer_begin(*serializer, .WRITE);
    if !serialize(*serializer, graph) return false;
    serializer_end(*serializer);

    if !json_serializer_write_json_file(*serializer, path) return false;
    return true;
}

graph_load :: (graph: *Graph, path: string) -> bool
{
    serializer: JsonSerializer;
    if !json_serializer_open_json_file(*serializer, path) return false;

    serializer_begin(*serializer, .READ);
    if !serialize(*serializer, graph) return false;
    serializer_end(*serializer);

    for node: graph.nodes
    {
        node.graph = graph;
        refresh_data_cache(node);
        mark_draw_cache_dirty(node);
    }

    for pin: graph.pins
    {
        assert(pin.graph != null, "orphan pins in the graph");
        assert(pin.node >= 0, "orphan pins in the graph");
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

    return node;
}

can_pins_connect :: (a: *Pin, b: *Pin) -> bool
{
    if a == null return false;
    if b == null return false;
    if a.node == b.node return false;
    if a.direction == b.direction return false;
    if a.definition.kind != b.definition.kind return false;
    if a.definition.type != b.definition.type return false;

    return true;
}

connect_pins :: (a: *Pin, b: *Pin) -> bool
{
    if !can_pins_connect(a, b) return false;
    if a.target_pin == b.id return true;

    clear_pin(a, .ALL);
    clear_pin(b, .ALL);

    a.target_pin = b.id;
    b.target_pin = a.id;

    mark_draw_cache_dirty(a);
    mark_draw_cache_dirty(b);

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
        target_pin: = pool_get(*pin.graph.pins, pin.target_pin);

        target_pin.target_pin = -1;
        if target_pin.definition.kind == .VALUE && target_pin.direction == .IN
        {
            add_constant(target_pin);
        }

        pin.target_pin = -1;
        if !(flags & .CONSTANT) && pin.definition.kind == .VALUE && pin.direction == .IN
        {
            add_constant(pin);
        }
        mark_draw_cache_dirty(target_pin);
    }

    if flags & .CONSTANT
    {
        remove_constant(pin);
    }

    mark_draw_cache_dirty(pin);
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

    remove_pins(node.graph, node.first_in_pin);
    remove_pins(node.graph, node.first_out_pin);

    table_remove(*node.graph.dirty_nodes, node.id);
    pool_remove(*node.graph.nodes, node.id);
}

remove_node :: (graph: *Graph, node_id: s32)
{
    remove_node(pool_get(*graph.nodes, node_id));
}

register_node_definition :: (name: string, in_pins: []PinDefinition, out_pins: []PinDefinition, compile_function: CompileFunction) -> *NodeDefinition
{
    definition: = New(NodeDefinition);
    definition.name = string_hash(name);
    definition.name_width = imgui_text_width(name);
    definition.compile_function = compile_function;

    for pin: in_pins { array_add(*definition.in_pins, pin); }
    for pin: out_pins { array_add(*definition.out_pins, pin); }

    // Compute id (hash of name + all pin types)
    // hashed memory layout:
    // name_hash(32) | in_pins: [pin_kind(8)|pin_type(8)] | spacing(8) | out_pins: [pin_kind(8)|pin_type(8)]
    buffer_size: = 4 + 1 + (in_pins.count + out_pins.count) * 2;
    buffer: *u8 = talloc(buffer_size);
    memcpy(buffer, *definition.name.hash, 4);
    for pin, i: definition.in_pins {
        buffer[4 + (i*2)] = xx pin.kind;
        buffer[4 + (i*2)+1] = xx pin.type;
    }
    buffer[4 + in_pins.count*2] = 255;
    for pin, i: definition.out_pins {
        buffer[4 + 1 + ((in_pins.count+i)*2)] = xx pin.kind;
        buffer[4 + 1 + ((in_pins.count+i)*2)+1] = xx pin.type;
    }
    definition.id = sdbm_hash(buffer, buffer_size);

    array_add(*node_definitions, definition);
    table_add(*node_definition_by_id, definition.id, definition);
    return definition;
}

get_node_definition :: (id: u32) -> *NodeDefinition
{
    found, definition: = table_find(*node_definition_by_id, id);
    if !found definition = *default_definition;
    return definition;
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

exec_pin :: (name: string = "") -> PinDefinition
{
    return .{.EXEC, .NONE, string_hash(name), .{}, imgui_text_width(name)};
}

float_pin :: (name: string = "", default_value: float = 0.0) -> PinDefinition
{
    return .{.VALUE, .FLOAT, string_hash(name), float_value(default_value), imgui_text_width(name)};
}

float_value :: (value: float) -> Value
{
    return .{ type = .FLOAT, _float = value };
}

node_name :: (node: *Node) -> string
{
    assert(node != null);
    if node.definition == null return "";
    return node.definition.name.str;
}

imgui_to_canvas :: (value: float) -> float { return value / 16.0; }

graph_value_to_string :: (value: Value) -> string
{
    if value.type ==
    {
        case .FLOAT; return tprint("%", FormatFloat.{ value = value._float, zero_removal = .ONE_ZERO_AFTER_DECIMAL });
    }
    return "";
}

string_to_graph_value :: (type: ValueType, str: string) -> bool, Value
{
    if type ==
    {
        case .FLOAT;
        {
            push_allocator(temporary_allocator);
            success, values: = scan("%f", str);
            if success return true, .{ type = .FLOAT, _float = values[0].value_pointer.(*float).* };
        }
    }
    return false, .{ type = type };
}

mark_draw_cache_dirty :: (node: *Node)
{
    table_set(*node.graph.dirty_nodes, node.id, 0);
}

mark_draw_cache_dirty :: (pin: *Pin)
{
    mark_draw_cache_dirty(get_node(pin.graph, pin.node));
}

refresh_draw_cache :: (node: *Node)
{
    pins_refresh_draw_cache :: (graph: *Graph, first_pin: s32, start_position: Vector2)
    {
        pin_id: = first_pin;
        i: = 0;
        while pin_id >= 0
        {
            pin: = get_pin(graph, pin_id);
            pin.position = start_position + .{0, -PIN_LINE_HEIGHT * i};
            pin_id = pin.next_pin;
            i += 1;
        }
    }

    compute_column_size :: (graph: *Graph, first_pin: s32) -> count: s32, max_width: float
    {
        style: = ImGui.GetStyle();
        i: s32 = 0;
        pin_id: = first_pin;
        max_width: = 0.0;
        while pin_id >= 0
        {
            pin: = get_pin(graph, pin_id);

            width: = pin.definition.name_width;
            if pin.constant >= 0
            {
                constant: = get_constant(graph, pin.constant);
                pin.constant_field_imgui_width = ImGui.CalcTextSize(temp_c_string(graph_value_to_string(constant))).x + style.FramePadding.x * 2.0;
                width += PIN_CONSTANT_MARGIN + imgui_to_canvas(pin.constant_field_imgui_width);
            }
            else
            {
                pin.constant_field_imgui_width = 0;
            }

            max_width = max(max_width, width);
            pin_id = pin.next_pin;
            i += 1;
        }
        return i, (max_width + PIN_RADIUS * 2.0 + PIN_TEXT_MARGIN);
    }

    node_width: float = NODE_MIN_WIDTH;
    node_width = max(node_width, node.definition.name_width + 2 * NODE_X_PADDING);

    base_y: = node.position.y - NODE_HEADER_HEIGHT - NODE_Y_PADDING;
    x_padding: = NODE_X_PADDING + PIN_RADIUS;

    left_column_count, left_column_width: = compute_column_size(node.graph, node.first_in_pin);
    right_column_count, right_column_width: = compute_column_size(node.graph, node.first_out_pin);

    node_width = max(node_width, left_column_width + NODE_COLUMN_MARGIN + right_column_width + 2 * NODE_X_PADDING);

    node.size = .{ node_width, NODE_HEADER_HEIGHT + NODE_Y_PADDING * 2.0 + PIN_LINE_HEIGHT * (max(left_column_count, right_column_count, 1)-1) };

    pins_refresh_draw_cache(node.graph, node.first_in_pin, .{ node.position.x + x_padding, base_y });
    pins_refresh_draw_cache(node.graph, node.first_out_pin, .{ node.position.x + node_width - x_padding, base_y });
}

#scope_file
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
        pin.constant = add_constant(node.graph, definition.default_value);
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
    return id;
}

add_constant :: (pin: *Pin)
{
    if pin.constant >= 0 return;
    pin.constant = add_constant(pin.graph, pin.definition.default_value);
}

remove_constant :: (graph: *Graph, index: s32)
{
    pool_remove(*graph.constants, index);
}

remove_constant :: (pin: *Pin)
{
    if pin.constant < 0 return;
    assert(pin.target_pin < 0);

    remove_constant(pin.graph, pin.constant);
    pin.constant = -1;
}

imgui_text_width :: inline (text: string) -> float { return imgui_to_canvas(ImGui.CalcTextSize(text).x); }

#import "Hash_Table";
#import "Hash";
#import "String";
