package ui

import im "deps:odin-imgui"

// Everything that can be tweaked per menu or context menu.
Menu_Config :: struct {
	radius:   Radius, // popup corners
	disabled: bool, // greyed out, can't be opened (menu only)
}

// Everything that can be tweaked per menu item.
//
//   ui.menu_item("Open", {shortcut = "Ctrl+O"})
Menu_Item_Config :: struct {
	shortcut: cstring, // right-aligned hint; shown only, never handled
	checked:  bool, // draws a check mark
	disabled: bool, // dimmed, can't be activated
	danger:   bool, // text in the danger color
}

// Space around menu entries: ItemSpacing.x widens each bar entry's highlight,
// ItemSpacing.y spaces the rows of a popup.
@(private)
MENU_ITEM_SPACING :: im.Vec2{16, 6}

@(private)
MENU_POPUP_PADDING :: im.Vec2{6, 6}

// Extra FramePadding.y that makes a menu bar taller. Read when the window that
// holds the bar begins, so panel / window push it around their Begin.
@(private)
MENU_BAR_PAD_Y :: 8.0

// True between menu_bar and its end; menu() uses it to style bar entries.
@(private)
in_menu_bar: bool

// How many menus are currently open, so menu() can tell a bar entry (0) from a
// submenu.
@(private)
menus_open: int

// Colors and vars the menu windows read while their items are drawn, so they
// stay pushed until the matching end proc.
@(private)
menu_style_push :: proc(radius: Radius = .Default) {
	t := theme()
	im.PushStyleColorImVec4(.MenuBarBg, menu_bar_bg())
	im.PushStyleColorImVec4(.PopupBg, t.surface)
	im.PushStyleColorImVec4(.Border, t.surface_active)
	im.PushStyleColorImVec4(.Header, t.surface_hover)
	im.PushStyleColorImVec4(.HeaderHovered, t.surface_hover)
	im.PushStyleColorImVec4(.HeaderActive, t.surface_active)
	im.PushStyleColorImVec4(.Text, t.text)
	im.PushStyleVar(.PopupRounding, min(RADIUS[radius], 12))
	im.PushStyleVar(.PopupBorderSize, 1)
	im.PushStyleVarImVec2(.ItemSpacing, MENU_ITEM_SPACING)
	im.PushStyleVarImVec2(.WindowPadding, MENU_POPUP_PADDING)
}

@(private)
menu_style_pop :: proc() {
	im.PopStyleVar(4)
	im.PopStyleColor(7)
}

// Background of a menu bar: a step away from the popup surface, so the bar
// reads as its own strip in every theme.
@(private)
menu_bar_bg :: proc() -> Color {
	t := theme()
	return mix(t.surface, t.border, 0.25)
}

// Bar along the top of the current window, which must be begun with the
// .MenuBar window flag. No matching end call is needed.
//
//   if ui.menu_bar() {
//   	if ui.menu("File") { ... }
//   }
@(deferred_out = menu_bar_end)
menu_bar :: proc() -> bool {
	menu_style_push()
	// BeginMenuBar centers the text from FramePadding.y, so it must match the
	// value the window used to size the bar.
	im.PushStyleVarImVec2(.FramePadding, {im.GetStyle().FramePadding.x, MENU_BAR_PAD_Y})
	open := im.BeginMenuBar()
	in_menu_bar = open
	return open
}

@(private)
menu_bar_end :: proc(open: bool) {
	if open {
		im.EndMenuBar()
	}
	in_menu_bar = false
	im.PopStyleVar()
	menu_style_pop()
}

// Menu in a bar, or a submenu inside another menu. Returns true while open.
// No matching end call is needed.
//
//   if ui.menu("File") {
//   	ui.menu_item("Open")
//   }
@(deferred_out = menu_end)
menu :: proc(label: cstring, cfg: Menu_Config = {}) -> bool {
	menu_style_push(cfg.radius)

	// Bar entries sit on the bar, so they use hover colors that stand out from
	// it; popup rows keep the popup ones. Popped before the popup's rows draw.
	on_bar := in_menu_bar && menus_open == 0
	if on_bar {
		t := theme()
		im.PushStyleColorImVec4(.Header, t.surface_active)
		im.PushStyleColorImVec4(.HeaderHovered, t.surface_active)
		im.PushStyleColorImVec4(.HeaderActive, t.surface_active)
	}
	open := im.BeginMenu(label, !cfg.disabled)
	pointer_on_hover()
	if on_bar {
		im.PopStyleColor(3)
	}
	if open {
		menus_open += 1
	}
	return open
}

@(private)
menu_end :: proc(open: bool) {
	if open {
		menus_open -= 1
		im.EndMenu()
	}
	menu_style_pop()
}

// Entry of a menu. Returns true on the frame it is clicked.
menu_item :: proc(label: cstring, cfg: Menu_Item_Config = {}) -> bool {
	if cfg.danger {
		im.PushStyleColorImVec4(.Text, theme().danger.border)
	}
	defer if cfg.danger {
		im.PopStyleColor()
	}
	activated := im.MenuItem(label, cfg.shortcut, cfg.checked, !cfg.disabled)
	pointer_on_hover()
	return activated
}

// Entry that flips `value` and shows a check mark while it is true. Returns
// true on the frame it is clicked.
menu_toggle :: proc(label: cstring, value: ^bool, cfg: Menu_Item_Config = {}) -> bool {
	cfg := cfg
	cfg.checked = value^
	if menu_item(label, cfg) {
		value^ = !value^
		return true
	}
	return false
}

// Popup opened by right-clicking the item drawn just before the call. No
// matching end call is needed.
//
//   ui.button("Row")
//   if ui.context_menu() {
//   	ui.menu_item("Rename")
//   }
@(deferred_out = context_menu_end)
context_menu :: proc(cfg: Menu_Config = {}) -> bool {
	menu_style_push(cfg.radius)
	return im.BeginPopupContextItem()
}

@(private)
context_menu_end :: proc(open: bool) {
	if open {
		im.EndPopup()
	}
	menu_style_pop()
}
