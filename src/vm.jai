STACK_SIZE :: 1024;

VM :: struct
{
    chunk: *Chunk;
    gcobject_repository: *GCObjectRepository;
    ip: *u8;
    sp: *Value;
    stack: [STACK_SIZE]Value;
    globals: Table(*StringObject, Value);
    log: [..]string;
}

vm_init :: (vm: *VM, chunk: *Chunk)
{
    vm.chunk = chunk;
    vm.ip = chunk.code.data;
    vm.sp = vm.stack.data;

    vm_clear_log(vm);
}

vm_shutdown :: (vm: *VM)
{
    vm_clear_log(vm);
    array_reset(*vm.log);
}

vm_clear_log :: (vm: *VM)
{
    for s: vm.log
    {
        free(s);
    }
    vm.log.count = 0;
}

vm_run :: (vm: *VM)
{
    while vm.ip < vm.chunk.code.data + vm.chunk.code.count
    {
        vm_step(vm);
    }
}

vm_step :: (vm: *VM)
{
    read_u8 :: (vm: *VM) -> u8
    {
        byte: = vm.ip.*;
        vm.ip += 1;
        return byte;
    }

    read_u16 :: (vm: *VM) -> u16
    {
        short: = vm.ip.(*u16).*;
        vm.ip += 2;
        return short;
    }

    read_s16 :: (vm: *VM) -> s16
    {
        short: = vm.ip.(*s16).*;
        vm.ip += 2;
        return short;
    }

    read_constant :: (vm: *VM) -> Value
    {
        return vm.chunk.constants[read_u16(vm)];
    }

    read_string :: (vm: *VM) -> *StringObject
    {
        value: = read_constant(vm);
        assert(value.type == .STRING);
        return xx value.gcobject;
    }

    push :: (vm: *VM, value: Value)
    {
        vm.sp.* = value;
        vm.sp += 1;
    }

    pop :: (vm: *VM) -> Value
    {
        vm.sp -= 1;
        return vm.sp.*;
    }

    code: ByteCode = xx read_u8(vm);
    if code ==
    {
        case .CONSTANT;
        {
            push(vm, read_constant(vm));
        }

        case .TRUE;
        {
            push(vm, bool_value(true));
        }

        case .FALSE;
        {
            push(vm, bool_value(false));
        }

        case .ADD;
        {
            b: = pop(vm);
            a: = pop(vm);
            assert(a.type == b.type);
            result: Value = .{ type = a.type };
            if a.type ==
            {
                case .FLOAT; result._float = a._float + b._float;
                case .INTEGER; result.integer = a.integer + b.integer;
                case .STRING; result = string_value(tprint("%%", to_string(a.gcobject.(*StringObject)), to_string(b.gcobject.(*StringObject))), vm.gcobject_repository);
                case; assert(false);
            }
            push(vm, result);
        }

        case .SUBTRACT;
        {
            b: = pop(vm);
            a: = pop(vm);
            assert(a.type == b.type);
            result: Value = .{ type = a.type };
            if a.type ==
            {
                case .FLOAT; result._float = a._float - b._float;
                case .INTEGER; result.integer = a.integer - b.integer;
                case; assert(false);
            }
            push(vm, result);
        }

        case .MULTIPLY;
        {
            b: = pop(vm);
            a: = pop(vm);
            assert(a.type == b.type);
            result: Value = .{ type = a.type };
            if a.type ==
            {
                case .FLOAT; result._float = a._float * b._float;
                case .INTEGER; result.integer = a.integer * b.integer;
                case; assert(false);
            }
            push(vm, result);
        }

        case .DIVIDE;
        {
            b: = pop(vm);
            a: = pop(vm);
            assert(a.type == b.type);
            result: Value = .{ type = a.type };
            if a.type ==
            {
                case .FLOAT; result._float = a._float / b._float;
                case .INTEGER; result.integer = a.integer / b.integer;
                case; assert(false);
            }
            push(vm, result);
        }

        case .NEGATE;
        {
            a: = pop(vm);
            result: Value = .{ type = a.type };
            if a.type ==
            {
                case .FLOAT; result._float = -a._float;
                case .INTEGER; result.integer = -a.integer;
            }
            push(vm, result);
        }

        case .NOT;
        {
            a: = pop(vm);
            assert(a.type == .BOOL);
            push(vm, bool_value(!a.boolean));
        }

        case .EQUAL;
        {
            b: = pop(vm);
            a: = pop(vm);
            assert(a.type == b.type);
            if a.type ==
            {
                case .BOOL; push(vm, bool_value(a.boolean == b.boolean));
                case .INTEGER; push(vm, bool_value(a.integer == b.integer));
                case .FLOAT; push(vm, bool_value(a._float == b._float));
                case .STRING; push(vm, bool_value(a.gcobject == b.gcobject));
                case; assert(false);
            }
        }

        case .LESS;
        {
            b: = pop(vm);
            a: = pop(vm);
            assert(a.type == b.type);
            if a.type ==
            {
                case .INTEGER; push(vm, bool_value(a.integer < b.integer));
                case .FLOAT; push(vm, bool_value(a._float < b._float));
                case; assert(false);
            }
        }

        case .GREATER;
        {
            b: = pop(vm);
            a: = pop(vm);
            assert(a.type == b.type);
            if a.type ==
            {
                case .INTEGER; push(vm, bool_value(a.integer > b.integer));
                case .FLOAT; push(vm, bool_value(a._float > b._float));
                case; assert(false);
            }
        }

        case .CAST;
        {
            a: = pop(vm);
            source_type: = a.type;
            target_type: ValueType = xx read_u8(vm);

            if source_type ==
            {
                case .BOOL;
                {
                    if target_type ==
                    {
                        case .BOOL; push(vm, a);
                        case .INTEGER; push(vm, int_value(xx a.boolean));
                        case .FLOAT; push(vm, float_value(xx a.boolean));
                        case .STRING; push(vm, string_value(tprint("%", a.boolean), vm.gcobject_repository));
                    }
                }

                case .INTEGER;
                {
                    if target_type ==
                    {
                        case .BOOL; push(vm, bool_value(xx a.integer));
                        case .INTEGER; push(vm, a);
                        case .FLOAT; push(vm, float_value(a.integer.(float)));
                        case .STRING; push(vm, string_value(tprint("%", a.integer), vm.gcobject_repository));
                    }
                }

                case .FLOAT;
                {
                    if target_type ==
                    {
                        case .BOOL; push(vm, bool_value(xx a._float));
                        case .INTEGER; push(vm, int_value(a._float.(s32)));
                        case .FLOAT; push(vm, a);
                        case .STRING; push(vm, string_value(tprint("%", a._float), vm.gcobject_repository));
                    }
                }
            }
        }

        case .JUMP;
        {
            offset: = read_s16(vm);
            vm.ip += offset;
        }

        case .JUMP_IF_FALSE;
        {
            offset: = read_s16(vm);
            value: = pop(vm);
            assert(value.type == .BOOL);
            if !value.boolean
            {
                vm.ip += offset;
            }
        }

        case .GET_GLOBAL;
        {
            str: = read_string(vm);
            found, value: = table_find(*vm.globals, str);
            assert(found);
            push(vm, value);
        }

        case .SET_GLOBAL;
        {
            str: = read_string(vm);
            value: = pop(vm);
            table_set(*vm.globals, str, value);
        }

        case .PRINT;
        {
            value: = pop(vm);
            array_add(*vm.log, copy_string(graph_value_to_string(value)));
        }

        case;
        {
            assert(false, "unhandled opcode");
        }
    }
}

