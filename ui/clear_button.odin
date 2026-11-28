package ui

import im "deps:odin-imgui"

// Square button with an X, for clearing a field. The X is drawn as lines, not
// an icon glyph, so it is exactly centered. Returns true when clicked.
@(private)
clear_button :: proc(height: f32, radius: Radius, disabled: bool) -> bool {
	clicked := button(
		"##clear",
		{kind = .Secondary, shape = .Text, radius = radius, dims = {height, height}, disabled = disabled},
	)
	lo, hi := im.GetItemRectMin(), im.GetItemRectMax()
	mid := (lo + hi) / 2
	arm := height * 0.17
	col := im.GetColorU32ImVec4(disabled ? theme().surface_active : theme().text)
	list := im.GetWindowDrawList()
	im.DrawList_AddLine(list, mid - {arm, arm}, mid + {arm, arm}, col, 1.5)
	im.DrawList_AddLine(list, mid - {arm, -arm}, mid + {arm, -arm}, col, 1.5)
	return clicked
}
