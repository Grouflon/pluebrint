GraphEditor :: struct
{
    graph: *Graph;
    compiler: *Compiler;
    bytecode_editor: *BytecodeEditor;

    canvas: ImGuiCanvas = .{
        grid_step = 16.0
    };

    context_position: Vector2;
    selection: [..]s32;
    drag_start: Vector2;
    dragged_pin: s32 = -1;
    previous_dragged_pin_target: s32 = -1;
    drag_mode: DragMode;
    drag_pin_mode: DragPinMode;
}

DragMode :: enum
{
    NONE;
    SELECTING;
    MOVING;
    PIN;
    DUMMY;
}

DragPinMode :: enum
{
    NONE;
    MOVE;
    COPY;
}

graph_editor_shutdown :: (using editor: *GraphEditor)
{
    array_reset(*selection);
}

graph_editor_update :: (using editor: *GraphEditor)
{
    left_mouse_pressed: = ImGui.IsMouseClicked(.Left);
    left_mouse_down: = ImGui.IsMouseDown(.Left);
    left_mouse_released: = ImGui.IsMouseReleased(.Left);
    right_mouse_pressed: = ImGui.IsMouseClicked(.Right);
    right_mouse_down: = ImGui.IsMouseDown(.Right);
    right_mouse_released: = ImGui.IsMouseReleased(.Right);
    alt_down: = ImGui.IsKeyDown(.Mod_Alt);
    ctrl_down: = ImGui.IsKeyDown(.Mod_Ctrl);
    shift_down: = ImGui.IsKeyDown(.Mod_Shift);
    copy_requested: = ImGui.IsKeyChordPressed(xx(ImGui.Key.ImGuiMod_Ctrl | ImGui.Key.ImGuiKey_C));
    cut_requested: = ImGui.IsKeyChordPressed(xx(ImGui.Key.ImGuiMod_Ctrl | ImGui.Key.ImGuiKey_X));
    paste_requested: = ImGui.IsKeyChordPressed(xx(ImGui.Key.ImGuiMod_Ctrl | ImGui.Key.ImGuiKey_V));

    hovered_node: s32 = -1;
    hovered_pin: s32 = -1;
    graph_mouse_position: = screen_to_canvas(*canvas, ImGui.GetMousePos());
    previous_graph_mouse_position: = screen_to_canvas(*canvas, ImGui.GetIO().MousePosPrev);
    delta: = graph_mouse_position - previous_graph_mouse_position;

    // Refresh cache
    for _, id: graph.dirty_nodes
    {
        node: = get_node(graph, id);
        refresh_draw_cache(node);
    }
    table_clear(*graph.dirty_nodes);

    // Graph
    imgui_canvas_begin(*canvas);

    ImGui.SetWindowFontScale(canvas.zoom.x); // for drawing input fields

    draw_list: = ImGui.GetWindowDrawList();

    // Selection
    selection_bounds: Bounds;
    if drag_mode == .SELECTING
    {
        array_clear(*selection);
        selection_bounds = make_bounds(drag_start, graph_mouse_position);
    }

    if drag_mode == .MOVING
    {
        move_nodes(graph, selection, delta);
    }

    // Pins
    squared_detection_distance: = pow(PIN_RADIUS * 1.5, 2);
    for pin: graph.pins
    {
        if distance_squared(pin.position, graph_mouse_position) <= squared_detection_distance
        {
            hovered_pin = pin.id;
        }

        if pin.direction == .OUT && pin.target_pin >= 0
        {
            target_pin_id: = pin.target_pin;
            while target_pin_id >= 0
            {
                target_pin: = get_pin(graph, target_pin_id);
                draw_connection(*canvas, pin.position, target_pin.position, pin_type_to_color(pin.definition));
                target_pin_id = target_pin.next_target_pin;
            }
        }
    }

    if drag_mode == .PIN
    {
        assert(dragged_pin >= 0);
        pin: = get_pin(graph, dragged_pin);

        a: Vector2;
        b: Vector2;

        if pin.direction == .OUT
        {
            a = pin.position;
            b = graph_mouse_position;
        }
        else
        {
            a = graph_mouse_position;
            b = pin.position;
        }

        draw_connection(*canvas, a, b, pin_type_to_color(pin.definition));
    }

    for node: graph.nodes
    {
        draw_node(editor, node);

        bounds: = node_bounds(node);
        if drag_mode == .SELECTING && collision_bounds_bounds(selection_bounds, bounds)
        {
            array_add(*selection, node.id);
        }

        if hovered_pin < 0 && collision_point_bounds(graph_mouse_position, bounds)
        {
            hovered_node = node.id;
        }
    }

    draw_node_outline :: (canvas: *ImGuiCanvas, node: *Node, color: Color)
    {
        OUTLINE_THICKNESS :: 0.3;
        OUTLINE_MARGIN :: 0.2;

        additional_radius: = OUTLINE_MARGIN + OUTLINE_THICKNESS * 0.5;
        bounds: = node_bounds(node);
        bounds = dilate(bounds, additional_radius);

        imgui_canvas_draw_bounds(canvas, bounds, color, OUTLINE_THICKNESS, NODE_ROUNDING + additional_radius, .SCALE_THICKNESS|.SCALE_ROUNDING);
    }
    for id: selection
    {
        node: = get_node(graph, id);
        draw_node_outline(*canvas, node, .{255,196,57,255});
    }

    if compiler_has_error(compiler)
    {
        for error: compiler.errors
        {
            alpha: u8 = 200;
            if bytecode_editor.hovered_node_id >= 0
            {
                if bytecode_editor.hovered_node_id != error.node_id
                {
                    alpha = 100;
                }
            }
            error_node: = get_node(graph, error.node_id);
            draw_node_outline(*canvas, error_node, .{255,0,0,alpha});
        }
    }
    else
    {
        bytecode_node: = get_node(graph, bytecode_editor.hovered_node_id);
        if bytecode_node != null
        {
            draw_node_outline(*canvas, bytecode_node, .{255,255,255,200});
        }
    }

    if drag_mode == .SELECTING
    {
        imgui_canvas_draw_bounds(*canvas, selection_bounds, Color.{255, 255, 255, 127});
    }

    imgui_canvas_end(*canvas);
    graph_hovered: = ImGui.IsItemHovered(.AllowWhenBlockedByActiveItem);
    if !graph_hovered
    {
        hovered_node = -1;
        hovered_pin = -1;
    }

    if graph_hovered
    {
        if left_mouse_released
        {
            if drag_mode == .PIN
            {
                if hovered_pin >= 0
                {
                    source_pin: = get_pin(graph, dragged_pin);
                    target_pin: = get_pin(graph, hovered_pin);
                    if source_pin.direction != target_pin.direction
                    {
                        connect_pins(source_pin, target_pin);
                        clear_compiler(compiler);
                    }
                }
            }
            else if drag_mode == .NONE
            {
                array_clear(*selection);
                if hovered_node >= 0
                {
                    array_add(*selection, hovered_node);
                }
            }
        }

        // Context Menu Input
        if right_mouse_released
        {
            context_position = graph_mouse_position;
        }

        if left_mouse_pressed
        {
            drag_start = graph_mouse_position;
        }

        if left_mouse_pressed && hovered_pin >= 0
        {
            pin: = get_pin(graph, hovered_pin);
            if alt_down
            {
                clear_pin(pin);
                drag_mode = .DUMMY;
                clear_compiler(compiler);
            }
            else if ctrl_down && pin.target_pin >= 0
            {
                dragged_pin = pin.target_pin;
                previous_dragged_pin_target = pin.id;
                drag_pin_mode = .MOVE;
            }
            else if shift_down && pin.target_pin >= 0
            {
                dragged_pin = pin.target_pin;
                previous_dragged_pin_target = -1;
                drag_pin_mode = .COPY;
            }
            else
            {
                dragged_pin = hovered_pin;
                previous_dragged_pin_target = pin.target_pin;
            }
        }

        if right_mouse_pressed && drag_mode == .PIN
        {
            assert(dragged_pin >= 0);
            connect_pins(get_pin(graph, dragged_pin), get_pin(graph, previous_dragged_pin_target));
            drag_mode = .NONE;
            dragged_pin = -1;
        }

        if drag_mode == .NONE && left_mouse_down && previous_graph_mouse_position == drag_start && graph_mouse_position != drag_start
        {
            if dragged_pin >= 0
            {
                drag_mode = .PIN;
                pin: = get_pin(graph, dragged_pin);
                if can_have_multiple_targets(pin)
                {
                    if drag_pin_mode == .MOVE
                    {
                        clear_pin(get_pin(graph, previous_dragged_pin_target));
                    }
                }
                else
                {
                    clear_pin(pin);
                }
            }
            else if hovered_node >= 0
            {
                drag_mode = .MOVING;
                if !array_find(selection, hovered_node)
                {
                    array_clear(*selection);
                    array_add(*selection, hovered_node);
                }
            }
            else
            {
                drag_mode = .SELECTING;
            }
        }
    }

    if !left_mouse_down
    {
        drag_mode = .NONE;
        drag_pin_mode = .NONE;
        dragged_pin = -1;
    }

    // Context Menu
    if ImGui.BeginPopupContextItem()
    {
        definition_selectable :: (using editor: *GraphEditor, definition: *NodeDefinition)
        {
            if ImGui.Selectable(temp_c_string(definition_signature(definition)))
            {
                node: = add_node(graph, definition, context_position);
                clear_compiler(compiler);
            }
        }

        for definition: graph.definitions
        {
            definition_selectable(editor, definition);
        }

        for definition: node_definitions
        {
            definition_selectable(editor, definition);
        }
        ImGui.EndPopup();
    }

    // Mouse Cursors
    ImGui.SetMouseCursor(.Arrow);
    if drag_mode == .NONE
    {
        if hovered_pin >= 0
        {
            pin: = get_pin(graph, hovered_pin);
            if pin.target_pin >= 0 && ctrl_down
            {
                ImGui.SetMouseCursor(.ResizeAll);
            }
            else
            {
                ImGui.SetMouseCursor(.Cross);
            }
        }
        else if hovered_node >= 0
        {
            ImGui.SetMouseCursor(.ResizeAll);
        }
    }
    else if drag_mode == .PIN && hovered_pin >= 0 && hovered_pin != dragged_pin
    {
        pin1: = get_pin(graph, dragged_pin);
        pin2: = get_pin(graph, hovered_pin);

        if !can_pins_connect(pin1, pin2)
        {
            ImGui.SetMouseCursor(.NotAllowed);
        }
        else
        {
            ImGui.SetMouseCursor(.Cross);
        }
    }

    // Delete
    if ImGui.IsKeyPressed(.ImGuiKey_Delete)
    {
        remove_selection(editor);
    }

    // Copy / paste
    if copy_requested || cut_requested
    {
        push_allocator(temporary_allocator);
        temp_graph: Graph = .{ gcobject_repository = graph.gcobject_repository };
        copy_nodes(*temp_graph, graph, selection);

        serializer: JsonSerializer;
        serializer_begin(*serializer, .WRITE);
        graph_serialize(*serializer, *temp_graph);
        serializer_end(*serializer);
        set_clipboard_text(json_serializer_get_json_string(*serializer, minify = true));

        if cut_requested
        {
            remove_selection(editor);
        }
    }
    if paste_requested
    {
        temp_graph: Graph = .{ gcobject_repository = graph.gcobject_repository };
        success: bool;
        {
            push_allocator(temporary_allocator);
            serializer: JsonSerializer;
            if json_serializer_set_json_string(*serializer, get_clipboard_text())
            {
                serializer_begin(*serializer, .READ);
                success = graph_serialize(*serializer, *temp_graph);
                serializer_end(*serializer);
            }
            else
            {
                log_error("Can't paste malformed json string.");
            }
        }

        if success
        {
            new_nodes: = merge_graphs(graph, *temp_graph);
            array_clear(*selection);
            array_add(*selection, ..new_nodes);
            move_nodes_to_target(graph, new_nodes, graph_mouse_position);
        }
        else
        {
            log_error("Failed to serialize clipboard graph.");
        }
    }

    if ImGui.Begin("debug")
    {
        ImGui.Value("hovered_node", hovered_node);
        ImGui.Value("hovered_pin", hovered_pin);
    }
    ImGui.End();
}

