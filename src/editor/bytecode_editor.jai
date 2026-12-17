BytecodeEditor :: struct
{
    graph: *Graph;
    compiler: *Compiler;
    vm: *VM;
    hovered_node_id: s32 = -1;
}

bytecode_editor_shutdown :: (using editor: *BytecodeEditor)
{

}



bytecode_editor_update :: (using editor: *BytecodeEditor)
{
    compile :: (using editor: *BytecodeEditor) -> bool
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
            start_compilation(compiler, starting_node);
        }
        return compiler.compilation_status == .SUCCESS;
    }

    run :: (using editor: *BytecodeEditor)
    {
        if compiler.compilation_status == .SUCCESS
        {
            vm_init(vm, compiler.chunk);
            vm_run(vm);
        }
    }

    if ImGui.Button("Compile & Run")
    {
        if compile(editor)
        {
            run(editor);
        }
    }
    ImGui.SameLine();
    if ImGui.Button("Compile")
    {
        compile(editor);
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

    hovered_node_id = -1;
    if compiler_has_error(compiler)
    {
        for error: compiler.errors
        {
            ImGui.TextColored(.{1,0,0,1}, error.text);

            if ImGui.IsItemHovered()
            {
                hovered_node_id = error.node_id;
            }
        }
    }
    else
    {
        offset: s32 = 0;
        debug_info_index: s32;
        debug_info_offset: s32;
        hovered_debug_info_index: s32 = -1;
        while offset < chunk.code.count
        {
            // Compute hovered node id
            node_info: NodeInfo;
            for i: debug_info_index..(compiler.chunk.debug_info.count-1)
            {
                debug_info_index = xx i;

                current_node_info: = compiler.chunk.debug_info[i];
                if offset >= debug_info_offset && offset < debug_info_offset + current_node_info.length
                {
                    node_info = current_node_info;
                    break;
                }
                debug_info_offset += current_node_info.length;
            }

            offset=, hovered: = write_code_line(editor, offset, node_info);

            if hovered && node_info.node_id >= 0 hovered_debug_info_index = debug_info_index;
        }

        if hovered_debug_info_index >= 0
        {
            hovered_node_id = compiler.chunk.debug_info[hovered_debug_info_index].node_id;
        }
    }
}

#scope_file

write_code_line :: (using editor: *BytecodeEditor, offset: s32, node_info: NodeInfo) -> new_offset: s32, hovered: bool
{
    data: *u8 = compiler.chunk.code.data + offset;
    code: ByteCode = xx data.*;
    hovered: = false;
    flags: ImGui.SelectableFlags;
    if node_info.node_id < 0
    {
        flags |= .Disabled;
    }

    line_text: = tprint("0x%", FormatInt.{ value = offset, base = 16, minimum_digits = 4 });
    cursor_pos: = ImGui.GetCursorPos();
    style: = ImGui.GetStyle();
    ImGui.PushStyleColor(.HeaderHovered, ImGui.GetColorU32(.Header));
    ImGui.PushStyleColor(.HeaderActive, ImGui.GetColorU32(.Header));
    ImGui.Selectable(temp_c_string(tprint("##%", line_text)), node_info.node_id >= 0 && node_info.node_id == hovered_node_id, flags);
    ImGui.PopStyleColor(2);
    hovered =  ImGui.IsItemHovered();
    ImGui.SetCursorPos(cursor_pos);

    ImGui.PushItemWidth(300);
    ImGui.TextColored(.{1,1,1,0.3}, "%", line_text);
    ImGui.PopItemWidth();
    ImGui.SameLine();
    ImGui.Text("%", code);

    BYTE_COLOR :: ImGui.ImVec4.{1,1,1,0.6};
    VALUE_COLOR :: ImGui.ImVec4.{0.22,0.41,0.64,1};
    VALUE_X_OFFSET :: 160;

    if code == 
    {
        case .CONSTANT; #through;
        case .SET_GLOBAL; #through;
        case .GET_GLOBAL;
        {
            constant_index: = (data + 1).(*u16).*;
            ImGui.SameLine();
            ImGui.TextColored(BYTE_COLOR, "%", constant_index);
            ImGui.SetCursorPos(.{cursor_pos.x + VALUE_X_OFFSET, cursor_pos.y});
            ImGui.TextColored(VALUE_COLOR, "  %", graph_value_to_string(chunk.constants[constant_index]));

            return offset + 3, hovered;
        }

        case .CAST;
        {
            type: = (data + 1).(*u8).*;
            ImGui.SameLine();
            ImGui.TextColored(BYTE_COLOR, "%", type);
            ImGui.SetCursorPos(.{cursor_pos.x + VALUE_X_OFFSET, cursor_pos.y});
            ImGui.TextColored(VALUE_COLOR, "  %", value_type_to_string(type.(ValueType)));
            return offset + 2, hovered;
        }

        case .JUMP; #through;
        case .JUMP_IF_FALSE;
        {
            jump_offset: = (data + 1).(*s16).*;
            ImGui.SameLine();
            ImGui.TextColored(BYTE_COLOR, "%", jump_offset);
            return offset + 3, hovered;
        }

        case; return offset + 1, hovered;
    }
}