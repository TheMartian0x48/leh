package ui

import "core:fmt"

import im "deps:odin-imgui"

Tab_Shape :: enum {
	Boxed,
	Line,
}

Tab_Fit :: enum {
	Mixed,
	Shrink,
	Scroll,
}

//   if ui.tab_bar("main", {shape = .Line, reorderable = true}) {
//   	if ui.tab_item("Users") { ... }
//   }
Tab_Bar_Config :: struct {
	shape:                 Tab_Shape,
	fit:                   Tab_Fit,
	radius:                Radius, // Boxed only; Line is always square
	padding:               Padding,
	reorderable:           bool,
	list_button:           bool,
	auto_select:           bool,
	no_middle_click_close: bool,
	no_scroll_buttons:     bool,
	no_tooltips:           bool,
	id:                    int, // tells apart bars with the same name
}

//   ui.tab_item("Report", {icon = ICON_FILE, closable = true}, &open)
Tab_Item_Config :: struct {
	icon:                  cstring, // an ICON_* shown before the label
	closable:              bool, // shows an X; pass `open` to learn when it is clicked
	unsaved:               bool,
	select:                bool, // make this the selected tab this frame
	leading:               bool,
	trailing:              bool,
	no_middle_click_close: bool,
	no_reorder:            bool,
	no_tooltip:            bool,
	id:                    int, // tells apart tabs with the same label
}

@(private)
Tab_Look :: struct {
	tab, hovered, selected, overline: Color,
	radius:                           Radius,
	overline_size:                    f32,
}

@(private)
tab_look :: proc(shape: Tab_Shape) -> Tab_Look {
	switch shape {
	case .Boxed:
		t := theme()
		return {t.surface, t.surface_active, t.primary.base, TRANSPARENT, .Default, 0}
	case .Line:
		t := theme()
		return {TRANSPARENT, with_alpha(t.primary.base, 0.20), TRANSPARENT, t.primary.border, .None, 2}
	}
	return {}
}

// Bars can nest, so the open ones form a stack.
@(private)
Tab_State :: struct {
	look:    Tab_Look,
	radius:  f32,
	padding: im.Vec2,
}

@(private)
TAB_MAX_DEPTH :: 8

@(private)
tab_stack: [TAB_MAX_DEPTH]Tab_State
@(private)
tab_depth: int

// Put tab_item calls inside the `if`. No matching end call is needed.
@(deferred_out = tab_bar_end)
tab_bar :: proc(name: cstring, cfg: Tab_Bar_Config = {}) -> bool {
	assert(tab_depth < TAB_MAX_DEPTH, "tab bars nested too deeply")
	look := tab_look(cfg.shape)
	tab_stack[tab_depth] = {
		look    = look,
		radius  = RADIUS[cfg.shape == .Line ? .None : cfg.radius],
		padding = PADDING[cfg.padding],
	}
	tab_depth += 1

	flags: im.TabBarFlags
	switch cfg.fit {
	case .Mixed:
		flags += {.FittingPolicyMixed}
	case .Shrink:
		flags += {.FittingPolicyShrink}
	case .Scroll:
		flags += {.FittingPolicyScroll}
	}
	if cfg.shape == .Line {
		flags += {.DrawSelectedOverline}
	}
	if cfg.reorderable {
		flags += {.Reorderable}
	}
	if cfg.list_button {
		flags += {.TabListPopupButton}
	}
	if cfg.auto_select {
		flags += {.AutoSelectNewTabs}
	}
	if cfg.no_middle_click_close {
		flags += {.NoCloseWithMiddleMouseButton}
	}
	if cfg.no_scroll_buttons {
		flags += {.NoTabListScrollingButtons}
	}
	if cfg.no_tooltips {
		flags += {.NoTooltip}
	}

	bar := name
	if cfg.id != 0 {
		bar = fmt.ctprintf("%s##%d", name, cfg.id)
	}

	// ImGui latches both in BeginTabBar and uses them to place every label.
	im.PushStyleVarImVec2(.FramePadding, tab_stack[tab_depth - 1].padding)
	im.PushStyleVar(.TabBarBorderSize, 0)
	defer im.PopStyleVar(2)
	return im.BeginTabBar(bar, flags)
}

@(private)
tab_bar_end :: proc(open: bool) {
	tab_depth -= 1
	if open {
		im.EndTabBar()
	}
}

// Returns true while this is the selected tab; draw its contents in the `if`.
// No matching end call is needed.
//
// For a closable tab pass `open`: it is cleared when the X is clicked, and the
// tab is not drawn at all once it is false, so skip the call to remove it.
@(deferred_out = tab_item_end)
tab_item :: proc(label: cstring, cfg: Tab_Item_Config = {}, open: ^bool = nil) -> bool {
	assert(tab_depth > 0, "tab_item must be inside a tab_bar")
	st := tab_stack[tab_depth - 1]

	// The ID comes from the label alone, so changing the icon keeps the same tab.
	shown := cfg.icon != "" ? fmt.ctprintf("%s  %s###%s", cfg.icon, label, label) : label

	flags: im.TabItemFlags
	if cfg.unsaved {
		flags += {.UnsavedDocument}
	}
	if cfg.select {
		flags += {.SetSelected}
	}
	if cfg.leading {
		flags += {.Leading}
	}
	if cfg.trailing {
		flags += {.Trailing}
	}
	if cfg.no_middle_click_close {
		flags += {.NoCloseWithMiddleMouseButton}
	}
	if cfg.no_reorder {
		flags += {.NoReorder}
	}
	if cfg.no_tooltip {
		flags += {.NoTooltip}
	}

	if cfg.id != 0 {
		im.PushIDInt(i32(cfg.id))
	}

	// The Dimmed colors match the normal ones so the bar looks the same
	// whether or not its window has focus.
	look := st.look
	im.PushStyleColorImVec4(.Tab, look.tab)
	im.PushStyleColorImVec4(.TabHovered, look.hovered)
	im.PushStyleColorImVec4(.TabSelected, look.selected)
	im.PushStyleColorImVec4(.TabSelectedOverline, look.overline)
	im.PushStyleColorImVec4(.TabDimmed, look.tab)
	im.PushStyleColorImVec4(.TabDimmedSelected, look.selected)
	im.PushStyleColorImVec4(.TabDimmedSelectedOverline, look.overline)
	im.PushStyleVar(.TabRounding, st.radius)
	im.PushStyleVar(.TabBorderSize, 0)
	im.PushStyleVar(.TabBarBorderSize, 0)
	im.PushStyleVar(.TabBarOverlineSize, look.overline_size)
	im.PushStyleVarImVec2(.FramePadding, st.padding)
	selected := im.BeginTabItem(shown, cfg.closable ? open : nil, flags)
	pointer_on_hover()
	im.PopStyleVar(5)
	im.PopStyleColor(7)
	if cfg.id != 0 {
		im.PopID()
	}
	return selected
}

@(private)
tab_item_end :: proc(selected: bool) {
	if selected {
		im.EndTabItem()
	}
}