remove_selection :: (using editor: *GraphEditor)
{
    if selection.count == 0 return;

    for id: selection
    {
        remove_node(graph, id);
    }
    array_clear(*selection);
    clear_compiler(compiler);
}

refresh_definition_draw_cache :: (definition: *NodeDefinition)
{
    definition.name_width = imgui_text_width(definition.name.str);

    for *pin: definition.in_pins { pin.name_width = imgui_text_width(pin.name.str); }
    for *pin: definition.out_pins { pin.name_width = imgui_text_width(pin.name.str); }
}

imgui_input_value :: (label: string, value: *Value, gcobject_repository: *GCObjectRepository, width: float = -1) -> bool
{
    c_label: = temp_c_string(label);
    assert(value != null);
    if value.type == .BOOL
    {
        if ImGui.Checkbox(c_label, *value.boolean)
        {
            return true;
        }
    }
    else
    {
        str: = graph_value_to_string(value.*);;
        BUFFER_SIZE :: 256;
        assert(str.count < BUFFER_SIZE-1);
        buffer: [BUFFER_SIZE]u8;
        memcpy(buffer.data, str.data, str.count);
        buffer[str.count] = 0;

        if width >= 0
        {
            ImGui.SetNextItemWidth(width);
        }
        if ImGui.InputText(c_label, buffer.data, BUFFER_SIZE, flags = .AutoSelectAll)
        {
            success, new_value: = string_to_graph_value(value.type, to_string(buffer), gcobject_repository);
            if success
            {
                value.* = new_value;
            }
            return true;
        }
    }
    return false;
}


