package ui

import im "deps:odin-imgui"

// Everything that can be tweaked per checkbox. The zero value is Default size,
// radius .Default.
//
//   ui.checkbox("Enable sound", &enabled, {radius = .Pilled, size = .Large})
Checkbox_Config :: struct {
	radius:   Radius, // .Pilled makes the box round; .Pilled makes the box round
	size:     Size,
	disabled: bool, // dimmed, ignores input, never returns true
	id:       int, // tells apart checkboxes with the same label, e.g. in a loop
}

// Draws a checkbox with a label. Returns true on the frame the value changes.
checkbox :: proc(label: cstring, value: ^bool, cfg: Checkbox_Config = {}) -> bool {
	id_scope(cfg.id)

	im.BeginDisabled(cfg.disabled)
	defer im.EndDisabled()

	c := value^ ? control_on() : control_off()
	radius := RADIUS[cfg.radius]

	im.PushStyleColorImVec4(.FrameBg, c.base)
	im.PushStyleColorImVec4(.FrameBgHovered, c.hovered)
	im.PushStyleColorImVec4(.FrameBgActive, c.active)
	im.PushStyleColorImVec4(.CheckMark, c.text)
	im.PushStyleColorImVec4(.CheckboxSelectedBg, c.base)
	im.PushStyleColorImVec4(.Border, c.border)
	im.PushStyleVar(.FrameBorderSize, 1)
	im.PushStyleVar(.FrameRounding, radius)
	im.PushStyleVarImVec2(.FramePadding, CONTROL_PADDING[cfg.size])
	im.PushStyleVarX(.ItemInnerSpacing, CONTROL_LABEL_GAP)
	defer im.PopStyleVar(4)
	defer im.PopStyleColor(6)

	changed := im.Checkbox(label, value)
	pointer_on_hover()
	return changed
}
