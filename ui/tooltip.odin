package ui

import im "deps:odin-imgui"

// How long the mouse has to rest on the item before the tooltip shows.
Tooltip_Delay :: enum {
	Short,
	Normal,
	None,
}

//   ui.button("Save")
//   ui.tooltip("Writes the file to disk", {delay = .Normal})
Tooltip_Config :: struct {
	delay:     Tooltip_Delay,
	radius:    Radius,
	max_width: f32, // text wraps past this; 0 = 320
}

@(private)
TOOLTIP_MAX_WIDTH :: 320.0

@(private)
TOOLTIP_PADDING :: Vec2{10, 10}

// Attach to the item drawn just before the call. Shows when it is hovered, even
// if the item is disabled.
tooltip :: proc(text: cstring, cfg: Tooltip_Config = {}) {
	if !tooltip_open(cfg) {
		return
	}
	defer im.EndTooltip()

	im.PushTextWrapPos(cfg.max_width > 0 ? cfg.max_width : TOOLTIP_MAX_WIDTH)
	im.TextUnformatted(text)
	im.PopTextWrapPos()
}

// Same as tooltip, with any widgets inside. Call right after the item. No
// matching end call is needed.
//
//   ui.button("Details")
//   if ui.tooltip_box() {
//   	ui.text("Anything goes here")
//   }
@(deferred_out = tooltip_box_end)
tooltip_box :: proc(cfg: Tooltip_Config = {}) -> bool {
	return tooltip_open(cfg)
}

@(private)
tooltip_box_end :: proc(open: bool) {
	if open {
		im.EndTooltip()
	}
}

// True when the previous item is hovered long enough and the tooltip window is
// open; the caller must then call EndTooltip.
@(private)
tooltip_open :: proc(cfg: Tooltip_Config) -> bool {
	flags := im.HoveredFlags_AllowWhenDisabled
	switch cfg.delay {
	case .Short:
		flags |= im.HoveredFlags_Stationary | im.HoveredFlags_DelayShort
	case .Normal:
		flags |= im.HoveredFlags_Stationary | im.HoveredFlags_DelayNormal
	case .None:
	}
	if !im.IsItemHovered(flags) {
		return false
	}

	// Colors and window vars are read while the window is created, so they can
	// be popped as soon as BeginTooltip returns.
	im.PushStyleColorImVec4(.PopupBg, theme().surface)
	im.PushStyleColorImVec4(.Border, theme().surface_active)
	defer im.PopStyleColor(2)

	im.PushStyleVar(.WindowRounding, RADIUS[cfg.radius])
	im.PushStyleVarImVec2(.WindowPadding, TOOLTIP_PADDING)
	defer im.PopStyleVar(2)

	open := im.BeginTooltip()
	return open
}
