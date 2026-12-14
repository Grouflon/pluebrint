GraphExplorer :: struct
{
    graph: *Graph;
    edited_variable: s32 = -1;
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
                    variable.name = string_hash(edition_buffer);
                    edited_variable = -1;
                }
                focus_requested = false;
            }
            else
            {
                ImGui.Selectable(temp_c_string(variable.name.str));
            }
            if ImGui.IsItemHovered() && ImGui.IsMouseDoubleClicked(.Left)
            {
                edited_variable = xx i;
                free(edition_buffer);
                edition_buffer = copy_string(variable.name.str);
                focus_requested = true;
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