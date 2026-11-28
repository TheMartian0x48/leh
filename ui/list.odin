package ui

import "core:fmt"

import im "deps:odin-imgui"

List_Style :: enum {
	Bullet,
	Number, // "1." "2." ...
	None, // no marker, items are just indented
}

// Everything that can be tweaked per list. Unset fields are the zero value
// (bullets, ImGui's own gap between items, marker column sized to the font).
//
//   ui.list({style = .Number, start = 5})
List_Config :: struct {
	style:   List_Style,
	start:   int, // first number of a numbered list; 0 = 1
	spacing: Maybe(f32), // extra gap between items, in ImGui pixels
	indent:  Maybe(f32), // width of the marker column, in ImGui pixels
	id:      int, // tells apart lists that sit at the same place
}

@(private)
LIST_MAX_DEPTH :: 8

@(private)
List_Level :: struct {
	cfg:    List_Config,
	count:  int, // items drawn so far
	gutter: f32, // marker column width
}

// One entry per list that is currently open, so items know their list.
@(private)
list_stack: [LIST_MAX_DEPTH]List_Level

@(private)
list_depth: int

// Vertical list of items. Lists nest: put a list inside an item. No matching
// end call is needed: it runs when the `if` scope ends.
//
//   if ui.list({style = .Number}) {
//       if ui.list_item() { ui.text("First") }
//       if ui.list_item() {
//           ui.text("Second")
//           if ui.list() {                      // nested list
//               if ui.list_item() { ui.text("Child") }
//           }
//       }
//   }
@(deferred_out = list_end)
list :: proc(cfg: List_Config = {}) -> bool {
	assert(list_depth < LIST_MAX_DEPTH, "lists nest at most 8 levels deep")

	if cfg.id != 0 {
		im.PushIDInt(i32(cfg.id))
	} else {
		im.PushIDInt(i32(list_depth))
	}

	size := im.GetFontSize()
	gutter: f32
	switch cfg.style {
	case .Bullet:
		gutter = size * 1.25
	case .Number:
		gutter = im.CalcTextSize("99.").x + size * 0.5
	case .None:
		gutter = size * 1.25
	}

	list_stack[list_depth] = {
		cfg    = cfg,
		count  = cfg.start != 0 ? cfg.start - 1 : 0,
		gutter = cfg.indent.? or_else gutter,
	}
	list_depth += 1
	return true
}

@(private)
list_end :: proc(_: bool) {
	list_depth -= 1
	im.PopID()
}

// One item of the enclosing list: a marker, then its content. The content is
// plain ImGui code, so it can hold anything: text, buttons, another list.
// No matching end call is needed: it runs when the `if` scope ends.
@(deferred_out = list_item_end)
list_item :: proc() -> bool {
	assert(list_depth > 0, "list_item must be inside a list")
	level := &list_stack[list_depth - 1]
	level.count += 1

	if spacing, ok := level.cfg.spacing.?; ok && level.count > list_first(level) {
		im.Dummy({0, spacing})
	}
	im.PushIDInt(i32(level.count))

	// Marker is drawn in place without moving the cursor; the content then
	// starts one marker column to the right, on the same line.
	pos := im.GetCursorScreenPos()
	line := im.GetTextLineHeight()
	color := im.GetColorU32ImVec4(theme().text_muted)
	draw := im.GetWindowDrawList()

	switch level.cfg.style {
	case .Bullet:
		radius := im.GetFontSize() * 0.11
		im.DrawList_AddCircleFilled(
			draw,
			{pos.x + level.gutter * 0.4, pos.y + line / 2},
			radius,
			color,
		)
	case .Number:
		label := fmt.ctprintf("%d.", level.count)
		im.DrawList_AddText(
			draw,
			{pos.x + level.gutter - im.CalcTextSize(label).x - im.GetFontSize() * 0.3, pos.y},
			color,
			label,
		)
	case .None:
	}

	im.Indent(level.gutter)
	return true
}

@(private)
list_item_end :: proc(_: bool) {
	im.Unindent(list_stack[list_depth - 1].gutter)
	im.PopID()
}

@(private)
list_first :: proc(level: ^List_Level) -> int {
	return level.cfg.start != 0 ? level.cfg.start : 1
}
