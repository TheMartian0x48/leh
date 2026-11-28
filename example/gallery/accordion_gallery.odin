package gallery

import "leh:ui"

// Sections can hold any ImGui content. The accordion state is static so it
// survives between frames.
accordion_gallery :: proc() {
	@(static) group: ui.Accordion
	@(static) sound, music, vsync: bool
	@(static) clicks: int
	@(static) inner: ui.Accordion

	ui.checkbox("Only one section open at a time", &group.exclusive)
	if group.exclusive && card(group.open) > 1 {
		group.open = {min_open(group.open)}
	}
	ui.spacing()

	if ui.accordion(&group, 0, ui.ICON_SPEAKER_HIGH + "  Audio") {
		ui.checkbox("Enable sound", &sound)
		ui.checkbox("Enable music", &music, {disabled = !sound})
		ui.text_colored(ui.theme().text_muted, "Music needs sound to be on.")
	}

	if ui.accordion(&group, 1, ui.ICON_MONITOR + "  Video") {
		ui.checkbox("Vsync", &vsync, {size = .Small})
		ui.separator()
		ui.text("Resolution")
		ui.button("1280x720", {kind = .Secondary, shape = .Outline})
		ui.same_line()
		ui.button("1920x1080", {kind = .Secondary, shape = .Outline})
	}

	if ui.accordion(&group, 2, ui.ICON_CURSOR_CLICK + "  Actions") {
		if ui.button(ui.ICON_PLUS + " Add") {
			clicks += 1
		}
		ui.same_line()
		if ui.button(ui.ICON_TRASH + " Clear", {kind = .Danger, shape = .Soft}) {
			clicks = 0
		}
		ui.text("Clicked %d times", i32(clicks))
	}

	if ui.accordion(&group, 3, ui.ICON_TREE_STRUCTURE + "  Nested") {
		ui.text_wrapped("Another accordion lives inside this section.")
		if ui.accordion(&inner, 0, "Inner A") {
			ui.text("Inner content A")
		}
		if ui.accordion(&inner, 1, "Inner B") {
			ui.text("Inner content B")
		}
	}

	_ = ui.accordion(&group, 4, ui.ICON_LOCK + "  Disabled", {disabled = true})
}

@(private)
min_open :: proc(s: bit_set[0 ..< 64]) -> int {
	for i in s {
		return i
	}
	return 0
}
