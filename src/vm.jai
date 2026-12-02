STACK_SIZE :: 1024;

VM :: struct
{
    chunk: *Chunk;
    stack: [STACK_SIZE]Value;
    ip: *u8;
    sp: *Value;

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
    read_byte :: (vm: *VM) -> u8
    {
        byte: = vm.ip.*;
        vm.ip += 1;
        return byte;
    }

    read_constant :: (vm: *VM) -> Value
    {
        constant_index: = vm.ip.(*u16).*;
        vm.ip += 2;
        return vm.chunk.constants[constant_index];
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

    code: ByteCode = xx read_byte(vm);
    if code ==
    {
        case .CONSTANT;
        {
            push(vm, read_constant(vm));
        }

        case .ADD;
        {
            a: = pop(vm);
            b: = pop(vm);
            assert(a.type == b.type);
            result: Value = .{ type = a.type };
            if a.type ==
            {
                case .FLOAT; result._float = a._float + b._float;
            }
            push(vm, result);
        }

        case .PRINT;
        {
            value: = pop(vm);
            array_add(*vm.log, copy_string(graph_value_to_string(value)));
        }
    }
}

