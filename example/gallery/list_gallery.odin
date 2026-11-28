package gallery

import "leh:ui"

// Bullet, numbered and nested lists, and items that hold widgets.
list_gallery :: proc() {
	@(static) agreed: bool

	ui.separator_text("Bullet")
	ui.text_colored(ui.theme().text_muted, "{style = .Bullet}")
	if ui.list({id = 1}) {
		if ui.list_item() {ui.text("Apples")}
		if ui.list_item() {ui.text("Bananas")}
		if ui.list_item() {ui.text("Cherries")}
	}

	ui.separator_text("Numbered")
	ui.text_colored(ui.theme().text_muted, "{style = .Number}")
	if ui.list({style = .Number, id = 2}) {
		if ui.list_item() {ui.text("Preheat the oven")}
		if ui.list_item() {ui.text("Mix the dry ingredients")}
		if ui.list_item() {ui.text("Bake for 20 minutes")}
	}

	ui.text_colored(ui.theme().text_muted, "{style = .Number, start = 5}")
	if ui.list({style = .Number, start = 5, id = 3}) {
		if ui.list_item() {ui.text("Fifth")}
		if ui.list_item() {ui.text("Sixth")}
	}

	ui.separator_text("No marker")
	ui.text_colored(ui.theme().text_muted, "{style = .None}")
	if ui.list({style = .None, id = 4}) {
		if ui.list_item() {ui.text("Indented line one")}
		if ui.list_item() {ui.text("Indented line two")}
	}

	ui.separator_text("Spacing")
	ui.text_colored(ui.theme().text_muted, "{spacing = 8}")
	if ui.list({spacing = 8, id = 5}) {
		if ui.list_item() {ui.text("Airy")}
		if ui.list_item() {ui.text("Airy")}
		if ui.list_item() {ui.text("Airy")}
	}

	ui.separator_text("Nested")
	if ui.list({style = .Number, id = 6}) {
		if ui.list_item() {
			ui.text("Fruit")
			if ui.list({id = 7}) {
				if ui.list_item() {ui.text("Apple")}
				if ui.list_item() {
					ui.text("Citrus")
					if ui.list({style = .Number, id = 8}) {
						if ui.list_item() {ui.text("Lemon")}
						if ui.list_item() {ui.text("Orange")}
					}
				}
			}
		}
		if ui.list_item() {
			ui.text("Vegetables")
			if ui.list({id = 9}) {
				if ui.list_item() {ui.text("Carrot")}
				if ui.list_item() {ui.text("Leek")}
			}
		}
	}

	ui.separator_text("Rich items")
	if ui.list({id = 10}) {
		if ui.list_item() {
			ui.checkbox("I agree to the terms", &agreed)
		}
		if ui.list_item() {
			ui.button("Continue", {id = 1})
		}
		if ui.list_item() {
			ui.text_wrapped("A long item wraps within its own column instead of running under the marker, so the text stays aligned.")
		}
	}
}
