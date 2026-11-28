package ui

import im "deps:odin-imgui"

Button_Config :: struct {
	kind:     Kind,
	shape:    Shape,
	radius:   Radius,
	padding:  Padding,
	dims:     Vec2, // {0, 0} = fit to label
	disabled: bool, // dimmed, ignores input, never returns true
	id:       int, // tells apart buttons with the same label, e.g. in a loop
}

// Returns true on the frame it is clicked.
button :: proc(label: cstring, cfg: Button_Config = {}) -> bool {
	id_scope(cfg.id)

	im.BeginDisabled(cfg.disabled)
	defer im.EndDisabled()

	radius := RADIUS[cfg.radius]
	padding := PADDING[cfg.padding]

	look := button_look(cfg.kind, cfg.shape)

	im.PushStyleColorImVec4(.Button, look.bg)
	im.PushStyleColorImVec4(.ButtonHovered, look.hovered)
	im.PushStyleColorImVec4(.ButtonActive, look.active)
	im.PushStyleColorImVec4(.Text, look.text)
	im.PushStyleColorImVec4(.Border, look.border)
	defer im.PopStyleColor(5)

	im.PushStyleVar(.FrameBorderSize, look.border_size)
	im.PushStyleVar(.FrameRounding, radius)
	im.PushStyleVarImVec2(.FramePadding, padding)
	defer im.PopStyleVar(3)

	clicked := im.Button(label, cfg.dims)
	pointer_on_hover()
	return clicked
}

@(private)
BUTTON_OUTLINE_SIZE :: 1.0

// Colors actually pushed to ImGui for a kind + shape.
@(private)
Button_Look :: struct {
	bg, hovered, active, text, border: Color,
	border_size:                       f32,
}

@(private)
button_look :: proc(kind: Kind, shape: Shape) -> Button_Look {
	c := intent(kind)
	switch shape {
	case .Solid:
		return {c.base, c.hovered, c.active, c.text, TRANSPARENT, 0}
	case .Soft:
		return {
			with_alpha(c.base, 0.25),
			with_alpha(c.base, 0.40),
			with_alpha(c.base, 0.55),
			c.border,
			TRANSPARENT,
			0,
		}
	case .Outline:
		return {
			TRANSPARENT,
			with_alpha(c.base, 0.20),
			with_alpha(c.base, 0.35),
			c.border,
			c.border,
			BUTTON_OUTLINE_SIZE,
		}
	case .Text:
		return {
			TRANSPARENT,
			with_alpha(c.base, 0.20),
			with_alpha(c.base, 0.35),
			c.border,
			TRANSPARENT,
			0,
		}
	}
	return {}
}
