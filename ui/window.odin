package ui

import im "deps:odin-imgui"

// Everything that can be tweaked per window. Unset fields are the zero value
// (a movable, resizable window with a title bar).
//
//   if ui.window("Inspector", {pos = {20, 20}, size = {300, 400}}) { ... }
Window_Config :: struct {
	fullscreen:   bool, // covers the viewport's work area every frame, fixed in place
	pos:          Maybe(Vec2), // initial position; ignored when fullscreen
	dims:         Maybe(Vec2), // initial size; ignored when fullscreen
	open:         ^bool, // adds a close button; set to false when it is clicked
	no_title_bar: bool,
	no_move:      bool,
	no_resize:    bool,
	no_collapse:  bool,
	menu_bar:     bool, // reserves a strip at the top for ui.menu_bar()
}

// Top-level window. Always ends at the close of the `if`, even when it is
// collapsed or clipped, so no matching end call is needed.
//
//   if ui.window("Galleries", {fullscreen = true}) { ... }
@(deferred_out = window_end)
window :: proc(title: cstring, cfg: Window_Config = {}) -> bool {
	flags: im.WindowFlags
	if cfg.no_title_bar || cfg.fullscreen {flags += {.NoTitleBar}}
	if cfg.no_move || cfg.fullscreen {flags += {.NoMove}}
	if cfg.no_resize || cfg.fullscreen {flags += {.NoResize}}
	if cfg.no_collapse || cfg.fullscreen {flags += {.NoCollapse}}
	if cfg.menu_bar {flags += {.MenuBar}}

	if cfg.fullscreen {
		viewport := im.GetMainViewport()
		im.SetNextWindowPos(viewport.WorkPos)
		im.SetNextWindowSize(viewport.WorkSize)
		flags += {.NoSavedSettings, .NoBringToFrontOnFocus}
	} else {
		if pos, ok := cfg.pos.?; ok {
			im.SetNextWindowPos(pos, .FirstUseEver)
		}
		if size, ok := cfg.dims.?; ok {
			im.SetNextWindowSize(size, .FirstUseEver)
		}
	}
	if cfg.menu_bar {
		fp := im.GetStyle().FramePadding
		im.PushStyleVarImVec2(.FramePadding, {fp.x, MENU_BAR_PAD_Y})
		im.PushStyleColorImVec4(.MenuBarBg, menu_bar_bg())
	}
	defer if cfg.menu_bar {
		im.PopStyleColor()
		im.PopStyleVar()
	}
	return im.Begin(title, cfg.open, flags)
}

// Unlike the other deferred ends, End must run even when Begin returned false.
@(private)
window_end :: proc(_: bool) {
	im.End()
}
