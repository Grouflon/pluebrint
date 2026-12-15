GCObject :: struct
{
    next: *GCObject;
}

StringObject :: struct
{
    #as using base: GCObject;
    count: s64;
    data: [1]u8;
}
STRING_HEADER_SIZE :: #run get_string_header_size();

GCObjectRepository :: struct
{
    first: *GCObject;
    last: *GCObject;
    string_table: Table(u32, *StringObject);
}

gcobject_repository_shutdown :: (using repository: *GCObjectRepository)
{
    object: = first;
    while object != null
    {
        o: = object;
        object = object.next;
        free(o);
    }
    table_reset_and_free(*string_table);
}

get_or_add_gcstring :: (using repository: *GCObjectRepository, str: string) -> *StringObject
{
    hash: = Hash.get_hash(str);
    found, object: = table_find(*string_table, hash);
    if !found
    {
        object = xx new_object(repository, STRING_HEADER_SIZE + str.count);
        object.count = str.count;
        memcpy(object.data.data, str.data, str.count);
        table_add(*string_table, hash, object);
    }
    return object;
}

new_object :: (using repository: *GCObjectRepository, size: s64) -> *GCObject
{
    object: *GCObject = xx alloc(size);
    memset(object, 0, size);
    if first == null
    {
        assert(last == null);
        first = object;
        last = object;
    }
    else
    {
        last.next = object;
        last = object;
    }
    return object;
}

to_string :: (object: *StringObject) -> string
{
    if object == null return "";
    return .{ object.count, object.data.data };
}

#scope_file
get_string_header_size :: () -> s64
{
    dummy: StringObject;
    return (*dummy.data).(s64) - (*dummy).(s64);
}

Hash :: #import "Hash";