#scope_file

NODE_ROUNDING :: 1;
NODE_HEADER_HEIGHT :: 2.0;
NODE_X_PADDING :: 0.8;
NODE_Y_PADDING :: 1.0;
NODE_MIN_WIDTH :: 4;
NODE_COLUMN_MARGIN :: 0.8;
PIN_RADIUS :: 0.4;
PIN_LINE_HEIGHT :: 1.5;
PIN_TEXT_MARGIN :: 0.4;
PIN_CONSTANT_MARGIN :: 0.1;

draw_node :: (using editor: *GraphEditor, node: *Node)
{
    bounds: = canvas_to_screen(*canvas, node_bounds(node));
    header_end: = canvas_to_screen(*canvas, node.position + .{node.size.x, -NODE_HEADER_HEIGHT});
    text_pos: = canvas_to_screen(*canvas, node.position + .{NODE_X_PADDING, -0.6});
    zoom: = max(canvas.zoom.x, canvas.zoom.y);
    scale: = zoom * canvas.grid_step;
    rounding: = NODE_ROUNDING * scale;
    font_size: = 13.0 * zoom;


    draw_list: = ImGui.GetWindowDrawList();
    draw_list.AddRectFilled(draw_list, bounds.min, bounds.max, 0xAA121212, rounding);
    draw_list.PushClipRect(draw_list, bounds.min, header_end, true);
    draw_list.AddRectFilled(draw_list, bounds.min, bounds.max, 0xAA1212BB, rounding);
    draw_list.PopClipRect(draw_list);

    // @NOTE(remi): We probably need to preload several font sizes. See ScaleAllSizes() function
    draw_list.AddText(draw_list, null, font_size, text_pos, 0xFFFFFFFF, node.definition.name.str);

    PIN_THICKNESS :: 0.1;
    draw_pins :: (using editor: *GraphEditor, first_pin: s32, font_size: float, direction: PinDirection)
    {
        draw_list: = ImGui.GetWindowDrawList();
        style: = ImGui.GetStyle();
        pin_id: = first_pin;
        direction_sign: = ifx direction == .IN then 1.0 else -1.0;
        while pin_id >= 0
        {
            pin: = get_pin(graph, pin_id);

            text_x_offset: = ifx direction == .IN then PIN_RADIUS + PIN_TEXT_MARGIN else -PIN_RADIUS - PIN_TEXT_MARGIN - pin.definition.name_width;
            text_position: = pin.position + .{text_x_offset, 0.4};

            pin_color: = color_to_u32(pin_type_to_color(pin.definition));
            if pin.definition.kind == .WILDCARD && pin.target_pin >= 0
            {
                pin_color = color_to_u32(pin_type_to_color(get_pin(pin.graph, pin.target_pin).definition));
            }

            fill_color: u32 = xx ifx pin.target_pin >= 0 then pin_color else 0xFF121212;
            draw_list.AddCircleFilled(draw_list, canvas_to_screen(*canvas, pin.position), canvas_to_screen(*canvas, PIN_RADIUS), fill_color);
            draw_list.AddCircle(draw_list, canvas_to_screen(*canvas, pin.position), canvas_to_screen(*canvas, PIN_RADIUS), pin_color, thickness = canvas_to_screen(*canvas, PIN_THICKNESS));
            draw_list.AddText(draw_list, null, font_size, canvas_to_screen(*canvas, text_position), 0xFFFFFFFF, pin.definition.name.str);

            if pin.constant >= 0
            {
                constant: = get_constant(graph, pin.constant);
                key: = tprint("##pin%",pin.id);
                ImGui.SetCursorScreenPos(canvas_to_screen(*canvas, text_position + .{pin.definition.name_width + PIN_CONSTANT_MARGIN, 0.2/* - 0.02 * canvas.zoom.x*/}));
                width: = pin.constant_field_imgui_width * canvas.zoom.x;
                graph_modified: = imgui_input_value(key, constant, graph.gcobject_repository, width);

                if ImGui.IsItemActive()
                {
                    mark_draw_cache_dirty(pin);
                }

                if graph_modified
                {
                    mark_draw_cache_dirty(pin);
                    mark_graph_modified(pin.graph);
                    clear_compiler(compiler);
                }
            }

            pin_id = pin.next_pin;
        }
    }

    draw_pins(editor, node.first_in_pin, font_size, .IN);
    draw_pins(editor, node.first_out_pin, font_size, .OUT);
}

