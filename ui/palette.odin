package ui

import im "deps:odin-imgui"

// State of one palette. The zero value is closed and empty; keep it across
// frames (a `@(static)` variable or a field of your state).
Palette :: struct {
	query:  Text_Buffer,
	cursor: int, // highlighted row among the matches
	wanted: bool, // set by palette_show, handled on the next palette call
}

// Everything that can be tweaked per palette. Unset fields are the zero value
// (520 px wide, 8 rows, no keyboard shortcut).
//
//   ui.palette(&p, options, {shortcut = .P, placeholder = "Go to..."})
Palette_Config :: struct {
	placeholder: cstring,
	width:       f32, // 0 = 520
	rows:        int, // most rows shown before it scrolls; 0 = 8
	shortcut:    Maybe(im.Key), // opens it together with Ctrl (Cmd on macOS)
	id:          int, // tells apart palettes in the same ID scope
}

@(private)
PALETTE_WIDTH :: 520

@(private)
PALETTE_ROWS :: 8

// Extra space above and below each entry's text, and left of it.
// Space above the first entry and below the last, so the highlight isn't clipped.
@(private)
PALETTE_LIST_PAD :: 4.0

// Corner rounding of the highlighted entry.
@(private)
PALETTE_ROW_RADIUS :: 6.0

@(private)
PALETTE_ROW_PAD :: im.Vec2{8, 6}

// Opens the palette on the next palette() call, e.g. from a button.
palette_show :: proc(p: ^Palette) {
	p.wanted = true
}

// Quick-open palette, like VS Code's Ctrl+P. Call it every frame, outside any
// window. Typing filters `options` (letters in order, case-insensitive: "tbs"
// finds "Tabs"), Up / Down move, Enter or a click picks, Escape closes.
// Returns true on the frame an option is picked, with its value.
//
//   if value, ok := ui.palette(&p, options, {shortcut = .P}); ok { ... }
palette :: proc(
	p: ^Palette,
	options: []Select_Option($T),
	cfg: Palette_Config = {},
) -> (
	value: T,
	ok: bool,
) {
	if key, has := cfg.shortcut.?; has {
		ctrl := i32(im.Key.ImGuiMod_Ctrl) | i32(key)
		super := i32(im.Key.ImGuiMod_Super) | i32(key)
		if im.IsKeyChordPressed(ctrl) || im.IsKeyChordPressed(super) {
			p.wanted = true
		}
	}

	id_scope(cfg.id)

	if p.wanted {
		p.wanted = false
		im.OpenPopup("##palette")
		buffer_clear(&p.query)
		p.cursor = 0
	}

	t := theme()
	vp := im.GetMainViewport()
	im.SetNextWindowPos({vp.WorkPos.x + vp.WorkSize.x / 2, vp.WorkPos.y + 60}, .Always, {0.5, 0})
	im.SetNextWindowSize({cfg.width > 0 ? cfg.width : PALETTE_WIDTH, 0})
	im.PushStyleColorImVec4(.PopupBg, t.surface)
	im.PushStyleColorImVec4(.Border, t.border)
	im.PushStyleVar(.PopupRounding, 12)
	im.PushStyleVar(.PopupBorderSize, 1)
	im.PushStyleVarImVec2(.WindowPadding, {8, 8})
	defer im.PopStyleVar(3)
	defer im.PopStyleColor(2)

	if !im.BeginPopup("##palette") {
		return
	}
	defer im.EndPopup()

	if im.IsWindowAppearing() {
		im.SetKeyboardFocusHere()
	}
	if field({prefix = ICON_MAGNIFYING_GLASS}) {
		if input_text(&p.query, {placeholder = cfg.placeholder}) {
			p.cursor = 0
		}
	}
	spacing()

	matches := make([dynamic]int, context.temp_allocator)
	query := buffer_value(&p.query)
	for o, i in options {
		if fuzzy_match(string(o.label), query) {
			append(&matches, i)
		}
	}

	moved := false
	if im.IsKeyPressed(.DownArrow) {
		p.cursor += 1
		moved = true
	}
	if im.IsKeyPressed(.UpArrow) {
		p.cursor -= 1
		moved = true
	}
	p.cursor = clamp(p.cursor, 0, max(len(matches) - 1, 0))

	if len(matches) == 0 {
		im.TextDisabledUnformatted("No results")
		return
	}

	if im.IsKeyPressed(.Enter, false) || im.IsKeyPressed(.KeypadEnter, false) {
		if o := options[matches[p.cursor]]; !o.disabled {
			value, ok = o.value, true
			im.CloseCurrentPopup()
			return
		}
	}

	// ImGui draws selectable backgrounds with square corners, so hide its own
	// and paint a rounded one behind each row.
	for col in ([?]im.Col{.Header, .HeaderHovered, .HeaderActive}) {
		im.PushStyleColorImVec4(col, {})
	}
	defer im.PopStyleColor(3)

	row_h := im.GetTextLineHeight() + 2 * PALETTE_ROW_PAD.y
	row := row_h + im.GetStyle().ItemSpacing.y
	height :=
		f32(min(len(matches), cfg.rows > 0 ? cfg.rows : PALETTE_ROWS)) * row + 2 * PALETTE_LIST_PAD
	im.PushStyleVarImVec2(.WindowPadding, {PALETTE_ROW_PAD.x, PALETTE_LIST_PAD})
	im.PushStyleVarImVec2(.SelectableTextAlign, {0, 0.5})
	defer im.PopStyleVar(2)
	if im.BeginChild("##rows", {0, height}, {.AlwaysUseWindowPadding}) {
		for m, i in matches {
			o := options[m]
			im.PushIDInt(i32(m))
			list := im.GetWindowDrawList()
			im.DrawList_ChannelsSplit(list, 2)
			im.DrawList_ChannelsSetCurrent(list, 1)
			picked := im.Selectable(o.label, i == p.cursor, o.disabled ? {.Disabled} : {}, {0, row_h})
			pointer_on_hover()
			if picked {
				value, ok = o.value, true
				im.CloseCurrentPopup()
			}
			bg: Color
			if i == p.cursor {
				bg = t.primary.base
			} else if !o.disabled && im.IsItemActive() {
				bg = t.surface_active
			} else if !o.disabled && im.IsItemHovered() {
				bg = t.surface_hover
			}
			im.DrawList_ChannelsSetCurrent(list, 0)
			if bg.w > 0 {
				im.DrawList_AddRectFilled(
					list,
					im.GetItemRectMin(),
					im.GetItemRectMax(),
					im.GetColorU32ImVec4(bg),
					PALETTE_ROW_RADIUS,
				)
			}
			im.DrawList_ChannelsMerge(list)
			if i == p.cursor && moved {
				im.SetScrollHereY()
			}
			im.PopID()
		}
	}
	im.EndChild()
	return
}

// Case-insensitive (ASCII) subsequence test: every character of `needle` shows
// up in `haystack`, in order.
@(private)
fuzzy_match :: proc(haystack, needle: string) -> bool {
	lower :: proc(b: u8) -> u8 {
		return b + 32 if b >= 'A' && b <= 'Z' else b
	}
	j := 0
	for i in 0 ..< len(haystack) {
		if j < len(needle) && lower(haystack[i]) == lower(needle[j]) {
			j += 1
		}
	}
	return j == len(needle)
}
