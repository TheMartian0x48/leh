package gallery

import "core:fmt"

import "leh:ui"

// Every kind x shape combination, then radius and size variations.
badge_gallery :: proc() {
	id: int
	for kind in ui.Kind {
		ui.separator_text(fmt.ctprintf("%v", kind))
		for shape in ui.Shape {
			if shape != .Solid {
				ui.same_line()
			}
			id += 1
			ui.badge(fmt.ctprintf("%v", shape), {kind = kind, shape = shape, id = id})
		}
	}

	ui.separator_text("Radius")
	for radius in ui.Radius {
		if radius != .Default {
			ui.same_line()
		}
		id += 1
		ui.badge(fmt.ctprintf("%v", radius), {radius = radius, id = id})
	}

	ui.separator_text("Padding")
	for padding in ui.Padding {
		if padding != .Default {
			ui.same_line()
		}
		id += 1
		ui.badge(fmt.ctprintf("%v", padding), {kind = .Secondary, padding = padding, id = id})
	}

	ui.separator_text("With icon")
	ui.badge(ui.ICON_CHECK + " Done", {shape = .Soft})
	ui.same_line()
	ui.badge(ui.ICON_WARNING + " Pending", {kind = .Secondary, shape = .Outline})
	ui.same_line()
	ui.badge(ui.ICON_X + " Failed", {kind = .Danger, radius = .Pilled})

	ui.separator_text("Fixed size")
	ui.badge("150 x 36", {shape = .Outline, dims = {150, 36}})
}
