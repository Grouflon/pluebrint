#load "graph.jai";
#load "compiler.jai";
#load "vm.jai";

TEST_FILE_PATH :: "temp/test.pb";

AppSettings :: struct
{
    imgui_demo_open: bool; @serialize
    edited_file: string; @serialize
}
app_settings: AppSettings;

// Application callbacks
init :: ()
{
    start_definition = register_node_definition("start",
        .[
        ],
        .[
            exec_pin(),
        ],
        (compiler: *Compiler)
        {
            execute_out_pin(compiler, 0);
        }
    );
    register_node_definition("print",
        .[
            exec_pin("in"),
            float_pin("number", 1.0),
        ],
        .[
            exec_pin("out"),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 1);
            emit_byte(compiler, .PRINT);
            execute_out_pin(compiler, 0);
        }
    );
    register_node_definition("+",
        .[
            float_pin(),
            float_pin(),
        ],
        .[
            float_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
            evaluate_in_pin(compiler, 1);
            emit_byte(compiler, .ADD);
        }
    );

    graph_load(*graph, app_settings.edited_file);
}

shutdown :: ()
{
    compiler_shutdown(*compiler);
    chunk_release(*chunk);
    graph_shutdown(*graph);
    array_reset(*selection);
    vm_shutdown(*vm);
    free(app_settings.edited_file);
}

start_definition: *NodeDefinition;
graph: Graph;
graph_canvas: ImGuiCanvas = .{
    grid_step = 16.0
};
chunk: Chunk;
compiler: Compiler;
vm: VM;

DragMode :: enum
{
    NONE;
    SELECTING;
    MOVING;
    PIN;
    DUMMY;
}

context_position: Vector2;
selection: [..]s32;
drag_start: Vector2;
dragged_pin: s32;
drag_mode: DragMode;
has_local_modifications: bool;

