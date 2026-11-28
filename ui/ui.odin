package ui

import im "deps:odin-imgui"

// Types shared by several widgets.

Vec2 :: im.Vec2

// Color role of a widget. Each kind maps to an Intent of the current theme.
Kind :: enum u8 {
	Primary,
	Secondary,
	Success,
	Warning,
	Danger,
	Info,
}

// Colors of a kind in the current theme.
intent :: proc(kind: Kind) -> Intent {
	t := theme()
	switch kind {
	case .Primary:
		return t.primary
	case .Secondary:
		return t.secondary
	case .Success:
		return t.success
	case .Warning:
		return t.warning
	case .Danger:
		return t.danger
	case .Info:
		return t.info
	}
	return {}
}

// How a kind's colors are applied: filled, tinted, outlined, or text only.
Shape :: enum u8 {
	Solid,
	Soft,
	Outline,
	Text,
}

// Height of a control (checkbox, radio, field, select, progress bar).
Size :: enum u8 {
	Default,
	Small,
	Large,
}

// Corner rounding of a widget. The zero value is .Default.
Radius :: enum u8 {
	Default,
	None,
	Round,
	Pilled,
}

// Rounding in ImGui pixels for each Radius.
@(private)
RADIUS := [Radius]f32 {
	.Default = 6,
	.None    = 0,
	.Round   = 12,
	.Pilled  = 999, // ImGui clamps rounding to half the height
}

// Space between a widget's label and its edge (buttons, tabs).
Padding :: enum u8 {
	Default,
	Compact,
	Comfortable,
	Large,
}

// Padding in ImGui pixels for each Padding, as {x, y}.
@(private)
PADDING := [Padding]im.Vec2 {
	.Default     = {12, 8},
	.Compact     = {2, 1},
	.Comfortable = {8, 5},
	.Large       = {14, 9},
}

// FramePadding of fields and selects, as {x, y}. ImGui sizes them as font size + 2 * y.
@(private)
FRAME_PADDING := [Size]im.Vec2 {
	.Default = {12, 8},
	.Small   = {8, 4},
	.Large   = {14, 11},
}

// FramePadding of checkboxes and radios, as {x, y}. ImGui sizes the box as font size + 2 * y.
@(private)
CONTROL_PADDING := [Size]im.Vec2 {
	.Default = {4, 3},
	.Small   = {3, 1},
	.Large   = {6, 6},
}

// Gap between a checkbox / radio and its label, in ImGui pixels (ImGui's default is {4, 4}).
@(private)
CONTROL_LABEL_GAP :: 8.0


// Pushes an ImGui ID scope for a widget's `id` config field, so widgets with
// the same label stay apart (e.g. in a loop). 0 = none. Call it as a statement;
// the scope ends with the calling proc.
@(private, deferred_in_out = id_scope_end)
id_scope :: proc(id: int) -> bool {
	if id != 0 {
		im.PushIDInt(i32(id))
	}
	return id != 0
}

@(private)
id_scope_end :: proc(_: int, pushed: bool) {
	if pushed {
		im.PopID()
	}
}

// Shows the pointing-hand cursor while the item just drawn is hovered. ImGui
// never does this itself. A disabled item is never reported as hovered, so it
// keeps the arrow. Call it right after the item.
@(private)
pointer_on_hover :: proc() {
	if im.IsItemHovered() {
		im.SetMouseCursor(.Hand)
	}
}

// im  function alias

same_line :: im.SameLine

new_line :: im.NewLine

spacing :: im.Spacing

separator :: im.Separator

separator_text :: im.SeparatorText

// Collapsible section, open by default. No matching end call is needed: it
// runs when the `if` scope ends.
//
//   if ui.tree_node("Shape") { ... }
@(deferred_out = tree_node_end)
tree_node :: proc(label: cstring, open := true) -> bool {
	return im.TreeNodeEx(label, open ? {.DefaultOpen} : {})
}

@(private)
tree_node_end :: proc(open: bool) {
	if open {
		im.TreePop()
	}
}

// Set by anything that animates; the app's frame loop reads and clears it with
// frame_requested so it keeps drawing instead of sleeping.
@(private)
frame_wanted: bool

// Asks the app's frame loop to draw again right away. Call it every frame
// from anything that animates.
request_frame :: proc() {
	frame_wanted = true
}

// True if something drawn this frame is animating, so the next frame should
// follow right away. Clears the request.
frame_requested :: proc() -> bool {
	defer frame_wanted = false
	return frame_wanted
}
