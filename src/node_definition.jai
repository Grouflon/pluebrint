default_definition : NodeDefinition;
node_definitions: [..]*NodeDefinition;
node_definition_by_id: Table(u32, *NodeDefinition);

CompileFunction :: #type (compiler: *Compiler, definition: *NodeDefinition);
AddPinDefinitionsFunction :: #type (definition: *NodeDefinition);

NodeDefinition :: struct
{
    type: *Type_Info_Struct;

    id: u32;
    name: StringHash;
    in_pins: [..]PinDefinition;
    out_pins: [..]PinDefinition;

    add_pins: AddPinDefinitionsFunction;
    compile: CompileFunction;
    
    // draw cache
    name_width: float;
}

PinKind :: enum u8
{
    EXEC;
    VALUE;
    WILDCARD;
}

PinDefinition :: struct
{
    kind: PinKind; @serialize
    type: ValueType; @serialize
    name: StringHash; @serialize

    default_value: Value;
    default_string_value: StringHash;
    name_width: float;
}

register_global_node_definition :: (name: string, definition: *NodeDefinition, category: string = "", aliases: []string = .[])
{
    array_add(*node_definitions, definition);
    table_add(*node_definition_by_id, definition.id, definition);
}

create_global_node_definition :: (name: string, add_pins: AddPinDefinitionsFunction = null, compile: CompileFunction = null, category: string = "", aliases: []string = .[]) -> *NodeDefinition
{
    definition: = New(NodeDefinition);
    definition.compile = compile;
    definition.add_pins = add_pins;
    initialize_node_definition(name, definition);

    register_global_node_definition(name, definition, category, aliases);
    return definition;
}

unregister_global_node_definition :: (definition: *NodeDefinition)
{
    array_unordered_remove_by_value(*node_definitions, definition);
    table_remove(*node_definition_by_id, definition.id);
}

initialize_node_definition :: (name: string, definition: *NodeDefinition)
{
    definition.name = string_hash(name);

    if definition.add_pins != null
    {
        definition.add_pins(definition);
    }

    // Compute id (hash of name + all pin types)
    // hashed memory layout:
    // name_hash(32) | in_pins: [pin_kind(8)|pin_type(8)] | spacing(8) | out_pins: [pin_kind(8)|pin_type(8)]
    buffer_size: = 4 + 1 + (definition.in_pins.count + definition.out_pins.count) * 2;
    buffer: *u8 = talloc(buffer_size);
    memcpy(buffer, *definition.name.hash, 4);
    for pin, i: definition.in_pins {
        buffer[4 + (i*2)] = xx pin.kind;
        buffer[4 + (i*2)+1] = xx pin.type;
    }
    buffer[4 + definition.in_pins.count*2] = 255;
    for pin, i: definition.out_pins {
        buffer[4 + 1 + ((definition.in_pins.count+i)*2)] = xx pin.kind;
        buffer[4 + 1 + ((definition.in_pins.count+i)*2)+1] = xx pin.type;
    }
    definition.id = sdbm_hash(buffer, buffer_size);

    refresh_definition_draw_cache(definition); // couples nodes definitions with imgui, maybe we should just flag it and refresh it in the editor
}

shutdown_node_definition :: (definition: *NodeDefinition)
{
    array_reset(*definition.in_pins);
    array_reset(*definition.out_pins);
}

get_node_definition :: (id: u32) -> *NodeDefinition
{
    found, definition: = table_find(*node_definition_by_id, id);
    if !found definition = *default_definition;
    return definition;
}

definition_signature :: (definition: *NodeDefinition) -> string
{
    push_allocator(temporary_allocator);
    builder: String_Builder;

    append(*builder, definition.name.str);
    if definition.in_pins.count > 0
    {
        append(*builder, " (");
        i: = 0;
        for pin_definition: definition.in_pins
        {
            if pin_definition.kind != .VALUE continue;
            if i != 0 append(*builder, ",");
            append(*builder, value_type_to_string(pin_definition.type));
            i += 1;
        }
        append(*builder, ")");
    }
    return builder_to_string(*builder);
}

exec_pin :: (definition: *NodeDefinition, direction: PinDirection, name: string = "")
{
    add_pin_definition(definition, direction, .{ kind = .EXEC, name = string_hash(name)});
}

value_pin :: (definition: *NodeDefinition, direction: PinDirection, name: string = "", default_value: Value = .{})
{
    if #complete default_value.type ==
    {
        case .NONE; add_pin_definition(definition, direction, .{ kind = .VALUE, type = .NONE, name = string_hash(name), default_value = default_value });
        case .BOOL; bool_pin(definition, direction, name, default_value.boolean);
        case .INTEGER; int_pin(definition, direction, name, default_value.integer);
        case .FLOAT; float_pin(definition, direction, name, default_value._float);
        case .STRING; string_pin(definition, direction, name, to_string(default_value.gcobject.(*StringObject)));
    }
}

float_pin :: (definition: *NodeDefinition, direction: PinDirection, name: string = "", default_value: float64 = 0.0)
{
    add_pin_definition(definition, direction, .{ kind = .VALUE, type = .FLOAT, name = string_hash(name), default_value = float_value(default_value)});
}

int_pin :: (definition: *NodeDefinition, direction: PinDirection, name: string = "", default_value: s64 = 0)
{
    add_pin_definition(definition, direction, .{ kind = .VALUE, type = .INTEGER, name = string_hash(name), default_value = int_value(default_value)});
}

bool_pin :: (definition: *NodeDefinition, direction: PinDirection, name: string = "", default_value: bool = false)
{
    add_pin_definition(definition, direction, .{ kind = .VALUE, type = .BOOL, name = string_hash(name), default_value = bool_value(default_value)});
}

string_pin :: (definition: *NodeDefinition, direction: PinDirection, name: string = "", default_value: string = "")
{
    add_pin_definition(definition, direction, .{ kind = .VALUE, type = .STRING, name = string_hash(name), default_string_value = string_hash(default_value)});
}

wildcard_pin :: (definition: *NodeDefinition, direction: PinDirection, name: string = "")
{
    add_pin_definition(definition, direction, .{ kind = .WILDCARD, name = string_hash(name)});
}

#scope_file

add_pin_definition :: (definition: *NodeDefinition, direction: PinDirection, pin_definition: PinDefinition)
{
    array: = ifx direction == .IN then *definition.in_pins else *definition.out_pins;
    array_add(array, pin_definition);
}