draw_connection :: (canvas: *ImGuiCanvas, a: Vector2, b: Vector2, color: Color)
{
    draw_list: = ImGui.GetWindowDrawList();

    MIN_HANDLE :: 4.0;
    bezier: [4]Vector2;
    bezier[0] = a;
    bezier[3] = b;
    handle_length: = MIN_HANDLE + abs((bezier[3].x - bezier[0].x) * 0.5 - MIN_HANDLE);
    bezier[1] = bezier[0] + .{handle_length, 0};
    bezier[2] = bezier[3] - .{handle_length, 0};

    bezier[0] = canvas_to_screen(canvas, bezier[0]);
    bezier[1] = canvas_to_screen(canvas, bezier[1]);
    bezier[2] = canvas_to_screen(canvas, bezier[2]);
    bezier[3] = canvas_to_screen(canvas, bezier[3]);

    draw_list.AddBezierCubic(
        draw_list, 
        bezier[0], 
        bezier[1], 
        bezier[2], 
        bezier[3], 
        color_to_u32(color), 
        canvas_to_screen(canvas, 0.2)
    );
}

refresh_draw_cache :: (node: *Node)
{
    pins_refresh_draw_cache :: (graph: *Graph, first_pin: s32, start_position: Vector2)
    {
        pin_id: = first_pin;
        i: = 0;
        while pin_id >= 0
        {
            pin: = get_pin(graph, pin_id);
            pin.position = start_position + .{0, -PIN_LINE_HEIGHT * i};
            pin_id = pin.next_pin;
            i += 1;
        }
    }

    compute_column_size :: (graph: *Graph, first_pin: s32) -> count: s32, max_width: float
    {
        style: = ImGui.GetStyle();
        i: s32 = 0;
        pin_id: = first_pin;
        max_width: = 0.0;
        while pin_id >= 0
        {
            pin: = get_pin(graph, pin_id);

            width: = pin.definition.name_width;
            if pin.constant >= 0
            {
                constant: = get_constant(graph, pin.constant);
                if constant.type == .BOOL
                {
                    pin.constant_field_imgui_width = 15.0;
                }
                else
                {
                    pin.constant_field_imgui_width = ImGui.CalcTextSize(temp_c_string(graph_value_to_string(constant))).x + style.FramePadding.x * 2.0;
                }
                width += PIN_CONSTANT_MARGIN + imgui_to_canvas(pin.constant_field_imgui_width);
            }
            else
            {
                pin.constant_field_imgui_width = 0;
            }

            max_width = max(max_width, width);
            pin_id = pin.next_pin;
            i += 1;
        }
        return i, (max_width + PIN_RADIUS * 2.0 + PIN_TEXT_MARGIN);
    }

    node_width: float = NODE_MIN_WIDTH;
    node_width = max(node_width, node.definition.name_width + 2 * NODE_X_PADDING);

    base_y: = node.position.y - NODE_HEADER_HEIGHT - NODE_Y_PADDING;
    x_padding: = NODE_X_PADDING + PIN_RADIUS;

    left_column_count, left_column_width: = compute_column_size(node.graph, node.first_in_pin);
    right_column_count, right_column_width: = compute_column_size(node.graph, node.first_out_pin);

    node_width = max(node_width, left_column_width + NODE_COLUMN_MARGIN + right_column_width + 2 * NODE_X_PADDING);

    node.size = .{ node_width, NODE_HEADER_HEIGHT + NODE_Y_PADDING * 2.0 + PIN_LINE_HEIGHT * (max(left_column_count, right_column_count, 1)-1) };

    pins_refresh_draw_cache(node.graph, node.first_in_pin, .{ node.position.x + x_padding, base_y });
    pins_refresh_draw_cache(node.graph, node.first_out_pin, .{ node.position.x + node_width - x_padding, base_y });
}

