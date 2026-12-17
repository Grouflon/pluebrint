#load "compiler.jai";
#load "definitions.jai";
#load "gc.jai";
#load "graph.jai";
#load "node_definition.jai";
#load "value.jai";
#load "vm.jai";
#load "editor/bytecode_editor.jai";
#load "editor/graph_editor.jai";
#load "editor/graph_explorer.jai";

AppSettings :: struct
{
    imgui_demo_open: bool; @serialize
    edited_file: string; @serialize
}
app_settings: AppSettings;

gcobject_repository: GCObjectRepository;
graph: Graph;
chunk: Chunk;
compiler: Compiler;
vm: VM;

graph_explorer: GraphExplorer;
graph_editor: GraphEditor;
bytecode_editor: BytecodeEditor;

// Application callbacks
init :: ()
{
    graph.gcobject_repository = *gcobject_repository;
    compiler.gcobject_repository = *gcobject_repository;
    vm.gcobject_repository = *gcobject_repository;

    graph_load(*graph, app_settings.edited_file, false);

    register_base_node_definitions();
    register_globals_definitions(*graph);
    for node: graph.nodes
    {
        refresh_data_cache(node);
    }

    compiler.chunk = *chunk;

    graph_explorer.graph = *graph;
    graph_explorer.compiler = *compiler;

    graph_editor.graph = *graph;
    graph_editor.compiler = *compiler;
    graph_editor.bytecode_editor = *bytecode_editor;

    bytecode_editor.graph = *graph;
    bytecode_editor.compiler = *compiler;
    bytecode_editor.vm = *vm;
}

shutdown :: ()
{
    compiler_shutdown(*compiler);
    chunk_release(*chunk);
    graph_shutdown(*graph);
    vm_shutdown(*vm);
    graph_editor_shutdown(*graph_editor);
    bytecode_editor_shutdown(*bytecode_editor);
    gcobject_repository_shutdown(*gcobject_repository);
    free(app_settings.edited_file);
    app_settings.edited_file = "";
}

update :: (dt: float)
{
    cached_app_settings: = app_settings;

    // Input
    if is_pressed(.ESCAPE) { yae_request_close(); }
    new_requested: = ImGui.IsKeyChordPressed(xx(ImGui.Key.ImGuiMod_Ctrl | ImGui.Key.ImGuiKey_N));
    save_requested: = ImGui.IsKeyChordPressed(xx(ImGui.Key.ImGuiMod_Ctrl | ImGui.Key.ImGuiKey_S));
    save_as_requested: = ImGui.IsKeyChordPressed(xx(ImGui.Key.ImGuiMod_Ctrl | ImGui.Key.ImGuiMod_Shift | ImGui.Key.ImGuiKey_S));
    open_requested: = ImGui.IsKeyChordPressed(xx(ImGui.Key.ImGuiMod_Ctrl | ImGui.Key.ImGuiKey_O));
    reload_requested: = ImGui.IsKeyChordPressed(xx(ImGui.Key.ImGuiMod_Ctrl | ImGui.Key.ImGuiKey_R));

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
            if ImGui.MenuItem("Reload", "Ctrl+R") {
                reload_requested = true;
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
        clear_compiler(*compiler);
    }
    if save_requested
    {
        if file_exists(app_settings.edited_file)
        {
            graph_save(*graph, app_settings.edited_file);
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
                clear_compiler(*compiler);
            }
        }
    }

    if reload_requested
    {
        if file_exists(app_settings.edited_file)
        {
            if graph_load(*graph, app_settings.edited_file)
            {
                on_graph_file_changed(app_settings.edited_file);
                clear_compiler(*compiler);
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
            dock_id_left: = ImGui.DockBuilderSplitNode(dock_main_id, .ImGuiDir_Left, 0.12, null, *dock_main_id);
            dock_id_right: = ImGui.DockBuilderSplitNode(dock_main_id, .ImGuiDir_Right, 0.25, null, *dock_main_id);
            dock_id_bottom: = ImGui.DockBuilderSplitNode(dock_id_right, .ImGuiDir_Down, 0.40, null, *dock_id_right);

            ImGui.DockBuilderDockWindow("explorer", dock_id_left);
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

    // Graph
    ImGui.SetNextWindowClass(*pluebrint_window_class);
    if ImGui.Begin("graph")
    {
        graph_editor_update(*graph_editor);
    }
    ImGui.End();

    // Explorer
    ImGui.SetNextWindowClass(*pluebrint_window_class);
    if ImGui.Begin("explorer")
    {
        graph_explorer_update(*graph_explorer);
    }
    ImGui.End();

    // Bytecode
    ImGui.SetNextWindowClass(*pluebrint_window_class);
    if ImGui.Begin("bytecode")
    {
        bytecode_editor_update(*bytecode_editor);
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

    // update window title
    title: string = "(unsaved script)";
    if app_settings.edited_file.count > 0
    {
        title = app_settings.edited_file;
    }
    set_window_title(tprint("plueprint - %%", title, ifx graph.has_local_modifications then "*" else ""));

    if memcmp(*app_settings, *cached_app_settings, size_of(AppSettings)) != 0
    {
        mark_settings_dirty();
    }
}

draw :: ()
{
    clear_background();
}

on_graph_file_changed :: (path: string)
{
    previous_edited_file: = app_settings.edited_file;
    app_settings.edited_file = copy_string(path);
    free(previous_edited_file);
    array_clear(*graph_editor.selection);
    mark_settings_dirty();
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
