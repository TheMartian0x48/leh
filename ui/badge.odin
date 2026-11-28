package ui

import im "deps:odin-imgui"

// Everything that can be tweaked per badge. Kind and shape are the button's,
// so a badge matches a button with the same config. Unset fields are the zero
// value (Primary, Solid, radius .Default, padding .Default, fits the text).
//
//   ui.badge("New", {kind = .Danger, shape = .Soft})
//   ui.badge(ui.ICON_CHECK + " Done", {shape = .Outline, radius = .Pilled})
Badge_Config :: struct {
	kind:    Kind,
	shape:   Shape,
	radius:  Radius,
	padding: Padding,
	dims:    Vec2, // {0, 0} = fit to the label
	id:      int, // tells apart badges with the same label
}

// Text in a box, for display only: it has no hover or pressed state and never
// reports a click. Sits on the current line like a button, so use same_line to
// put several in a row.
badge :: proc(label: cstring, cfg: Badge_Config = {}) {
	id_scope(cfg.id)

	look := button_look(cfg.kind, cfg.shape)
	radius := RADIUS[cfg.radius]
	padding := PADDING[cfg.padding]

	text := im.CalcTextSize(label)
	size := cfg.dims
	if size.x <= 0 {
		size.x = text.x + 2 * padding.x
	}
	if size.y <= 0 {
		size.y = text.y + 2 * padding.y
	}

	lo := im.GetCursorScreenPos()
	hi := lo + size
	im.Dummy(size)

	list := im.GetWindowDrawList()
	if look.bg.w > 0 {
		im.DrawList_AddRectFilled(list, lo, hi, im.GetColorU32ImVec4(look.bg), radius)
	}
	if look.border_size > 0 {
		im.DrawList_AddRect(
			list,
			lo,
			hi,
			im.GetColorU32ImVec4(look.border),
			radius,
			thickness = look.border_size,
		)
	}
	im.DrawList_AddText(
		list,
		{lo.x + (size.x - text.x) / 2, lo.y + (size.y - text.y) / 2},
		im.GetColorU32ImVec4(look.text),
		label,
	)
}