update :: (dt: float)
{
    cached_app_settings: = app_settings;

    // Input
    if is_pressed(.ESCAPE) { yae_request_close(); }
    new_requested: = ImGui.IsKeyChordPressed(xx(ImGui.Key.ImGuiMod_Ctrl | ImGui.Key.ImGuiKey_N));
    save_requested: = ImGui.IsKeyChordPressed(xx(ImGui.Key.ImGuiMod_Ctrl | ImGui.Key.ImGuiKey_S));
    save_as_requested: = ImGui.IsKeyChordPressed(xx(ImGui.Key.ImGuiMod_Ctrl | ImGui.Key.ImGuiMod_Shift | ImGui.Key.ImGuiKey_S));
    open_requested: = ImGui.IsKeyChordPressed(xx(ImGui.Key.ImGuiMod_Ctrl | ImGui.Key.ImGuiKey_O));
    left_mouse_pressed: = ImGui.IsMouseClicked(.Left);
    left_mouse_down: = ImGui.IsMouseDown(.Left);
    left_mouse_released: = ImGui.IsMouseReleased(.Left);
    right_mouse_pressed: = ImGui.IsMouseClicked(.Right);
    right_mouse_down: = ImGui.IsMouseDown(.Right);
    right_mouse_released: = ImGui.IsMouseReleased(.Right);
    alt_down: = ImGui.IsKeyDown(.Mod_Alt);

    // Main menu
    if ImGui.BeginMainMenuBar()
    {
        if ImGui.BeginMenu("File")
        {
            if ImGui.MenuItem("New", "Ctrl+N") {
                new_requested = true;
            }

            if ImGui.MenuItem("Open", "Ctrl+O") {
                open_requested = true;
            }

            if ImGui.MenuItem("Save", "Ctrl+S") {
                save_requested = true;
            }
            if ImGui.MenuItem("Save As", "Ctrl+Shift+S") {
                save_as_requested = true;
            }
            

            ImGui.Separator();

            ImGui.MenuItem("ImGuiDemo", "", *app_settings.imgui_demo_open);

            ImGui.Separator();

            if ImGui.MenuItem("Exit", "Esc") { yae_request_close(); }

            ImGui.EndMenu();
        }
    }
    ImGui.EndMainMenuBar();

    // Demo window
    if app_settings.imgui_demo_open
    {
        ImGui.ShowDemoWindow(*app_settings.imgui_demo_open);
    }

    // Save / Load
    if new_requested
    {
        graph_shutdown(*graph);
        on_graph_file_changed("");
        clear_bytecode();
    }
    if save_requested
    {
        if file_exists(app_settings.edited_file)
        {
            graph_save(*graph, app_settings.edited_file);
            has_local_modifications = false;
        }
        else
        {
            save_as_requested = true;
        }
    }
    if save_as_requested
    {
        success, path: = save_file_dialog("data://scripts", "pb", "pluebrint script");
        if success
        {
            if graph_save(*graph, path)
            {
                on_graph_file_changed(path);
            }
        }
    }
    if open_requested
    {
        success, path: = open_file_dialog("data://scripts", "pb", "pluebrint script");
        if success
        {
            if graph_load(*graph, path)
            {
                on_graph_file_changed(path);
                clear_bytecode();
            }
        }
    }

    // Graph windows
    dockspace_id: = ImGui.GetID("pluebrint_dockspace");
    pluebrint_window_class: = ImGui.WindowClass.{ ClassId = dockspace_id };

    flags: ImGui.WindowFlags = .NoDecoration | .NoMove | .NoSavedSettings | .NoBringToFrontOnFocus;
    viewport: = ImGui.GetMainViewport();
    ImGui.SetNextWindowPos(viewport.WorkPos);
    ImGui.SetNextWindowSize(viewport.WorkSize);
    if ImGui.Begin("main", null, flags)
    {
        // Dockspace
        dockspace_size: = max(ImGui.GetContentRegionAvail(), xy(16));

        // Build default dockspace
        if ImGui.DockBuilderGetNode(dockspace_id) == null
        {
            ImGui.DockBuilderRemoveNode(dockspace_id); // Clear out existing layout
            ImGui.DockBuilderAddNode(dockspace_id, cast(ImGui.DockNodeFlags) ImGui.DockNodeFlagsPrivate_.DockNodeFlags_DockSpace); // Add empty node
            ImGui.DockBuilderSetNodeSize(dockspace_id, dockspace_size);

            dock_main_id: = dockspace_id; // This variable will track the document node, however we are not using it here as we aren't docking anything into it.
            dock_id_right: = ImGui.DockBuilderSplitNode(dock_main_id, .ImGuiDir_Right, 0.30, null, *dock_main_id);
            dock_id_bottom: = ImGui.DockBuilderSplitNode(dock_main_id, .ImGuiDir_Down, 0.40, null, *dock_main_id);

            ImGui.DockBuilderDockWindow("bytecode", dock_id_right);
            ImGui.DockBuilderDockWindow("output", dock_id_bottom);
            ImGui.DockBuilderDockWindow("graph", dock_main_id);
            ImGui.DockBuilderFinish(dockspace_id);
        }
        else
        {
            ImGui.DockSpace(dockspace_id, *dockspace_size, flags = .ImGuiDockNodeFlags_AutoHideTabBar, window_class = *pluebrint_window_class);
        }
    }
    ImGui.End();

    hovered_node: s32 = -1;
    hovered_pin: s32 = -1;

    // Graph
    ImGui.SetNextWindowClass(*pluebrint_window_class);
    // ImGui.PushStyleVar(.WindowPadding, .{1,1});
    if ImGui.Begin("graph")
    {
        graph_mouse_position: = screen_to_canvas(*graph_canvas, ImGui.GetMousePos());
        previous_graph_mouse_position: = screen_to_canvas(*graph_canvas, ImGui.GetIO().MousePosPrev);
        delta: = graph_mouse_position - previous_graph_mouse_position;

        // Refresh cache
        for _, id: graph.dirty_nodes
        {
            node: = get_node(*graph, id);
            refresh_draw_cache(node);
        }
        table_clear(*graph.dirty_nodes);

        // Graph
        imgui_canvas_begin(*graph_canvas);

        ImGui.SetWindowFontScale(graph_canvas.zoom.x); // for drawing input fields

        draw_list: = ImGui.GetWindowDrawList();

        // Selection
        selection_bounds: Bounds;
        if drag_mode == .SELECTING
        {
            array_clear(*selection);
            selection_bounds = make_bounds(drag_start, graph_mouse_position);
        }

        for id: selection
        {
            node: = get_node(*graph, id);
            if drag_mode == .MOVING
            {
                node.position += delta;
                mark_draw_cache_dirty(node);
                on_graph_modified();
            }
        }

        // Pins
        squared_detection_distance: = pow(PIN_RADIUS * 1.1, 2);
        for pin: graph.pins
        {
            if distance_squared(pin.position, graph_mouse_position) <= squared_detection_distance
            {
                hovered_pin = pin.id;
            }

            if pin.direction == .OUT && pin.target_pin >= 0
            {
                target_pin: = get_pin(*graph, pin.target_pin);
                draw_connection(*graph_canvas, pin.position, target_pin.position, pin_type_to_color(pin.definition));
            }
        }

        if drag_mode == .PIN
        {
            assert(dragged_pin >= 0);
            pin: = get_pin(*graph, dragged_pin);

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

            draw_connection(*graph_canvas, a, b, pin_type_to_color(pin.definition));
        }

        for node: graph.nodes
        {
            draw_node(*graph_canvas, node);

            bounds: = node_bounds(node);
            if collision_bounds_bounds(selection_bounds, bounds)
            {
                array_add(*selection, node.id);
            }

            if hovered_pin < 0 && collision_point_bounds(graph_mouse_position, bounds)
            {
                hovered_node = node.id;
            }
        }

        for id: selection
        {
            SELECTION_THICKNESS :: 0.3;
            SELECTION_MARGIN :: 0.2;
            node: = get_node(*graph, id);

            additional_radius: = SELECTION_MARGIN + SELECTION_THICKNESS * 0.5;
            bounds: = node_bounds(node);
            bounds = dilate(bounds, additional_radius);

            imgui_canvas_draw_bounds(*graph_canvas, bounds, .{255,196,57,255}, SELECTION_THICKNESS, NODE_ROUNDING + additional_radius, .SCALE_THICKNESS|.SCALE_ROUNDING);
        }

        if drag_mode == .SELECTING
        {
            imgui_canvas_draw_bounds(*graph_canvas, selection_bounds, Color.{255, 255, 255, 127});
        }

        imgui_canvas_end(*graph_canvas);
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
                        source_pin: = get_pin(*graph, dragged_pin);
                        target_pin: = get_pin(*graph, hovered_pin);
                        if source_pin.direction != target_pin.direction
                        {
                            connect_pins(source_pin, target_pin);
                            on_graph_modified();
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
                if alt_down && hovered_pin >= 0
                {
                    pin: = get_pin(*graph, hovered_pin);
                    clear_pin(pin);
                    drag_mode = .DUMMY;
                    on_graph_modified();
                }

                // Selection
                drag_start = graph_mouse_position;
                dragged_pin = hovered_pin;
            }

            if drag_mode == .NONE && left_mouse_down && previous_graph_mouse_position == drag_start && graph_mouse_position != drag_start
            {
                if dragged_pin >= 0
                {
                    drag_mode = .PIN;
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

        if left_mouse_released
        {
            drag_mode = .NONE;
            dragged_pin = -1;
        }

        // Context Menu
        if ImGui.BeginPopupContextItem()
        {
            for definition: node_definitions
            {
                if ImGui.Selectable(temp_c_string(definition.name.str))
                {
                    node: = add_node(*graph, definition, context_position);
                    on_graph_modified();
                }
            }
            ImGui.EndPopup();
        }
    }
    // ImGui.PopStyleVar();
    ImGui.End();

    // Properties
    ImGui.SetNextWindowClass(*pluebrint_window_class);
    if ImGui.Begin("bytecode")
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
                start_compilation(*compiler, *chunk, starting_node);
            }

            if compiler.compilation_status == .SUCCESS
            {
                vm_init(*vm, *chunk);
                vm_run(*vm);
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
                clear_bytecode();
            }
        }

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
                    ImGui.TextColored(.{0.14,0.21,0.31,1}, "%", graph_value_to_string(chunk.constants[constant_index]));

                    return index + 3;
                }
                case; return index + 1;
            }
        }

        i: s32 = 0;
        while i < chunk.code.count
        {
            i = write_code_line(*chunk, i);
        }
        
        // ImGui.Value("hov", graph_hovered);
        // ImGui.Value("pgmp", previous_graph_mouse_position);
        // ImGui.Value("gmp", graph_mouse_positi1on);
        // ImGui.Value("min", selection_bounds.min);
        // ImGui.Value("max", selection_bounds.max);
        // ImGui.Value("is_selecting", drag_mode);
    }
    ImGui.End();

    // Output
    ImGui.SetNextWindowClass(*pluebrint_window_class);
    if ImGui.Begin("output")
    {
        if ImGui.Button("clear")
        {
            vm_clear_log(*vm);
        }
        for s: vm.log
        {
            ImGui.Text("%", s);
        }
        // ImGui.Text("output");
    }
    ImGui.End();

    ImGui.SetMouseCursor(.Arrow);
    if drag_mode == .NONE
    {
        if hovered_pin >= 0
        {
            ImGui.SetMouseCursor(.Cross);
        }
        else if hovered_node >= 0
        {
            ImGui.SetMouseCursor(.ResizeAll);
        }
    }
    else if drag_mode == .PIN && hovered_pin >= 0 && hovered_pin != dragged_pin
    {
        pin1: = get_pin(*graph, dragged_pin);
        pin2: = get_pin(*graph, hovered_pin);

        if !can_pins_connect(pin1, pin2)
        {
            ImGui.SetMouseCursor(.NotAllowed);
        }
        else
        {
            ImGui.SetMouseCursor(.Cross);
        }
    }

    if ImGui.IsKeyPressed(.ImGuiKey_Delete)
    {
        for id: selection
        {
            remove_node(*graph, id);
            on_graph_modified();
        }
        array_clear(*selection);
    }

    // update window title
    title: string = "(unsaved script)";
    if app_settings.edited_file.count > 0
    {
        title = app_settings.edited_file;
    }
    set_window_title(tprint("plueprint - %%", title, ifx has_local_modifications then "*" else ""));

    if memcmp(*app_settings, *cached_app_settings, size_of(AppSettings)) != 0
    {
        mark_settings_dirty();
    }
}

