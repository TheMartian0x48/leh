package ui

import im "deps:odin-imgui"

// State of one accordion: which sections are open, and whether opening a
// section closes the others. Keep it in your app state, it must outlive a frame.
//
//   Settings :: struct { accordion: ui.Accordion }
//   settings.accordion.exclusive = true   // only one section open at a time
Accordion :: struct {
	exclusive: bool,
	open:      bit_set[0 ..< 64], // section indices that are open
}

Accordion_Config :: struct {
	radius:   Radius,
	disabled: bool, // header ignores clicks; the section keeps its open state
}

@(private)
ACCORDION_PADDING :: im.Vec2{12, 8} // header padding, in ImGui pixels

@(private)
ACCORDION_INDENT :: 16.0 // body indent, in ImGui pixels

// One section of an accordion: a full-width header with a caret, and a body
// that is drawn only while open. The body is plain ImGui code, so it can hold
// anything: text, buttons, checkboxes, tables, even another accordion.
// `index` identifies the section within `group` (0..63) and is also its ID.
//
//   if ui.accordion(&group, 0, "Audio") {
//       ui.checkbox("Enable sound", &state.sound)
//   }
//
// No matching end call is needed: it runs when the `if` scope ends.
@(deferred_out = accordion_end)
accordion :: proc(
	group: ^Accordion,
	index: int,
	label: cstring,
	cfg: Accordion_Config = {},
) -> bool {
	assert(index >= 0 && index < 64, "accordion index must be 0..63")
	im.PushIDInt(i32(index))

	c := theme().secondary
	im.PushStyleColorImVec4(.Button, c.base)
	im.PushStyleColorImVec4(.ButtonHovered, c.hovered)
	im.PushStyleColorImVec4(.ButtonActive, c.active)
	im.PushStyleColorImVec4(.Text, c.text)
	im.PushStyleColorImVec4(.Border, c.border)
	im.PushStyleVar(.FrameBorderSize, 1)
	im.PushStyleVar(.FrameRounding, RADIUS[cfg.radius])
	im.PushStyleVarImVec2(.FramePadding, ACCORDION_PADDING)
	im.PushStyleVarImVec2(.ButtonTextAlign, {0, 0.5}) // label on the left

	im.BeginDisabled(cfg.disabled)
	clicked := im.Button(label, {im.GetContentRegionAvail().x, 0})
	pointer_on_hover()

	// Caret on the right edge, vertically centered in the header.
	caret: cstring = index in group.open ? ICON_CARET_UP : ICON_CARET_DOWN
	lo, hi := im.GetItemRectMin(), im.GetItemRectMax()
	size := im.CalcTextSize(caret)
	im.DrawList_AddText(
		im.GetWindowDrawList(),
		{hi.x - ACCORDION_PADDING.x - size.x, lo.y + (hi.y - lo.y - size.y) / 2},
		im.GetColorU32ImVec4(c.text),
		caret,
	)
	im.EndDisabled()

	im.PopStyleVar(4)
	im.PopStyleColor(5)

	if clicked {
		switch {
		case index in group.open:
			group.open -= {index}
		case group.exclusive:
			group.open = {index}
		case:
			group.open += {index}
		}
	}

	open := index in group.open
	if open {
		im.Indent(ACCORDION_INDENT)
	}
	return open
}

@(private)
accordion_end :: proc(open: bool) {
	if open {
		im.Unindent(ACCORDION_INDENT)
		im.Spacing()
	}
	im.PopID()
}
