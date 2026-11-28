package gallery

import "core:fmt"

import "leh:ui"

ALERT_MESSAGE :: "Something happened, and this longer message wraps onto more lines when the window is narrow."

@(private = "file")
hidden: [len(ui.Kind) * len(ui.Shape)]bool

// Every kind x shape, first not dismissible, then dismissible (closing one hides it).
alert_gallery :: proc() {
	ui.separator_text("dismissible = false")
	id := 100
	for kind in ui.Kind {
		for shape in ui.Shape {
			ui.text_colored(ui.theme().text_muted, "{{kind = .%v, shape = .%v}}", kind, shape)
			id += 1
			ui.alert(
				fmt.ctprintf("%v alert", kind),
				ALERT_MESSAGE,
				{kind = kind, shape = shape, id = id},
			)
		}
	}

	ui.separator_text("dismissible = true")
	i := 0
	for kind in ui.Kind {
		for shape in ui.Shape {
			if !hidden[i] {
				ui.text_colored(
					ui.theme().text_muted,
					"{{kind = .%v, shape = .%v, dismissible = true}}", kind, shape,
				)
				if ui.alert(
					fmt.ctprintf("%v alert", kind),
					ALERT_MESSAGE,
					{kind = kind, shape = shape, dismissible = true, id = i},
				) {
					hidden[i] = true
				}
			}
			i += 1
		}
	}
	if ui.button("Reset", {kind = .Secondary, shape = .Outline}) {
		hidden = {}
	}
}
