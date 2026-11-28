package gallery

import "leh:ui"

// A popup opens from a button with popup_open and is drawn every frame.
popup_gallery :: proc() {
	@(static) grid := true
	@(static) snap: bool
	@(static) last: cstring = "(nothing yet)"

	ui.separator_text("Popup")
	ui.text_colored(ui.theme().text_muted, "closes on a click outside or Escape")
	if ui.button("Options", {kind = .Secondary, shape = .Outline, id = 1}) {
		ui.popup_open("options")
	}
	if ui.popup("options") {
		ui.checkbox("Show grid", &grid)
		ui.checkbox("Snap to grid", &snap)
		ui.spacing()
		if ui.button("Done", {id = 2}) {ui.popup_close()}
	}

	ui.separator_text("Modal")
	ui.text_colored(ui.theme().text_muted, "{modal = true, width = 320}")
	if ui.button("Delete everything", {kind = .Danger, id = 3}) {
		ui.popup_open("confirm")
	}
	if ui.popup("confirm", {modal = true, width = 320, radius = .Round}) {
		ui.text_wrapped("This removes every item. It can't be undone.")
		ui.spacing()
		if ui.button("Delete", {kind = .Danger, id = 4}) {
			last = "Deleted"
			ui.popup_close()
		}
		ui.same_line()
		if ui.button("Cancel", {kind = .Secondary, shape = .Outline, id = 5}) {
			last = "Cancelled"
			ui.popup_close()
		}
	}

	ui.spacing()
	ui.text("Last action: %s", last)
}
