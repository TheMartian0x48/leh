package gallery

import "leh:ui"

// The bar needs its own window with the .MenuBar flag; right-click the button
// for a context menu.
menu_gallery :: proc() {
	@(static) show_grid := true
	@(static) show_rulers: bool
	@(static) last: cstring = "(nothing yet)"

	if ui.panel("menu_demo", {dims = {0, 160}, border = true, menu_bar = true}) {
		if ui.menu_bar() {
			if ui.menu("File") {
				if ui.menu_item("New", {shortcut = "Ctrl+N"}) {last = "New"}
				if ui.menu_item("Open", {shortcut = "Ctrl+O"}) {last = "Open"}
				if ui.menu("Recent") {
					if ui.menu_item("notes.txt") {last = "notes.txt"}
					if ui.menu_item("todo.md") {last = "todo.md"}
				}
				ui.separator()
				if ui.menu_item("Save", {shortcut = "Ctrl+S", disabled = true}) {}
				if ui.menu_item("Delete", {danger = true}) {last = "Delete"}
			}
			if ui.menu("View") {
				ui.menu_toggle("Grid", &show_grid)
				ui.menu_toggle("Rulers", &show_rulers)
			}
			if ui.menu("Disabled", {disabled = true}) {}
		}
		ui.text("Last action: %s", last)
	}

	ui.spacing()
	ui.button("Right-click me", {id = 1})
	if ui.context_menu() {
		if ui.menu_item("Copy", {shortcut = "Ctrl+C"}) {last = "Copy"}
		if ui.menu_item("Paste", {shortcut = "Ctrl+V"}) {last = "Paste"}
		ui.separator()
		if ui.menu_item("Remove", {danger = true}) {last = "Remove"}
	}
}