pin_type_to_color :: (definition: PinDefinition) -> Color
{
    if definition.kind ==
    {
        case .EXEC; return WHITE;
        case .WILDCARD; return LIGHTGRAY;
        case;
        {
            if definition.type ==
            {
                case .BOOL; return .{149,0,0,255};
                case .INTEGER; return .{31,227,175,255};
                case .FLOAT; return .{56,213,0,255};
                case .STRING; return .{231, 53, 204,255};
                case; return WHITE;
            }
        }
    }
}

node_bounds :: (node: *Node) -> Bounds
{
    return make_bounds(node.position, node.position + .{node.size.x, -node.size.y});
}

move_nodes :: (graph: *Graph, nodes: []s32, offset: Vector2)
{
    if nodes.count == 0 return;

    for node_id: nodes
    {
        node: = get_node(graph, node_id);
        node.position += offset;
        mark_draw_cache_dirty(node);
    }

    mark_graph_modified(graph);
}

MoveAlignment :: enum
{
    TOPLEFT;
    CENTER;
}

move_nodes_to_target :: (graph: *Graph, nodes: []s32, target: Vector2, alignment: MoveAlignment = .CENTER)
{
    if nodes.count == 0 return;

    bounds: Bounds;
    for i: 0..nodes.count-1
    {
        node: = get_node(graph, nodes[i]);

        if table_contains(*graph.dirty_nodes, node.id)
        {
            refresh_draw_cache(node);
            table_remove(*graph.dirty_nodes, node.id);
        }

        if i == 0
        {
            bounds = node_bounds(node);
        }
        else
        {
            bounds = combine(bounds, node_bounds(node));
        }
    }

    reference: Vector2;
    if alignment == 
    {
        case .CENTER; reference = center(bounds);
        case; reference = .{left(bounds), top(bounds)};
    }

    offset: = target - reference;
    move_nodes(graph, nodes, offset);
}

imgui_to_canvas :: inline (value: float) -> float
{
    return value / 16.0;
}

imgui_text_width :: (text: string) -> float
{
    return imgui_to_canvas(ImGui.CalcTextSize(text).x);
}
