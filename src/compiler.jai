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

execute_out_pin :: (using compiler: *Compiler, pin_index: u32 = 0)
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
            case .INTEGER; #through;
            case .FLOAT;
            {
                constant_id: = add_constant(compiler.chunk, constant.*);
                emit_instruction(compiler, .CONSTANT, constant_id);
            }
        }
    }
}

emit_instruction :: (using compiler: *Compiler, code: ByteCode)
{
    if compiler.had_error return;
    write_u8(compiler, xx code);
}

emit_instruction :: (using compiler: *Compiler, code: ByteCode, byte: u8)
{
    if compiler.had_error return;
    write_u8(compiler, xx code);
    write_u8(compiler, byte);
}

emit_instruction :: (using compiler: *Compiler, code: ByteCode, short: u16)
{
    if compiler.had_error return;
    write_u8(compiler, xx code);
    write_u16(compiler, short);
}

#scope_file
write_u8 :: (compiler: *Compiler, byte: u8)
{
    array_add(*chunk.code, xx byte);

    debug_info: = get_or_add_debug_info(compiler);
    debug_info.length += 1;
}

write_u16 :: (compiler: *Compiler, short: u16)
{
    i: = compiler.chunk.code.count;
    array_resize(*compiler.chunk.code, i+2);
    (compiler.chunk.code.data + i).(*u16).* = short;

    debug_info: = get_or_add_debug_info(compiler);
    debug_info.length += 2;
}

get_or_add_debug_info :: (compiler: *Compiler) -> *NodeInfo
{
    node: = last(compiler.node_stack);
    debug_info: = array_back(compiler.chunk.debug_info);
    if debug_info == null || node.id != debug_info.node_id
    {
        array_add(*compiler.chunk.debug_info, .{ node_id = node.id });
        debug_info = array_back(compiler.chunk.debug_info);
    }
    return debug_info;
}

add_constant :: (chunk: *Chunk, value: Value) -> u16
{
    array_add(*chunk.constants, value);
    return xx (chunk.constants.count-1);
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
