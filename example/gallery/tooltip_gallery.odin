package gallery

import "core:fmt"

import "leh:ui"

// Hover each item to see its tooltip.
tooltip_gallery :: proc() {
	id := 0

	if ui.tree_node("Text") {
		ui.button("Save", {id = 1})
		ui.tooltip("Writes the file to disk.")
		ui.same_line()
		ui.button("Long text", {kind = .Secondary, shape = .Outline, id = 2})
		ui.tooltip(
			"A longer tooltip wraps onto several lines once it is wider than the maximum width, so it never grows off the screen.",
		)
		ui.same_line()
		ui.button("Narrow", {kind = .Secondary, shape = .Soft, id = 3})
		ui.tooltip("This one wraps at 140 pixels, so it is tall and thin.", {max_width = 140})
	}

	if ui.tree_node("Delay") {
		for delay in ui.Tooltip_Delay {
			id += 1
			ui.button(
				fmt.ctprintf("%v", delay),
				{kind = .Secondary, shape = .Outline, id = 10 + id},
			)
			ui.tooltip(fmt.ctprintf("delay = .%v", delay), {delay = delay})
			ui.same_line()
		}
		ui.new_line()
	}

	if ui.tree_node("Radius") {
		for radius in ui.Radius {
			id += 1
			ui.button(
				fmt.ctprintf("%v", radius),
				{kind = .Secondary, shape = .Outline, id = 20 + id},
			)
			ui.tooltip(fmt.ctprintf("radius = .%v", radius), {radius = radius})
			ui.same_line()
		}
		ui.new_line()
	}

	if ui.tree_node("Disabled item") {
		ui.button("Delete", {kind = .Danger, disabled = true, id = 30})
		ui.tooltip("You need admin rights to delete this.")
		ui.same_line()
		locked := true
		ui.checkbox("Locked", &locked, {disabled = true, id = 31})
		ui.tooltip("Unlock the document to change this.")
	}

	if ui.tree_node("Rich content") {
		ui.button("Account", {id = 40})
		if ui.tooltip_box({delay = .Normal}) {
			ui.text_colored(ui.theme().text_muted, "Signed in as")
			ui.text("ada@example.com")
			ui.separator()
			ui.alert("Plan", "Pro, renews on the 1st.", {kind = .Info, shape = .Soft, id = 41})
			ui.text_colored(ui.theme().text_muted, "Click to manage your account")
		}
	}
}

/**

static void DemoWindowMenuBar(ImGuiDemoWindowData* demo_data)
{
    if (ImGui::BeginMenuBar())
    {
        if (ImGui::BeginMenu("Menu"))
        {
            IMGUI_DEMO_MARKER("Menu/File");
            ShowExampleMenuFile();
            ImGui::EndMenu();
        }
        if (ImGui::BeginMenu("Examples"))
        {
            IMGUI_DEMO_MARKER("Menu/Examples");
            ImGui::MenuItem("Main menu bar", NULL, &demo_data->ShowMainMenuBar);

            ImGui::SeparatorText("Mini apps");
            ImGui::MenuItem("Assets Browser", NULL, &demo_data->ShowAppAssetsBrowser);
            ImGui::MenuItem("Console", NULL, &demo_data->ShowAppConsole);
            ImGui::MenuItem("Custom rendering", NULL, &demo_data->ShowAppCustomRendering);
            ImGui::MenuItem("Documents", NULL, &demo_data->ShowAppDocuments);
            ImGui::MenuItem("Dockspace", NULL, &demo_data->ShowAppDockSpace);
            ImGui::MenuItem("Image Viewer", NULL, &demo_data->ShowAppImageViewer);
            ImGui::MenuItem("Log", NULL, &demo_data->ShowAppLog);
            ImGui::MenuItem("Property editor", NULL, &demo_data->ShowAppPropertyEditor);
            ImGui::MenuItem("Simple layout", NULL, &demo_data->ShowAppLayout);
            ImGui::MenuItem("Simple overlay", NULL, &demo_data->ShowAppSimpleOverlay);

            ImGui::SeparatorText("Concepts");
            ImGui::MenuItem("Auto-resizing window", NULL, &demo_data->ShowAppAutoResize);
            ImGui::MenuItem("Constrained-resizing window", NULL, &demo_data->ShowAppConstrainedResize);
            ImGui::MenuItem("Fullscreen window", NULL, &demo_data->ShowAppFullscreen);
            ImGui::MenuItem("Long text display", NULL, &demo_data->ShowAppLongText);
            ImGui::MenuItem("Manipulating window titles", NULL, &demo_data->ShowAppWindowTitles);

            ImGui::EndMenu();
        }
        //if (ImGui::MenuItem("MenuItem")) {} // You can also use MenuItem() inside a menu bar!
        if (ImGui::BeginMenu("Tools"))
        {
            IMGUI_DEMO_MARKER("Menu/Tools");
            ImGuiIO& io = ImGui::GetIO();
#ifndef IMGUI_DISABLE_DEBUG_TOOLS
            const bool has_debug_tools = true;
#else
            const bool has_debug_tools = false;
#endif
            ImGui::MenuItem("Metrics/Debugger", NULL, &demo_data->ShowMetrics, has_debug_tools);
            if (ImGui::BeginMenu("Debug Options"))
            {
                ImGui::BeginDisabled(!has_debug_tools);
                ImGui::Checkbox("Highlight ID Conflicts", &io.ConfigDebugHighlightIdConflicts);
                ImGui::EndDisabled();
                ImGui::Checkbox("Assert on error recovery", &io.ConfigErrorRecoveryEnableAssert);
                ImGui::TextDisabled("(see Demo->Configuration for more)");
                ImGui::EndMenu();
            }
            ImGui::MenuItem("Debug Log", NULL, &demo_data->ShowDebugLog, has_debug_tools);
            ImGui::MenuItem("ID Stack Tool", NULL, &demo_data->ShowIDStackTool, has_debug_tools);
            bool is_debugger_present = io.ConfigDebugIsDebuggerPresent;
            if (ImGui::MenuItem("Item Picker", NULL, false, has_debug_tools))// && is_debugger_present))
                ImGui::DebugStartItemPicker();
            if (!is_debugger_present)
                ImGui::SetItemTooltip("Requires io.ConfigDebugIsDebuggerPresent=true to be set.\n\nWe otherwise disable some extra features to avoid casual users crashing the application.");
            ImGui::MenuItem("Style Editor", NULL, &demo_data->ShowStyleEditor);
            ImGui::MenuItem("About Dear ImGui", NULL, &demo_data->ShowAbout);

            ImGui::EndMenu();
        }
        ImGui::EndMenuBar();
    }
}

*/
