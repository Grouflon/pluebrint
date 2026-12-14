ByteCode :: enum u8
{
    NOP;
    TRUE;
    FALSE;
    CONSTANT;
    ADD;
    SUBTRACT;
    MULTIPLY;
    DIVIDE;
    NEGATE;
    NOT;
    EQUAL;
    LESS;
    GREATER;
    CAST;
    JUMP;
    JUMP_IF_FALSE;
    SET_GLOBAL;
    GET_GLOBAL;
    PRINT;
}

Chunk :: struct
{
    code: [..]u8;
    constants: [..]Value;
    debug_info: [..]NodeInfo;
}

NodeInfo :: struct
{
    node_id: s32 = -1;
    length: s32;
}

CompilationStatus :: enum
{
    NONE;
    RUNNING;
    FAILED;
    SUCCESS;
}

Compiler :: struct
{
    gcobject_repository: *GCObjectRepository;
    chunk: *Chunk;
    node_stack: [..]*Node;
    had_error: bool;
    compilation_status: CompilationStatus;
}

CompileFunction :: #type (compiler: *Compiler);

compiler_shutdown :: (compiler: *Compiler)
{
    array_reset(*compiler.node_stack);
}

chunk_reset :: (chunk: *Chunk)
{
    chunk.code.count = 0;
    chunk.constants.count = 0;
    chunk.debug_info.count = 0;
}

chunk_release :: (chunk: *Chunk)
{
    array_reset(*chunk.code);
    array_reset(*chunk.constants);
    array_reset(*chunk.debug_info);
}

start_compilation :: (compiler: *Compiler, starting_node: *Node)
{
    assert(compiler != null);
    assert(compiler.chunk != null);
    assert(starting_node != null);

    compiler.had_error = false;
    compiler.compilation_status = .RUNNING;
    chunk_reset(compiler.chunk);

    compile_globals(compiler, starting_node.graph);
    compile_node(compiler, starting_node);

    if compiler.had_error
    {
        compiler.compilation_status = .FAILED;
    }
    else
    {
        compiler.compilation_status = .SUCCESS;
    }
}

compile_node :: (compiler: *Compiler, node: *Node)
{
    assert(compiler != null);
    if compiler.had_error return;
    if node == null return;

    compiler_push_node(compiler, node);
    defer compiler_pop_node(compiler);

    if node.definition.compile_function != null
    {
        node.definition.compile_function(compiler);
    }
}

clear_compiler :: (compiler: *Compiler)
{
    if compiler.chunk != null chunk_reset(compiler.chunk);
    compiler.compilation_status = .NONE;
}

compile_out_pin :: (using compiler: *Compiler, pin_index: u32 = 0)
{
    if compiler.had_error return;

    node: = last(compiler.node_stack);
    pin: = get_pin(node, .OUT, pin_index);

    if pin.definition.kind != .EXEC
    {
        compile_error(compiler, "Cannot follow execution through a non Execution pin");
        return;
    }

    target_pin: = get_pin(node.graph, pin.target_pin);
    if target_pin != null
    {
        compile_node(compiler, get_node(node.graph, target_pin.node));
    }
}

evaluate_in_pin :: (using compiler: *Compiler, pin_index: u32)
{
    if compiler.had_error return;
    node: = last(compiler.node_stack);

    pin: = get_pin(node, .IN, pin_index);
    if pin.definition.kind == .EXEC 
    {
        compile_error(compiler, "Cannot evaluate an Execution pin.");
        return;
    }

    target_pin: = get_pin(node.graph, pin.target_pin);
    if target_pin != null
    {
        compile_node(compiler, get_node(node.graph, target_pin.node));
        return;
    }

    constant: = get_constant(node.graph, pin.constant);
    if constant != null
    {
        if constant.type == 
        {
            case .NONE;
            case .BOOL;
            {
                emit_instruction(compiler, ifx constant.boolean then .TRUE else .FALSE);
            }
            case;
            {
                constant_id: = get_or_add_constant(compiler.chunk, constant.*);
                emit_instruction(compiler, .CONSTANT, constant_id);
            }
        }
    }
}

