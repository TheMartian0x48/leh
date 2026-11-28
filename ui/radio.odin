package ui

import im "deps:odin-imgui"

// Everything that can be tweaked per radio. Unset fields are the zero value
// (Default size, vertical layout).
//
//   ui.radio("Light", &theme, Theme.Light)
//   ui.radio("Dark", &theme, Theme.Dark, {horizontal = true})
Radio_Config :: struct {
	size:       Size,
	horizontal: bool, // place on the same line as the previous widget; leave unset on the first option
	disabled:   bool, // dimmed, ignores input, never returns true
	id:         int, // tells apart radios with the same label, e.g. in two groups
}

// One option of a group. `value` is the group's selected option, `option` is
// the one this radio stands for. Returns true on the frame it is clicked, after
// setting value^ = option. T is typically an enum or an int.
radio :: proc(label: cstring, value: ^$T, option: T, cfg: Radio_Config = {}) -> bool {
	if cfg.horizontal {
		im.SameLine()
	}

	id_scope(cfg.id)

	im.BeginDisabled(cfg.disabled)
	defer im.EndDisabled()

	selected := value^ == option
	c := selected ? control_on() : control_off()

	im.PushStyleColorImVec4(.FrameBg, c.base)
	im.PushStyleColorImVec4(.FrameBgHovered, c.hovered)
	im.PushStyleColorImVec4(.FrameBgActive, c.active)
	im.PushStyleColorImVec4(.CheckMark, c.border)
	im.PushStyleColorImVec4(.Border, c.base) // same colour as the fill, so no visible outline
	im.PushStyleVar(.FrameBorderSize, 1)
	im.PushStyleVarImVec2(.FramePadding, CONTROL_PADDING[cfg.size])
	im.PushStyleVarX(.ItemInnerSpacing, CONTROL_LABEL_GAP)
	defer im.PopStyleVar(3)
	defer im.PopStyleColor(5)

	clicked := im.RadioButton(label, selected)
	pointer_on_hover()
	if clicked {
		value^ = option
		return true
	}
	return false
}
