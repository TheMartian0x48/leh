package gallery

import "core:fmt"

import "leh:ui"

Theme :: enum {
	Light,
	Dark,
	System,
}

// Draws every size, vertical and horizontal groups, an int-backed group and
// the disabled state. Values are static so selections survive between frames.
radio_gallery :: proc() {
	@(static) sizes: [len(ui.Size)]Theme
	@(static) vertical: Theme
	@(static) horizontal: Theme
	@(static) number: int = 2
	id := 0

	ui.separator_text("Size")
	for size in ui.Size {
		ui.text_colored(ui.theme().text_muted, "{{size = .%v}}", size)
		for theme, i in Theme {
			id += 1
			ui.radio(
				fmt.ctprintf("%v", theme),
				&sizes[size],
				theme,
				{size = size, horizontal = i > 0, id = id},
			)
		}
	}

	ui.separator_text("Vertical")
	ui.text_colored(ui.theme().text_muted, "{}")
	for theme in Theme {
		id += 1
		ui.radio(fmt.ctprintf("%v", theme), &vertical, theme, {id = id})
	}

	ui.separator_text("Horizontal")
	ui.text_colored(ui.theme().text_muted, "{horizontal = true}")
	for theme, i in Theme {
		id += 1
		ui.radio(fmt.ctprintf("%v", theme), &horizontal, theme, {horizontal = i > 0, id = id})
	}

	ui.separator_text("Int value")
	ui.text_colored(ui.theme().text_muted, "{{value = %d}}", number)
	for n in 1 ..= 3 {
		id += 1
		ui.radio(fmt.ctprintf("%d", n), &number, n, {horizontal = n > 1, id = id})
	}

	ui.separator_text("Disabled")
	ui.text_colored(ui.theme().text_muted, "{disabled = true}")
	fixed := Theme.Dark
	for theme, i in Theme {
		ui.radio(
			fmt.ctprintf("%v##disabled", theme),
			&fixed,
			theme,
			{horizontal = i > 0, disabled = true},
		)
	}
}