emit_instruction :: (using compiler: *Compiler, code: ByteCode) -> s64
{
    if compiler.had_error return -1;
    return emit_u8(compiler, xx code);
}

emit_instruction :: (using compiler: *Compiler, code: ByteCode, byte: u8) -> s64
{
    if compiler.had_error return -1;
    i: = emit_u8(compiler, xx code);
    emit_u8(compiler, byte);
    return i;
}

emit_instruction :: (using compiler: *Compiler, code: ByteCode, short: u16) -> s64
{
    if compiler.had_error return -1;
    i: =emit_u8(compiler, xx code);
    emit_u16(compiler, short);
    return i;
}

emit_jump_instruction :: (using compiler: *Compiler, code: ByteCode, target: s64) -> s64
{
    assert(code == .JUMP || code == .JUMP_IF_FALSE);
    if compiler.had_error return -1;
    i: =emit_u8(compiler, xx code);
    emit_s16(compiler, xx (target - (i+3)));
    return i;
}

emit_jump_instruction :: (using compiler: *Compiler, code: ByteCode) -> s64
{
    assert(code == .JUMP || code == .JUMP_IF_FALSE);
    if compiler.had_error return -1;
    i: =emit_u8(compiler, xx code);
    emit_s16(compiler, 0xffff);
    return i;
}

emit_u8 :: (compiler: *Compiler, byte: u8) -> s64
{
    array_add(*chunk.code, xx byte);

    debug_info: = get_or_add_debug_info(compiler);
    debug_info.length += 1;
    return chunk.code.count-1;
}

emit_u16 :: (compiler: *Compiler, short: u16) -> s64
{
    i: = compiler.chunk.code.count;
    array_resize(*compiler.chunk.code, i+2);
    (compiler.chunk.code.data + i).(*u16).* = short;

    debug_info: = get_or_add_debug_info(compiler);
    debug_info.length += 2;
    return i;
}

emit_s16 :: (compiler: *Compiler, short: s16) -> s64
{
    i: = compiler.chunk.code.count;
    array_resize(*compiler.chunk.code, i+2);
    (compiler.chunk.code.data + i).(*s16).* = short;

    debug_info: = get_or_add_debug_info(compiler);
    debug_info.length += 2;
    return i;
}

patch_jump :: (compiler: *Compiler, jump_address: s64)
{
    (compiler.chunk.code.data + jump_address + 1).(*s16).* = (chunk_top(compiler) - (jump_address+3)).(s16);
}

chunk_top :: (compiler: *Compiler) -> s64
{
    return compiler.chunk.code.count;
}

get_or_add_constant :: (chunk: *Chunk, value: Value) -> u16
{
    for c, i: chunk.constants
    {
        if c == value
        {
            return xx i;
        }
    } 

    array_add(*chunk.constants, value);
    return xx (chunk.constants.count-1);
}

#scope_file

get_or_add_debug_info :: (compiler: *Compiler) -> *NodeInfo
{
    node_id: s32 = ifx compiler.node_stack.count > 0 then last(compiler.node_stack).id else -1;
    debug_info: = array_back(compiler.chunk.debug_info);
    if debug_info == null || node_id != debug_info.node_id
    {
        array_add(*compiler.chunk.debug_info, .{ node_id = node_id });
        debug_info = array_back(compiler.chunk.debug_info);
    }
    return debug_info;
}

compile_error :: (compiler: *Compiler, msg: string)
{
    log_error(msg);
    compiler.had_error = true;
    return;
}

compiler_push_node :: (compiler: *Compiler, node: *Node)
{
    array_add(*compiler.node_stack, node);
}

compiler_pop_node :: (compiler: *Compiler)
{
    pop(*compiler.node_stack);
}

compile_globals :: (compiler: *Compiler, graph: *Graph)
{
    for variable: graph.globals
    {
        key_constant: = get_or_add_constant(compiler.chunk, string_value(variable.name.str, graph.gcobject_repository));
        constant_value: = pool_get(*graph.constants, variable.constant_index);
        assert(constant_value != null);
        value_constant: = get_or_add_constant(compiler.chunk, constant_value.*);
        emit_instruction(compiler, .CONSTANT, value_constant);
        emit_instruction(compiler, .SET_GLOBAL, key_constant);
    }
}