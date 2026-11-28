package gallery

import "leh:ui"

// Font picker, base size, app scale and DPI scale, with sample text that
// follows them.
font_gallery :: proc() {
	ui.separator_text("font_settings()")
	ui.font_settings({width = 280})

	ui.separator_text("Preview")
	ui.text("The quick brown fox jumps over the lazy dog.")
	ui.text("0123456789  " + ui.ICON_CHECK + " " + ui.ICON_BELL + " " + ui.ICON_MAGNIFYING_GLASS)
	ui.button("A button")
}
