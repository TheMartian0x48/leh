package gallery

import "core:fmt"

import "leh:ui"

// Draws every size, every radius, and the disabled state.
// Values are kept in a static array so toggles survive between frames.
checkbox_gallery :: proc() {
	@(static) checked: [64]bool
	@(static) initialised: bool
	if !initialised {
		for i in 0 ..< len(checked) {
			checked[i] = i % 2 == 0
		}
		initialised = true
	}
	n := 0

	ui.separator_text("Size")
	for size in ui.Size {
		ui.text_colored(ui.theme().text_muted, "{{size = .%v}}", size)
		ui.checkbox("Checked", &checked[n], {size = size, id = n})
		n += 1
		ui.same_line()
		ui.checkbox("Unchecked", &checked[n], {size = size, id = n})
		n += 1
	}

	ui.separator_text("Radius")
	for radius in ui.Radius {
		ui.checkbox(fmt.ctprintf("%v", radius), &checked[n], {radius = radius, id = n})
		n += 1
		ui.same_line()
	}
	ui.new_line()

	ui.separator_text("Disabled")
	on, off := true, false
	ui.checkbox("Checked##disabled", &on, {disabled = true})
	ui.same_line()
	ui.checkbox("Unchecked##disabled", &off, {disabled = true})
}
