package gallery

import "leh:ui"

Palette_Entry :: enum {
	New_File,
	Open_File,
	Save,
	Save_All,
	Close_Tab,
	Toggle_Sidebar,
	Toggle_Theme,
	Settings,
}

PALETTE_ENTRIES := []ui.Select_Option(Palette_Entry) {
	{label = "New File", value = .New_File},
	{label = "Open File", value = .Open_File},
	{label = "Save", value = .Save},
	{label = "Save All", value = .Save_All},
	{label = "Close Tab", value = .Close_Tab, disabled = true},
	{label = "Toggle Sidebar", value = .Toggle_Sidebar},
	{label = "Toggle Theme", value = .Toggle_Theme},
	{label = "Settings", value = .Settings},
}

// Ctrl+P (Cmd+P on macOS) opens a quick-open palette; the button does the same.
palette_gallery :: proc() {
	@(static) p: ui.Palette
	@(static) last: Maybe(Palette_Entry)

	ui.text_wrapped(
		"Press Ctrl+P (Cmd+P on macOS) to open the palette. Type a few letters, move with Up / Down, press Enter.",
	)
	ui.spacing()
	if ui.button(ui.ICON_MAGNIFYING_GLASS + "  Open palette") {
		ui.palette_show(&p)
	}

	if entry, ok := ui.palette(&p, PALETTE_ENTRIES, {shortcut = .P, placeholder = "Run..."}); ok {
		last = entry
	}

	ui.spacing()
	if entry, ok := last.?; ok {
		ui.text("Picked: %s", fmt_entry(entry))
	} else {
		ui.text_colored(ui.theme().text_muted, "Nothing picked yet")
	}
}

@(private)
fmt_entry :: proc(e: Palette_Entry) -> cstring {
	for o in PALETTE_ENTRIES {
		if o.value == e {
			return o.label
		}
	}
	return ""
}
