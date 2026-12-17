GraphExplorer :: struct
{
    graph: *Graph;
    compiler: *Compiler;
    edited_variable: s32 = -1;
    context_variable_index: s32 = -1;
    edition_buffer: string;
    focus_requested: bool;
}

graph_explorer_shutdown :: (using explorer: *GraphExplorer)
{
    free(edition_buffer);
    edition_buffer = .{};
}

graph_explorer_update :: (using explorer: *GraphExplorer)
{
    if ImGui.CollapsingHeader("Variables", .DefaultOpen)
    {
        for *variable, i: graph.globals
        {
            id: = tprint("##%", variable.name.str);
            if i == edited_variable
            {
                if focus_requested
                {
                    ImGui.SetKeyboardFocusHere();
                }
                ImGui_InputText(id, *edition_buffer, .AutoSelectAll|.EnterReturnsTrue|.CharsNoBlank);

                if ImGui.IsKeyPressed(.Escape)
                {
                    edited_variable = -1;
                }
                else if !focus_requested && !ImGui.IsItemActive()
                {
                    hash: = string_hash(edition_buffer);
                    if hash != variable.name
                    {
                        variable.name = string_hash(edition_buffer);
                        mark_graph_modified(graph);
                        reset_variable_definitions(graph, variable);
                        clear_compiler(compiler);
                    }
                    edited_variable = -1;
                }
                focus_requested = false;
            }
            else
            {
                edit_variable :: (using explorer: *GraphExplorer, index: s64)
                {
                    edited_variable = xx index;
                    free(edition_buffer);
                    edition_buffer = copy_string(explorer.graph.globals[index].name.str);
                    focus_requested = true;
                }

                constant: = get_constant(graph, variable.constant_index);
                assert(constant != null);

                ImGui.Selectable(temp_c_string(variable.name.str), context_variable_index == i);
                if ImGui.IsItemHovered() && ImGui.IsMouseDoubleClicked(.Left)
                {
                    edit_variable(explorer, i);
                }
                if ImGui.IsItemHovered() && ImGui.IsMouseReleased(.Right)
                {
                    context_variable_index = xx i;
                }

                if ImGui.BeginPopupContextItem()
                {
                    if ImGui.Selectable("Delete")
                    {
                        remove_global(graph, i);
                    }
                    if ImGui.Selectable("Rename")
                    {
                        edit_variable(explorer, i);
                    }
                    ImGui.Separator();
                    if ImGui.BeginMenu("Type")
                    {
                        types_ti: = type_info(ValueType).(*Type_Info_Enum);
                        for name, i : types_ti.names
                        {
                            if i == 0 continue; // .NONE
                            type: ValueType = xx types_ti.values[i];
                            if ImGui.Selectable(temp_c_string(name), type == constant.type, .DontClosePopups)
                            {
                                constant.* = default_value(type);
                                mark_graph_modified(graph);
                                reset_variable_definitions(graph, variable);
                                clear_compiler(compiler);
                            }
                        }

                        ImGui.EndMenu();
                    }
                    if imgui_input_value("default value", constant, graph.gcobject_repository, 100)
                    {
                        mark_graph_modified(graph);
                        clear_compiler(compiler);
                    }
                    ImGui.EndPopup();
                }
                else if context_variable_index == i
                {
                    context_variable_index = -1;
                }

            }
        }

        if ImGui.Button("\u002b Add")
        {
            new_index: = 0;
            format: = "NewVar_%";
            new_variable_name: = tprint(format, new_index);
            while does_global_exists(graph, new_variable_name)
            {
                new_index += 1; 
                new_variable_name = tprint(format, new_index);
            }
            add_global(graph, new_variable_name, int_value(0));
        }
    }
}