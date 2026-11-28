package ui

import im "deps:odin-imgui"

// One entry of a select. `T` is typically an enum or an int.
Select_Option :: struct($T: typeid) {
	label:    cstring,
	value:    T,
	disabled: bool, // shown dimmed, can't be picked
}

// Everything that can be tweaked per select. Unset fields are the zero value
// (Default size, radius .Default, fills the available width).
//
//   ui.select("Fruit", &fruit, options, {searchable = true, clearable = true})
Select_Config :: struct {
	placeholder: cstring, // shown while nothing is selected
	searchable:  bool, // filter box at the top of the popup (case-insensitive substring)
	clearable:   bool, // X button next to the field that unsets the value
	radius:      Radius,
	size:        Size,
	width:       f32, // 0 = fill the available width
	disabled:    bool, // dimmed, ignores input, never returns true
	center:      bool, // centers the selected text in the field and the rows in the popup
	id:          int, // tells apart selects with the same label
}

@(private)
SELECT_FILTER_LEN :: 64

// Filter text of the open select. Only one dropdown is open at a time, and it
// is cleared whenever the popup opens.
@(private)
select_filter: [SELECT_FILTER_LEN]u8

// Labeled dropdown. The label is drawn above the field. `value` is the
// selected option's value; unset means nothing is selected. Returns true on
// the frame the selection changes (including when it is cleared).
select :: proc(
	label: cstring,
	value: ^Maybe($T),
	options: []Select_Option(T),
	cfg: Select_Config = {},
) -> (
	changed: bool,
) {
	id_scope(cfg.id)
	im.PushID(label)
	defer im.PopID()

	im.BeginDisabled(cfg.disabled)
	defer im.EndDisabled()

	c := control_off()
	t := theme()
	im.PushStyleColorImVec4(.FrameBg, c.base)
	im.PushStyleColorImVec4(.FrameBgHovered, c.hovered)
	im.PushStyleColorImVec4(.FrameBgActive, c.active)
	im.PushStyleColorImVec4(.Border, c.border)
	im.PushStyleColorImVec4(.PopupBg, t.surface)
	im.PushStyleColorImVec4(.Header, t.primary.base)
	im.PushStyleColorImVec4(.HeaderHovered, t.surface_hover)
	im.PushStyleColorImVec4(.HeaderActive, t.surface_active)
	radius := RADIUS[cfg.radius]
	im.PushStyleVar(.FrameBorderSize, 1)
	im.PushStyleVar(.FrameRounding, radius)
	im.PushStyleVar(.PopupRounding, min(radius, 12))
	im.PushStyleVarImVec2(.FramePadding, FRAME_PADDING[cfg.size])
	defer im.PopStyleVar(4)
	defer im.PopStyleColor(8)

	if label != "" {
		im.TextUnformatted(label)
	}

	// Which option is selected, if any.
	selected := -1
	if v, ok := value^.?; ok {
		for o, i in options {
			if o.value == v {
				selected = i
				break
			}
		}
	}

	height := im.GetFrameHeight()
	clear_width: f32 = cfg.clearable ? height + im.GetStyle().ItemSpacing.x : 0
	width := (cfg.width > 0 ? cfg.width : im.GetContentRegionAvail().x) - clear_width
	field_pos := im.GetCursorScreenPos()

	preview: cstring = cfg.placeholder
	if selected >= 0 {
		preview = options[selected].label
	} else {
		im.PushStyleColorImVec4(.Text, t.text_muted)
	}
	im.SetNextItemWidth(width)
	// ImGui draws the preview left-aligned, so a centered one is drawn by hand.
	open := im.BeginCombo("##field", cfg.center ? "" : preview, {.NoArrowButton})
	pointer_on_hover()
	if cfg.center {
		tsize := im.CalcTextSize(preview)
		col := selected < 0 ? t.text_muted : t.text
		im.DrawList_AddText(
			im.GetWindowDrawList(),
			{field_pos.x + (width - tsize.x) / 2, field_pos.y + (height - tsize.y) / 2},
			im.GetColorU32ImVec4(col),
			preview,
		)
	}
	if selected < 0 {
		im.PopStyleColor() // only the preview text is dimmed, not the popup rows
	}

	// Caret on the right edge, vertically centered in the field.
	caret: cstring = open ? ICON_CARET_UP : ICON_CARET_DOWN
	size := im.CalcTextSize(caret)
	im.DrawList_AddText(
		im.GetWindowDrawList(),
		{
			field_pos.x + width - FRAME_PADDING[cfg.size].x - size.x,
			field_pos.y + (height - size.y) / 2,
		},
		im.GetColorU32ImVec4(t.text),
		caret,
	)

	if open {
		if cfg.center {
			im.PushStyleVarImVec2(.SelectableTextAlign, {0.5, 0})
		}
		changed = select_popup(value, options, selected, cfg.searchable)
		if cfg.center {
			im.PopStyleVar()
		}
		im.EndCombo()
	}

	if cfg.clearable {
		im.SameLine()
		if clear_button(height, cfg.radius, selected < 0) {
			value^ = nil
			changed = true
		}
	}
	return
}

// Rows of the open popup, optionally preceded by the filter box.
@(private)
select_popup :: proc(
	value: ^Maybe($T),
	options: []Select_Option(T),
	selected: int,
	searchable: bool,
) -> (
	changed: bool,
) {
	filter: cstring
	if searchable {
		if im.IsWindowAppearing() {
			select_filter = {}
			im.SetKeyboardFocusHere()
		}
		im.SetNextItemWidth(-1)
		im.InputTextWithHint("##filter", "Search", cstring(&select_filter[0]), SELECT_FILTER_LEN)
		filter = cstring(&select_filter[0])
		im.Separator()
	}

	shown := 0
	for o, i in options {
		if filter != "" && !contains_fold(string(o.label), string(filter)) {
			continue
		}
		shown += 1
		im.PushIDInt(i32(i))
		picked := im.Selectable(o.label, i == selected, o.disabled ? {.Disabled} : {})
		pointer_on_hover()
		if picked {
			value^ = o.value
			changed = true
		}
		if i == selected {
			im.SetItemDefaultFocus()
		}
		im.PopID()
	}
	if shown == 0 {
		im.TextDisabledUnformatted("No results")
	}
	return
}

// Case-insensitive (ASCII) substring test.
@(private)
contains_fold :: proc(haystack, needle: string) -> bool {
	lower :: proc(b: u8) -> u8 {
		return b + 32 if b >= 'A' && b <= 'Z' else b
	}
	outer: for start in 0 ..= len(haystack) - len(needle) {
		for j in 0 ..< len(needle) {
			if lower(haystack[start + j]) != lower(needle[j]) {
				continue outer
			}
		}
		return true
	}
	return len(needle) == 0
}
