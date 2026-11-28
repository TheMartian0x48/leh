package ui

import im "deps:odin-imgui"

// Everything that can be tweaked per panel. Unset fields are the zero value
// (fills the available space, radius .Default, ImGui's default padding).
//
//   if ui.panel("content", {border = true, menu_bar = true}) { ... }
Panel_Config :: struct {
	dims:     Vec2, // {0, 0} = fill the available space on that axis
	radius:   Radius,
	border:   bool,
	filled:   bool, // surface color behind the content
	padding:  Maybe(Padding), // unset = ImGui's default; only applies with a border
	menu_bar: bool, // reserves a strip at the top for ui.menu_bar()
	no_scroll: bool, // never scrolls, even when the content is taller than the panel
	id:       int, // tells apart panels with the same label
}

// Scrollable box that groups content. Always ends at the close of the `if`,
// even when it is clipped, so no matching end call is needed.
//
//   if ui.panel("sidebar", {size = {180, 0}, border = true}) { ... }
@(deferred_out = panel_end)
panel :: proc(label: cstring, cfg: Panel_Config = {}) -> bool {
	id_scope(cfg.id)

	t := theme()
	im.PushStyleColorImVec4(.ChildBg, cfg.filled ? t.surface : Color{})
	im.PushStyleColorImVec4(.Border, t.border)
	im.PushStyleColorImVec4(.MenuBarBg, menu_bar_bg())
	defer im.PopStyleColor(3)

	im.PushStyleVar(.ChildRounding, min(RADIUS[cfg.radius], 12))
	pad, has_pad := cfg.padding.?
	if has_pad {
		im.PushStyleVarImVec2(.WindowPadding, PADDING[pad])
	}
	if cfg.menu_bar {
		fp := im.GetStyle().FramePadding
		im.PushStyleVarImVec2(.FramePadding, {fp.x, MENU_BAR_PAD_Y})
	}
	defer im.PopStyleVar((has_pad ? 2 : 1) + (cfg.menu_bar ? 1 : 0))

	return im.BeginChild(
		label,
		cfg.dims,
		cfg.border ? {.Borders} : {},
		(cfg.menu_bar ? {.MenuBar} : {}) + (cfg.no_scroll ? {.NoScrollbar, .NoScrollWithMouse} : {}),
	)
}

// Unlike the other deferred ends, EndChild must run even when BeginChild
// returned false.
@(private)
panel_end :: proc(_: bool) {
	im.EndChild()
}