draw :: ()
{
    clear_background();
}

draw_node :: (canvas: *ImGuiCanvas, node: *Node)
{
    bounds: = canvas_to_screen(canvas, node_bounds(node));
    header_end: = canvas_to_screen(canvas, node.position + .{node.size.x, -NODE_HEADER_HEIGHT});
    text_pos: = canvas_to_screen(canvas, node.position + .{NODE_X_PADDING, -0.6});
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
    draw_pins :: (canvas: *ImGuiCanvas, graph: *Graph, first_pin: s32, font_size: float, direction: PinDirection)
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
            fill_color: u32 = xx ifx pin.target_pin >= 0 then pin_color else 0xFF121212;
            draw_list.AddCircleFilled(draw_list, canvas_to_screen(canvas, pin.position), canvas_to_screen(canvas, PIN_RADIUS), fill_color);
            draw_list.AddCircle(draw_list, canvas_to_screen(canvas, pin.position), canvas_to_screen(canvas, PIN_RADIUS), pin_color, thickness = canvas_to_screen(canvas, PIN_THICKNESS));
            draw_list.AddText(draw_list, null, font_size, canvas_to_screen(canvas, text_position), 0xFFFFFFFF, pin.definition.name.str);

            if pin.constant >= 0
            {
                constant: = get_constant(graph, pin.constant);

                ImGui.SetCursorScreenPos(canvas_to_screen(canvas, text_position + .{pin.definition.name_width + PIN_CONSTANT_MARGIN, 0.2/* - 0.02 * canvas.zoom.x*/}));

                str: = graph_value_to_string(constant.*);;
                key: = temp_c_string(tprint("##pin%",pin.id));
                BUFFER_SIZE :: 256;
                assert(str.count < BUFFER_SIZE-1);
                buffer: [BUFFER_SIZE]u8;
                memcpy(buffer.data, str.data, str.count);
                buffer[str.count] = 0;

                ImGui.SetNextItemWidth(pin.constant_field_imgui_width * canvas.zoom.x);
                if ImGui.InputText(key, buffer.data, BUFFER_SIZE)
                {
                    mark_draw_cache_dirty(pin);
                    success, value: = string_to_graph_value(constant.type, to_string(buffer));
                    if success
                    {
                        constant.* = value;
                    }
                    on_graph_modified();
                }
                if ImGui.IsItemActive()
                {
                    mark_draw_cache_dirty(pin);
                }
            }

            pin_id = pin.next_pin;
        }
    }

    draw_pins(canvas, node.graph, node.first_in_pin, font_size, .IN);
    draw_pins(canvas, node.graph, node.first_out_pin, font_size, .OUT);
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

