package gallery

import "core:fmt"

import "leh:ui"

Gallery_Size :: struct {
	name: string,
	dims: ui.Vec2,
}

GALLERY_SIZES := [?]Gallery_Size{{"fit", {}}, {"150x36", {150, 36}}}

// Draws every kind x size x shape combination. Each one gets a line of text
// describing its config, then a row of buttons, one per radius.
// Meant for eyeballing the component while styling it.
button_gallery :: proc() {


	ui.button("Primary", {kind = .Primary, shape = .Solid, disabled = false, radius = .Pilled})
	ui.same_line()
	ui.button("Secondary", {kind = .Secondary, shape = .Solid, disabled = false, radius = .Pilled})
	ui.same_line()
	ui.button("Danger", {kind = .Danger, shape = .Solid, disabled = false, radius = .Pilled})

	ui.new_line()


	ui.button(ui.ICON_FLOPPY_DISK + " Save", {})
	ui.same_line()
	ui.button(ui.ICON_PLUS + " Add", {kind = .Secondary, shape = .Outline})
	ui.same_line()
	ui.button(ui.ICON_TRASH + " Delete", {kind = .Danger, shape = .Soft})
	ui.same_line()
	ui.button(ui.ICON_GEAR, {kind = .Secondary, shape = .Text})

	id: int
	for kind in ui.Kind {
		ui.separator_text(fmt.ctprintf("%v", kind))

		for s in GALLERY_SIZES {
			for shape in ui.Shape {
				ui.text_colored(
					ui.theme().text_muted,
					"{{kind = .%v, shape = .%v, size = %s}}",
					kind,
					shape,
					s.name,
				)

				for radius in ui.Radius {
					if radius != .Default {
						ui.same_line()
					}
					id += 1
					ui.button(
						fmt.ctprintf("%v", radius),
						{kind = kind, shape = shape, radius = radius, dims = s.dims, id = id},
					)
				}
				ui.spacing()
			}
		}
	}

	ui.separator_text("Padding")
	for padding in ui.Padding {
		ui.text_colored(ui.theme().text_muted, "{{padding = .%v}}", padding)
		id += 1
		ui.button("Button", {radius = .Default, padding = padding, id = id})
		ui.same_line()
		ui.button("Outline", {shape = .Outline, radius = .Default, padding = padding, id = id})
	}


	ui.separator_text("Disabled")
	ui.text_colored(ui.theme().text_muted, "{disabled = true, ...}")
	for kind in ui.Kind {
		for shape in ui.Shape {
			if shape != .Solid {
				ui.same_line()
			}
			ui.button(
				fmt.ctprintf("%v %v", kind, shape),
				{kind = kind, shape = shape, radius = .Default, disabled = true},
			)
		}
	}
}
