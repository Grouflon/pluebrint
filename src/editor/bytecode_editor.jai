bytecode_editor_update :: (chunk: *Chunk, compiler: *Compiler, vm: *VM)
{
    if ImGui.Button("Compile & Run")
    {
        starting_node: *Node;
        for node: graph.nodes
        {
            if node.definition == start_definition
            {
                starting_node = node;
                break;
            }
        }

        if starting_node != null
        {
            start_compilation(compiler, chunk, starting_node);
        }

        if compiler.compilation_status == .SUCCESS
        {
            vm_init(vm, chunk);
            vm_run(vm);
        }
    }
    color: = Vector4.{1,1,1,0.5};
    if compiler.compilation_status ==
    {
        case .SUCCESS; color = .{0,1,0,1};
        case .FAILED; color = .{1,0,0,1};
    }
    ImGui.SameLine();
    ImGui.TextColored(color, "%", compiler.compilation_status);
    if compiler.compilation_status == .SUCCESS
    {
        ImGui.SameLine();
        if ImGui.Button("Clear")
        {
            clear_compiler(compiler);
        }
    }

    i: s32 = 0;
    while i < chunk.code.count
    {
        i = write_code_line(compiler.chunk, i);
    }
}

#scope_file

write_code_line :: (chunk: *Chunk, index: s32) -> s32
{
    data: *u8 = chunk.code.data + index;
    code: ByteCode = xx data.*;

    line_text: = tprint("0x%", FormatInt.{ value = index, base = 16, minimum_digits = 4 });

    ImGui.PushItemWidth(300);
    ImGui.TextColored(.{1,1,1,0.3}, "%", line_text);
    ImGui.PopItemWidth();
    ImGui.SameLine();
    ImGui.Text("%", code);
    if code == 
    {
        case .CONSTANT;
        {
            constant_index: = (data + 1).(*u16).*;
            ImGui.SameLine();
            ImGui.TextColored(.{1,1,1,0.6}, "%", constant_index);
            ImGui.SameLine();
            ImGui.TextColored(.{0.18,0.27,0.39,1}, "%", graph_value_to_string(chunk.constants[constant_index]));

            return index + 3;
        }
        case; return index + 1;
    }
}