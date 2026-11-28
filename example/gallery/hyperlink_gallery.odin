package gallery

import "core:fmt"

import "leh:ui"

// Links that open a URL, run code, sit in a sentence, or are disabled.
hyperlink_gallery :: proc() {
	ui.separator_text("Callback")
	ui.text_colored(ui.theme().text_muted, "hyperlink(\"Click me\")")
	if ui.hyperlink("Click me") {
		fmt.println("link clicked")
	}

	ui.separator_text("URL")
	ui.text_colored(ui.theme().text_muted, "{url = \"https://odin-lang.org\"}")
	ui.hyperlink("Odin", {url = "https://odin-lang.org"})

	ui.separator_text("Inline")
	ui.text("Read the")
	ui.same_line()
	ui.hyperlink("docs", {url = "https://odin-lang.org/docs/", id = 1})
	ui.same_line()
	ui.text("or the")
	ui.same_line()
	ui.hyperlink("docs", {url = "https://github.com/ocornut/imgui", id = 2})
	ui.same_line()
	ui.text("for Dear ImGui.")

	ui.separator_text("Disabled")
	ui.text_colored(ui.theme().text_muted, "{disabled = true}")
	ui.hyperlink("Unavailable", {disabled = true, id = 3})
}
