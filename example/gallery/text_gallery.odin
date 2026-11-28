package gallery

import "leh:ui"

// Heading styles are just configs; an app defines the ones it needs.
H1 :: ui.Text_Config {
	scale = 2.0,
	after = 0.3,
}
H2 :: ui.Text_Config {
	scale  = 1.5,
	before = 0.5,
	after  = 0.2,
}
H3 :: ui.Text_Config {
	scale  = 1.25,
	before = 0.4,
	after  = 0.1,
}
H4 :: ui.Text_Config {
	scale  = 1.0,
	before = 0.3,
}

// Plain, formatted, colored, wrapped and unformatted text, and the theme's
// text colors.
text_gallery :: proc() {
	ui.separator_text("text")
	ui.text_colored(ui.theme().text_muted, "text(\"Hello\")")
	ui.text("Hello, world")

	ui.separator_text("Formatted")
	ui.text_colored(ui.theme().text_muted, "text(\"%s is %d years old\", name, age)")
	ui.text("%s is %d years old", "Ada", 36)
	ui.text_colored(ui.theme().text_muted, "text(\"%.2f  %v  %5d|\", ...)")
	ui.text("%.2f  %v  %5d|", 3.14159, true, 42)

	ui.separator_text("Without arguments")
	ui.text_colored(ui.theme().text_muted, "no args: shown as is, so % and {} are safe")
	ui.text("100% sure, {not a format}")

	ui.separator_text("Colored")
	t := ui.theme()
	ui.text_colored(ui.theme().text_muted, "text_colored(color, \"...\")")
	ui.text_colored(t.text, "text")
	ui.text_colored(t.text_muted, "text_muted")
	ui.text_colored(t.primary.border, "primary")
	ui.text_colored(t.success.border, "success")
	ui.text_colored(t.warning.border, "warning")
	ui.text_colored(t.danger.border, "danger")
	ui.text_colored(t.info.border, "info")
	ui.text_colored(t.danger.border, "Saved %d of %d files", 3, 5)

	ui.separator_text("Styled")
	ui.text_colored(
		ui.theme().text_muted,
		"text_styled(H1, \"Heading 1\")  with H1 :: Text_Config{scale = 2.0, after = 0.3}",
	)
	ui.text_styled(H1, "Heading 1")
	ui.text_styled(H2, "Heading 2")
	ui.text_styled(H3, "Heading 3")
	ui.text_styled(H4, "Heading 4")
	ui.text("Body text under the headings.")
	ui.text_colored(ui.theme().text_muted, "{scale, color, wrap, before, after}")
	ui.text_styled(
		{scale = 1.25, color = ui.theme().primary.border},
		"Colored and larger, %d items",
		3,
	)
	ui.text_styled(
		{color = ui.theme().text_muted, wrap = true},
		"Muted text that also wraps when it reaches the edge of the container.",
	)

	ui.separator_text("Wrapped")
	ui.text_colored(ui.theme().text_muted, "text_wrapped(\"...\")  in a 260px panel")
	if ui.panel("wrapped", {dims = {260, 90}, border = true}) {
		ui.text_wrapped(
			"A long line wraps at the right edge of its container instead of running past it.",
		)
	}
	ui.text_colored(ui.theme().text_muted, "text(\"...\")  same text, not wrapped")
	if ui.panel("not_wrapped", {dims = {260, 50}, border = true}) {
		ui.text("A long line that is cut off at the edge instead of wrapping.")
	}
	if ui.panel("not_wrapped_and_no_dim", {border = true}) {
		ui.text("A long line that is cut off at the edge instead of wrapping.")
	}

	ui.separator_text("Unformatted")
	ui.text_colored(ui.theme().text_muted, "text_unformatted(cstring)  no formatting at all")
	ui.text_unformatted("100%s {%d}")

	ui.separator_text("Icons")
	ui.text_colored(ui.theme().text_muted, "icons are glyphs, so they work in any text")
	ui.text(
		ui.ICON_CHECK +
		"  Done    " +
		ui.ICON_WARNING +
		"  Careful    " +
		ui.ICON_BELL +
		"  Notify",
	)
	ui.text_colored(ui.theme().success.border, ui.ICON_CHECK_CIRCLE + "  All checks passed")

	ui.separator_text("Measuring")
	ui.text_colored(
		ui.theme().text_muted,
		"text_size(...)  text_width(...)  text_size_styled(cfg, ...)  line_height()",
	)
	size := ui.text_size("Measure me: %d", 42)
	ui.text("Measure me: %d", 42)
	ui.text_colored(ui.theme().text_muted, "text_size = %.0f x %.0f px", size.x, size.y)
	ui.text_colored(
		ui.theme().text_muted,
		"text_width = %.0f px",
		ui.text_width("Measure me: %d", 42),
	)
	h2 := ui.text_size_styled(H2, "Heading 2")
	ui.text_colored(
		ui.theme().text_muted,
		"text_size_styled(H2) = %.0f x %.0f px (with spacing)",
		h2.x,
		h2.y,
	)
	wrapped := ui.text_size_wrapped(120, "A line wrapped at 120 pixels wide.")
	ui.text_colored(
		ui.theme().text_muted,
		"text_size_wrapped(120) = %.0f x %.0f px",
		wrapped.x,
		wrapped.y,
	)
	ui.text_colored(ui.theme().text_muted, "line_height = %.0f px", ui.line_height())

	ui.separator_text("Separators")
	ui.text_colored(ui.theme().text_muted, "separator_text(\"Label\")")
	ui.separator_text("Section")
	ui.text_colored(ui.theme().text_muted, "separator()")
	ui.separator()
}