node_bounds :: (node: *Node) -> Bounds
{
    return make_bounds(node.position, node.position + .{node.size.x, -node.size.y});
}

pin_type_to_color :: (definition: PinDefinition) -> Color
{
    if definition.kind ==
    {
        case .EXEC; return WHITE;
        case;
        {
            if definition.type ==
            {
                case .BOOL; return .{149,0,0,255};
                case .INTEGER; return .{31,227,175,255};
                case .FLOAT; return .{56,213,0,255};
                case; return WHITE;
            }
        }
    }
}

on_graph_file_changed :: (path: string)
{
    free(app_settings.edited_file);
    app_settings.edited_file = copy_string(path);
    has_local_modifications = false;
}

on_graph_modified :: ()
{
    has_local_modifications = true;
    clear_bytecode();
}

clear_bytecode :: ()
{
    chunk_reset(*chunk);
    compiler.compilation_status = .NONE;
}

// Boilerplate
main :: ()
{
    // Init
    register_settings_section("pb", *app_settings);
    yae_init(800, 600, "pluebrint");
    init();

    // Loop
    yae_loop(update, draw);
    if OS == .WASM return; // wasm needs to exit immediately. Everything will happen async later

    // Shutdown
    shutdown();
    yae_shutdown();
}

// === Loads ===
#if OS == .WASM
{
    // @NOTE(remi): We can remove this with functions that send callbacks as argument to wasm
    #load "../modules/yae/wasm_export.jai";
}

// === Imports ===
#scope_file
#import "Basic"()(MEMORY_DEBUGGER = YAE_DEBUG_MEMORY);
#import "yae";

#import "Math";
