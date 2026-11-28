package gallery

import "core:slice"
import "core:strings"

import "leh:ui"

@(private = "file")
User :: struct {
	id:   int,
	name: cstring,
	age:  int,
	role: cstring,
}

@(private = "file")
users := [?]User {
	{1, "Ada Lovelace", 36, "Engineer"},
	{2, "Grace Hopper", 85, "Admiral"},
	{3, "Alan Turing", 41, "Researcher"},
	{4, "Linus Torvalds", 55, "Maintainer"},
	{5, "Margaret Hamilton", 87, "Director"},
	{6, "Dennis Ritchie", 70, "Engineer"},
	{7, "Barbara Liskov", 84, "Professor"},
	{8, "Ken Thompson", 82, "Engineer"},
}

@(private = "file")
BASIC_COLUMNS := [?]ui.Table_Column {
	{label = "Name"},
	{label = "Role"},
	{label = "Age", sizing = .Fixed, width = 70, align = .Right},
}

@(private = "file")
SORT_COLUMNS := [?]ui.Table_Column {
	{label = "Name", default_sort = true},
	{label = "Role"},
	{label = "Age", sizing = .Fixed, width = 70, align = .Right},
}

@(private = "file")
ACTION_COLUMNS := [?]ui.Table_Column {
	{label = "Name"},
	{label = "Status", sizing = .Fixed, width = 100},
	{label = "", sizing = .Fixed, width = 80, no_sort = true},
}

// What to look at, then the config that produces it, one option per line.
@(private = "file")
caption :: proc(look_for: cstring, config: cstring) {
	ui.text_wrapped(look_for)
	ui.text_styled({color = ui.theme().text_muted, before = 0.1, after = 0.3}, config)
}

// The Name / Role / Age cells of one row.
@(private = "file")
user_row :: proc(u: User) {
	ui.table_next_row()
	ui.table_next_column()
	ui.table_text("%s", u.name)
	ui.table_next_column()
	ui.table_text("%s", u.role)
	ui.table_next_column()
	ui.table_text("%d", u.age)
}

// Borders and stripes, sorting, scrolling with a frozen header, resizable columns, and widgets in cells.
table_gallery :: proc() {
	@(static) sorted: [len(users)]User
	@(static) ready: bool
	@(static) removed: [len(users) + 1]bool

	if !ready {
		sorted = users
		ready = true
	}

	ui.separator_text("Basic")
	caption(
		"Lines between every cell and alternating row shading. The Age column is a fixed 70 px, right aligned; the others share the rest.",
		"border = .All\nstriped = true",
	)
	if ui.table("basic", {columns = BASIC_COLUMNS[:], border = .All, striped = true, id = 1}) {
		for u in users[:4] {
			user_row(u)
		}
	}

	ui.separator_text("Border")
	ui.text_wrapped("Each style of line, same two rows.")
	for border in ui.Table_Border {
		ui.text_styled(
			{color = ui.theme().text_muted, before = 0.3, after = 0.1},
			"border = .%v",
			border,
		)
		if ui.table(
			"border",
			{columns = BASIC_COLUMNS[:], border = border, id = 10 + int(border)},
		) {
			for u in users[:2] {
				user_row(u)
			}
		}
	}

	ui.separator_text("Sortable")
	caption(
		"Click a header to sort by it; click again to reverse. The table only reports the choice, the rows are sorted by the app.",
		"sortable = true\ncolumn: default_sort = true",
	)
	if ui.table(
		"sortable",
		{columns = SORT_COLUMNS[:], border = .Horizontal, striped = true, sortable = true, id = 2},
	) {
		if sort, changed, ok := ui.table_sort(); ok && changed {
			sort_users(sorted[:], sort)
		}
		for u in sorted {
			user_row(u)
		}
	}

	ui.separator_text("Padding")
	ui.text_wrapped("Space around the content of each cell, same sizes as buttons.")
	for padding in ui.Padding {
		ui.text_styled(
			{color = ui.theme().text_muted, before = 0.3, after = 0.1},
			"padding = .%v",
			padding,
		)
		if ui.table(
			"padding",
			{columns = BASIC_COLUMNS[:], border = .All, padding = padding, id = 20 + int(padding)},
		) {
			for u in users[:2] {
				user_row(u)
			}
		}
	}

	ui.separator_text("No header")
	caption(
		"No header row, so no sorting, resizing or hiding by header. Useful for a plain list of values; the columns still set the widths and alignment.",
		"no_headers = true",
	)
	if ui.table(
		"no_headers",
		{
			columns = BASIC_COLUMNS[:],
			border = .Horizontal,
			striped = true,
			no_headers = true,
			id = 6,
		},
	) {
		for u in users[:4] {
			user_row(u)
		}
	}

	ui.separator_text("Scroll")
	caption(
		"The table is 120 px tall and scrolls; the header row stays put while the rows move under it.",
		"height = 120\nscroll_y = true\nfreeze_header = true",
	)
	if ui.table(
		"scroll",
		{
			columns = BASIC_COLUMNS[:],
			border = .All,
			striped = true,
			scroll_y = true,
			freeze_header = true,
			height = 120,
			id = 3,
		},
	) {
		for u in users {
			user_row(u)
		}
	}

	ui.separator_text("Resize, reorder, hide")
	caption(
		"Drag a header border to resize, drag a header to move the column, right-click a header to hide columns. The hovered column is tinted.",
		"resizable = true\nreorderable = true\nhideable = true\nhighlight_hover = true",
	)
	if ui.table(
		"flex",
		{
			columns = BASIC_COLUMNS[:],
			border = .Vertical,
			resizable = true,
			reorderable = true,
			hideable = true,
			highlight_hover = true,
			id = 4,
		},
	) {
		for u in users[:3] {
			user_row(u)
		}
	}

	ui.separator_text("Widgets in cells")
	caption(
		"A cell can hold any widget. Give each row's widgets that row's id so they stay separate.",
		"ui.badge(..., {id = u.id})\nui.button(\"Remove\", {id = u.id})",
	)
	if ui.table("actions", {columns = ACTION_COLUMNS[:], border = .All, id = 5}) {
		for u in users[:4] {
			if removed[u.id] {
				continue
			}
			ui.table_next_row()
			ui.table_next_column()
			ui.table_text("%s", u.name)
			ui.table_next_column()
			ui.badge(
				u.age > 60 ? "Senior" : "Active",
				{kind = u.age > 60 ? .Warning : .Success, id = u.id},
			)
			ui.table_next_column()
			if ui.button("Remove", {kind = .Danger, shape = .Soft, id = u.id}) {
				removed[u.id] = true
			}
		}
	}
	if ui.button("Restore rows", {kind = .Secondary}) {
		removed = {}
	}
}

@(private = "file")
sort_users :: proc(list: []User, sort: ui.Table_Sort) {
	switch sort.column {
	case 0:
		slice.sort_by(
			list,
			proc(a, b: User) -> bool {return strings.compare(string(a.name), string(b.name)) < 0},
		)
	case 1:
		slice.sort_by(
			list,
			proc(a, b: User) -> bool {return strings.compare(string(a.role), string(b.role)) < 0},
		)
	case 2:
		slice.sort_by(list, proc(a, b: User) -> bool {return a.age < b.age})
	}
	if !sort.ascending {
		slice.reverse(list)
	}
}
