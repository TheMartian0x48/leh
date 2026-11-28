package ui

import im "deps:odin-imgui"

// Everything that can be tweaked per alert. Unset fields are the zero value
// (Primary, Solid, not dismissible).
//
//   if ui.alert("Saved", "Your changes are live.", {kind = .Info, dismissible = true}) {
//   	show = false
//   }
Alert_Config :: struct {
	kind:        Kind,
	shape:       Shape,
	radius:      Radius,
	dismissible: bool, // shows a close button; alert() returns true when it is clicked
	id:          int, // tells apart alerts with the same title
}

@(private)
alert_icon :: proc(kind: Kind) -> cstring {
	switch kind {
	case .Primary, .Info:
		return ICON_INFO
	case .Secondary:
		return ICON_INFO
	case .Success:
		return ICON_CHECK_CIRCLE
	case .Warning:
		return ICON_WARNING
	case .Danger:
		return ICON_WARNING_CIRCLE
	}
	return ""
}

@(private)
ALERT_PADDING :: im.Vec2{12, 10}
@(private)
ALERT_CLOSE_WIDTH :: 28.0

// Colors actually used for a kind + shape.
@(private)
Alert_Look :: struct {
	bg, text, accent, border: Color,
	border_size:              f32,
}

@(private)
alert_look :: proc(kind: Kind, shape: Shape) -> Alert_Look {
	c := intent(kind)
	text := theme().text
	switch shape {
	case .Solid:
		return {c.base, c.text, c.text, TRANSPARENT, 0}
	case .Soft:
		return {with_alpha(c.base, 0.20), text, c.border, TRANSPARENT, 0}
	case .Outline:
		return {TRANSPARENT, text, c.border, c.border, 1}
	case .Text:
		return {TRANSPARENT, text, c.border, TRANSPARENT, 0}
	}
	return {}
}

// Banner with a kind icon, a title and a wrapped message. Grows to fit the
// message. Returns true on the frame the close button is clicked; the caller
// decides to stop drawing it.
alert :: proc(title, message: cstring, cfg: Alert_Config = {}) -> (dismissed: bool) {
	id_scope(cfg.id)

	look := alert_look(cfg.kind, cfg.shape)
	radius := RADIUS[cfg.radius]

	im.PushStyleColorImVec4(.ChildBg, look.bg)
	im.PushStyleColorImVec4(.Border, look.border)
	im.PushStyleVar(.ChildRounding, radius)
	im.PushStyleVar(.ChildBorderSize, look.border_size)
	im.PushStyleVarImVec2(.WindowPadding, ALERT_PADDING)
	defer im.PopStyleVar(3)
	defer im.PopStyleColor(2)

	if !im.BeginChild(
		title,
		{0, 0},
		{.Borders, .AlwaysUseWindowPadding, .AutoResizeY},
		{.NoScrollbar},
	) {
		im.EndChild()
		return
	}
	defer im.EndChild()

	right_pad: f32 = cfg.dismissible ? ALERT_CLOSE_WIDTH : 0

	if cfg.dismissible {
		// Top-right corner, then rewind so the text starts where it would have.
		start := im.GetCursorPos()
		im.SetCursorPos(
			{im.GetWindowWidth() - ALERT_PADDING.x - ALERT_CLOSE_WIDTH, ALERT_PADDING.y - 4},
		)
		dismissed = button(
			ICON_X,
			{
				kind = .Secondary,
				shape = .Text,
				padding = .Compact,
				dims = {ALERT_CLOSE_WIDTH, 0},
			},
		)
		im.SetCursorPos(start)
	}

	im.TextColored(look.accent, alert_icon(cfg.kind))
	im.SameLine()

	im.BeginGroup()
	im.PushStyleColorImVec4(.Text, look.text)
	im.PushTextWrapPos(im.GetCursorPosX() + im.GetContentRegionAvail().x - right_pad)
	im.TextUnformatted(title)
	if message != "" {
		im.TextWrappedUnformatted(message)
	}
	im.PopTextWrapPos()
	im.PopStyleColor()
	im.EndGroup()

	return
}
