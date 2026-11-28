package ui

import "core:fmt"

import im "deps:odin-imgui"

// Text with Odin's fmt verbs. Without arguments the string is shown as is, so
// a literal "100%" or "{x}" is safe.
//
//   ui.text("Picked: %s", name)
text :: proc(format: cstring, args: ..any) {
	im.TextUnformatted(text_format(format, ..args))
}

text_colored :: proc(color: Color, format: cstring, args: ..any) {
	im.TextColoredUnformatted(color, text_format(format, ..args))
}

text_wrapped :: proc(format: cstring, args: ..any) {
	im.TextWrappedUnformatted(text_format(format, ..args))
}

@(private)
text_format :: proc(format: cstring, args: ..any) -> cstring {
	if len(args) == 0 {
		return format
	}
	return fmt.ctprintf(string(format), ..args)
}

text_unformatted :: im.TextUnformatted

// How text_styled draws. Unset fields are the zero value (normal size, theme
// text color, not wrapped, no extra space). Keep the configs you reuse as
// constants, e.g. for headings:
//
//   H1 :: ui.Text_Config{scale = 2.0, after = 0.3}
//   H2 :: ui.Text_Config{scale = 1.5, before = 0.5, after = 0.2}
//   ui.text_styled(H1, "Settings")
Text_Config :: struct {
	scale:  f32, // x the current base font size, so font_settings still scales it; 0 = 1
	color:  Maybe(Color), // unset = the theme's text color
	wrap:   bool, // wrap at the right edge of the container
	before: f32, // space above, in lines of this text
	after:  f32, // space below, in lines of this text
}

// Text with a size, color and spacing from a Text_Config. Takes Odin's fmt verbs
// like text does.
text_styled :: proc(cfg: Text_Config, format: cstring, args: ..any) {
	if cfg.scale > 0 {
		im.PushFontFloat(nil, im.GetStyle().FontSizeBase * cfg.scale)
	}
	defer if cfg.scale > 0 {
		im.PopFont()
	}

	if cfg.before > 0 {
		im.Dummy({0, cfg.before * im.GetTextLineHeight()})
	}

	im.PushStyleColorImVec4(.Text, cfg.color.? or_else theme().text)
	defer im.PopStyleColor()

	str := text_format(format, ..args)
	if cfg.wrap {
		im.TextWrappedUnformatted(str)
	} else {
		im.TextUnformatted(str)
	}

	if cfg.after > 0 {
		im.Dummy({0, cfg.after * im.GetTextLineHeight()})
	}
}

// INFO: start: measuring

// Size in pixels that text(format, args) takes up, with the current font and scale.
// A newline starts another line.
//
//   size := ui.text_size("Save %d files", n)
text_size :: proc(format: cstring, args: ..any) -> Vec2 {
	return im.CalcTextSize(text_format(format, ..args))
}

// Width in pixels of text(format, args).
text_width :: proc(format: cstring, args: ..any) -> f32 {
	return text_size(format, ..args).x
}

// Size of the text when wrapped at `width` pixels, as text_wrapped would draw it
// in a container that wide. width <= 0 uses the space left in the container.
text_size_wrapped :: proc(width: f32, format: cstring, args: ..any) -> Vec2 {
	w := width > 0 ? width : im.GetContentRegionAvail().x
	return im.CalcTextSize(text_format(format, ..args), wrap_width = w)
}

// Size of the text as text_styled(cfg, ...) would draw it: at cfg.scale, wrapped
// at the container's width when cfg.wrap is set, and with cfg.before and
// cfg.after added to the height.
text_size_styled :: proc(cfg: Text_Config, format: cstring, args: ..any) -> Vec2 {
	if cfg.scale > 0 {
		im.PushFontFloat(nil, im.GetStyle().FontSizeBase * cfg.scale)
	}
	defer if cfg.scale > 0 {
		im.PopFont()
	}

	size := im.CalcTextSize(
		text_format(format, ..args),
		wrap_width = cfg.wrap ? im.GetContentRegionAvail().x : -1,
	)
	size.y += (cfg.before + cfg.after) * im.GetTextLineHeight()
	return size
}

// Height of one line of text at the current font and scale, without spacing.
line_height :: proc() -> f32 {
	return im.GetTextLineHeight()
}

// INFO: end: measuring
