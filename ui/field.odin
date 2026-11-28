package ui

import im "deps:odin-imgui"

// The frame around an editor: label above, help or error below, an optional
// prefix / suffix inside the border, and the shared look. Unset fields are the
// zero value (Default size, radius .Default, fills the available width).
//
//   if ui.field({label = "Email", error = "Invalid email", prefix = ui.ICON_ENVELOPE}) {
//   	ui.input_text(&email)
//   }
Field_Config :: struct {
	label:    cstring,
	help:     cstring, // grey line below
	error:    cstring, // red line below (replaces help); also turns the border red
	prefix:   cstring, // icon or short text inside the border, left
	suffix:   cstring, // icon or short text inside the border, right (e.g. a unit)
	radius:   Radius,
	size:     Size,
	width:    f32, // 0 = fill the available width
	disabled: bool, // dimmed, ignores input
	id:       int, // tells apart fields with the same label
}

// Space between a prefix / suffix and the text.
@(private)
FIELD_ADORN_GAP :: 6.0

// State of the field being drawn. Fields don't nest, so one is enough; the
// editor inside reports its rect with field_capture.
@(private)
Field_State :: struct {
	cfg:       Field_Config,
	has_id:    bool,
	pad:       im.Vec2, // base padding, without room for prefix / suffix
	prefix_w:  f32,
	suffix_w:  f32,
	active:    bool, // inside a field() right now
	captured:  bool,
	multiline: bool,
	focused:   bool,
	lo, hi:    im.Vec2,
}

@(private)
field_cur: Field_State

// Height of a single-line field of this size.
@(private)
field_height :: proc(size: Size) -> f32 {
	return im.GetFontSize() + 2 * FRAME_PADDING[size].y
}

// Opens a field. Always true; put exactly one editor in the body. No matching
// end call is needed: it runs when the `if` scope ends.
@(deferred_out = field_end)
field :: proc(cfg: Field_Config = {}) -> bool {
	field_cur = {
		cfg    = cfg,
		active = true,
		pad    = FRAME_PADDING[cfg.size],
	}

	if cfg.id != 0 {
		im.PushIDInt(i32(cfg.id))
	}
	field_cur.has_id = cfg.id != 0
	// ImGui calls strlen on this, so a nil label must not reach it.
	im.PushID(cfg.label != "" ? cfg.label : "##field")

	im.BeginDisabled(cfg.disabled)

	if cfg.label != "" {
		im.TextUnformatted(cfg.label)
	}

	if cfg.prefix != "" {
		field_cur.prefix_w = im.CalcTextSize(cfg.prefix).x
	}
	if cfg.suffix != "" {
		field_cur.suffix_w = im.CalcTextSize(cfg.suffix).x
	}
	// Padding is symmetric in ImGui, so make room on both sides for the wider one.
	extra := max(field_cur.prefix_w, field_cur.suffix_w)
	if extra > 0 {
		extra += FIELD_ADORN_GAP
	}

	t := theme()
	border := cfg.error != "" ? t.danger.border : t.border
	im.PushStyleColorImVec4(.FrameBg, t.surface)
	im.PushStyleColorImVec4(.FrameBgHovered, t.surface_hover)
	im.PushStyleColorImVec4(.FrameBgActive, t.surface)
	im.PushStyleColorImVec4(.Border, border)
	im.PushStyleColorImVec4(.TextDisabled, t.text_muted) // placeholder
	im.PushStyleVar(.FrameBorderSize, 1)
	im.PushStyleVar(.FrameRounding, RADIUS[cfg.radius])
	im.PushStyleVarImVec2(.FramePadding, field_cur.pad + {extra, 0})
	return true
}

@(private)
field_end :: proc(_: bool) {
	f := &field_cur

	if f.captured {
		list := im.GetWindowDrawList()
		text_h := im.GetFontSize()
		y := f.multiline ? f.lo.y + f.pad.y : (f.lo.y + f.hi.y - text_h) / 2
		if f.cfg.prefix != "" {
			im.DrawList_AddText(
				list,
				{f.lo.x + f.pad.x, y},
				im.GetColorU32ImVec4(theme().text_muted),
				f.cfg.prefix,
			)
		}
		if f.cfg.suffix != "" {
			im.DrawList_AddText(
				list,
				{f.hi.x - f.pad.x - f.suffix_w, y},
				im.GetColorU32ImVec4(theme().text_muted),
				f.cfg.suffix,
			)
		}
		if f.focused {
			col := f.cfg.error != "" ? theme().danger.border : theme().primary.border
			rounding := RADIUS[f.cfg.radius]
			im.DrawList_AddRect(list, f.lo, f.hi, im.GetColorU32ImVec4(col), rounding, 1.5)
		}
	}

	im.PopStyleVar(3)
	im.PopStyleColor(5)

	if f.cfg.error != "" {
		field_message(f.cfg.error, theme().danger.border)
	} else if f.cfg.help != "" {
		field_message(f.cfg.help, theme().text_muted)
	}

	im.EndDisabled()
	im.PopID()
	if f.has_id {
		im.PopID()
	}
	field_cur = {}
}

@(private)
field_message :: proc(text: cstring, color: Color) {
	im.PushStyleColorImVec4(.Text, color)
	im.TextWrappedUnformatted(text)
	im.PopStyleColor()
}

// For editors: sets the width of the next item from the enclosing field
// (the available width outside one).
@(private)
field_width :: proc() {
	im.SetNextItemWidth(field_width_or(-1))
}

// Width of the enclosing field, or `fallback` when it has none (or there is no field).
@(private)
field_width_or :: proc(fallback: f32) -> f32 {
	w := field_cur.cfg.width
	return w > 0 ? w : fallback
}

// Vertical frame padding of the enclosing field, or ImGui's own outside one.
@(private)
field_pad_y :: proc() -> f32 {
	return field_cur.active ? field_cur.pad.y : im.GetStyle().FramePadding.y
}

// For editors: call right after drawing the control so the field can draw its
// prefix, suffix and focus ring on it. Does nothing outside a field.
@(private)
field_capture :: proc(multiline := false) {
	if !field_cur.active {
		return
	}
	field_cur.captured = true
	field_cur.multiline = multiline
	field_cur.focused = im.IsItemFocused() || im.IsItemActive()
	field_cur.lo = im.GetItemRectMin()
	field_cur.hi = im.GetItemRectMax()
}
