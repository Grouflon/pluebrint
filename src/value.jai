ValueType :: enum u8
{
    NONE;
    BOOL;
    INTEGER;
    FLOAT;
    STRING;
}

Value :: struct
    @custom_serialize(serialize_value)
{ 
    type: ValueType;
    union {
        boolean: bool;
        integer: s64;
        _float: float64;
        gcobject: *GCObject;
    }
}

operator == :: (a: Value, b: Value) -> bool
{
    if a.type != b.type return false;

    if #complete a.type ==
    {
        case .NONE; return true;
        case .BOOL; return a.boolean == b.boolean;
        case .INTEGER; return a.integer == b.integer;
        case .FLOAT; return a._float == b._float;
        case .STRING; return a.gcobject == b.gcobject;
    }
}

float_value :: (value: float64) -> Value
{
    return .{ type = .FLOAT, _float = value };
}

int_value :: (value: s64) -> Value
{
    return .{ type = .INTEGER, integer = value };
}

bool_value :: (value: bool) -> Value
{
    return .{ type = .BOOL, boolean = value };
}

string_value :: (value: string, repository: *GCObjectRepository) -> Value
{
    return .{ type = .STRING, gcobject = get_or_add_gcstring(repository, value) };
}

default_value :: (type: ValueType) -> Value
{
    return .{ type = type };
}

value_type_to_string :: (type: ValueType) -> string
{
    if #complete type ==
    {
        case .NONE; return "none";
        case .BOOL; return "bool";
        case .FLOAT; return "float";
        case .INTEGER; return "int";
        case .STRING; return "string";
    }
}

graph_value_to_string :: (value: Value) -> string
{
    if value.type ==
    {
        case .BOOL; return tprint("%", value.boolean);
        case .FLOAT; return tprint("%", FormatFloat.{ value = value._float, zero_removal = .ONE_ZERO_AFTER_DECIMAL });
        case .INTEGER; return tprint("%", value.integer);
        case .STRING; return tprint("%", to_string(value.gcobject.(*StringObject)));
    }
    return "";
}

string_to_graph_value :: (type: ValueType, str: string, gcobject_repository: *GCObjectRepository) -> bool, Value
{
    if type ==
    {
        case .FLOAT;
        {
            push_allocator(temporary_allocator);
            success, values: = scan("%f", str);
            if success return true, .{ type = .FLOAT, _float = values[0].value_pointer.(*float).* };
        }
        case .INTEGER;
        {
            push_allocator(temporary_allocator);
            success, values: = scan("%d", str);
            if success return true, .{ type = .INTEGER, integer = xx values[0].value_pointer.(*int).* };
        }
        case .STRING;
        {
            return true, string_value(str, gcobject_repository);
        }
    }
    return false, .{ type = type };
}

serialize_value :: (serializer: *Serializer, data: *void, info: *Type_Info, key: string) -> bool
{
    value: *Value = xx data;
    if !serializer_begin_object(serializer, null, key) return false;
    defer serializer_end_object(serializer);

    if !serialize(serializer, *value.type, "type") return false;

    result: bool;
    if value.type ==
    {
        case .BOOL; result = serialize(serializer, *value.boolean, "value");
        case .INTEGER; result = serialize(serializer, *value.integer, "value");
        case .FLOAT; result = serialize(serializer, *value._float, "value");
        case .STRING;
        {
            str: string;
            if serializer.mode == .WRITE && value.gcobject != null
            {
                str = to_string(value.gcobject.(*StringObject));
            }
            result = serialize(serializer, *str, "value", *temporary_allocator);
            if serializer.mode == .READ
            {
                value.gcobject = get_or_add_gcstring(context.gcobject_repository, str);
            }
        }
    }
    return result;
}
