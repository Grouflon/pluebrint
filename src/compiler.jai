ByteCode :: enum u8
{
    NOP;
    CONSTANT;
    ADD;
    PRINT;
}

Chunk :: struct
{
    code: [..]u8;
    constants: [..]Value;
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
}

chunk_release :: (chunk: *Chunk)
{
    array_reset(*chunk.code);
    array_reset(*chunk.constants);
}

start_compilation :: (compiler: *Compiler, chunk: *Chunk, starting_node: *Node)
{
    assert(compiler != null);
    assert(chunk != null);
    assert(starting_node != null);

    compiler.chunk = chunk;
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
    if pin.definition.kind != .VALUE
    {
        compile_error(compiler, "Cannot evaluate a non Value pin.");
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
        constant_id: = add_constant(compiler.chunk, constant.*);
        emit_bytes(compiler, .CONSTANT, constant_id);
    }
}

emit_byte :: (using compiler: *Compiler, code: ByteCode)
{
    if compiler.had_error return;
    array_add(*chunk.code, xx code);
}

emit_bytes :: (using compiler: *Compiler, code: ByteCode, byte: u16)
{
    if compiler.had_error return;
    array_add(*chunk.code, xx code);
    i: = chunk.code.count;
    array_resize(*chunk.code, chunk.code.count + 2);
    (chunk.code.data + i).(*u16).* = byte;
}

#scope_file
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
