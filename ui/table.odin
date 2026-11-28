package ui

import "core:fmt"

import im "deps:odin-imgui"

// Which lines a table draws between cells.
Table_Border :: enum u8 {
	All,
	None,
	Horizontal, // between rows
	Vertical, // between columns
	Outer, // around the table only
	Inner, // between cells only
}

// How a column gets its width.
Table_Sizing :: enum u8 {
	Stretch, // shares the free space; `width` is its weight
	Fixed, // `width` pixels
}

// Where text sits in its cell. Honored by table_text.
Column_Align :: enum u8 {
	Left,
	Center,
	Right,
}

// One column of a table. Unset fields are the zero value (stretches with weight
// 1, left aligned, can be sorted, resized, hidden and reordered).
//
//   {label = "Name"}
//   {label = "Age", sizing = .Fixed, width = 60, align = .Right}
Table_Column :: struct {
	label:        cstring, // header text; "" = no header text
	sizing:       Table_Sizing,
	width:        f32, // pixels when Fixed, weight when Stretch; 0 = automatic
	align:        Column_Align,
	no_sort:      bool, // clicking the header doesn't sort
	no_resize:    bool,
	no_hide:      bool,
	no_reorder:   bool,
	default_hide: bool, // starts hidden
	default_sort: bool, // sorted by this column at first
}

// Everything that can be tweaked per table. Unset fields are the zero value
// (no lines, plain rows, padding .Default, fits its content).
//
//   if ui.table("users", {columns = COLUMNS, border = .All, striped = true, sortable = true}) {
//   	for u in users {
//   		ui.table_next_row()
//   		ui.table_next_column(); ui.table_text("%s", u.name)
//   		ui.table_next_column(); ui.table_text("%d", u.age)
//   	}
//   }
Table_Config :: struct {
	columns:         []Table_Column, // required; kept by reference while the table is open
	border:          Table_Border,
	padding:         Padding, // space around the content of each cell
	striped:         bool, // alternating row background
	resizable:       bool, // drag the header borders
	reorderable:     bool, // drag the headers
	hideable:        bool, // right-click a header to hide columns
	sortable:        bool, // clicking a header sorts; read it with table_sort
	sort_multi:      bool, // shift-click sorts by several columns; read with table_sort_specs
	highlight_hover: bool, // tints the hovered column
	scroll_x:        bool,
	scroll_y:        bool, // needs `height`
	freeze_header:   bool, // header row stays visible while scrolling
	freeze_cols:     int, // this many leading columns stay visible while scrolling
	height:          f32, // outer height in pixels; 0 = fit the rows
	no_headers:      bool, // skip the header row
	id:              int, // tells apart tables with the same name
}

// One sort directive: which column, which way.
Table_Sort :: struct {
	column:    int, // index into Table_Config.columns
	ascending: bool,
}

// Tables can nest, so the open ones form a stack.
@(private)
Table_Level :: struct {
	columns: []Table_Column,
}

@(private)
TABLE_MAX_DEPTH :: 8

@(private)
table_stack: [TABLE_MAX_DEPTH]Table_Level

@(private)
table_depth: int

// Grid of rows and columns. Declare the columns in the config; the header row is
// drawn for you. Then, for each row, call table_next_row, and table_next_column
// before the content of each cell: a cell can hold any widget. No matching end
// call is needed: it runs when the `if` scope ends.
@(deferred_out = table_end)
table :: proc(name: cstring, cfg: Table_Config = {}) -> bool {
	assert(len(cfg.columns) > 0, "table needs at least one column")
	assert(table_depth < TABLE_MAX_DEPTH, "tables nested too deeply")

	flags: im.TableFlags
	if cfg.striped {flags |= im.TableFlags_RowBg}
	if cfg.resizable {flags |= im.TableFlags_Resizable}
	if cfg.reorderable {flags |= im.TableFlags_Reorderable}
	if cfg.hideable {flags |= im.TableFlags_Hideable}
	if cfg.sortable {flags |= im.TableFlags_Sortable}
	if cfg.sort_multi {flags |= im.TableFlags_SortMulti}
	if cfg.highlight_hover {flags |= im.TableFlags_HighlightHoveredColumn}
	if cfg.scroll_x {flags |= im.TableFlags_ScrollX}
	if cfg.scroll_y {flags |= im.TableFlags_ScrollY}
	switch cfg.border {
	case .None:
	case .Horizontal:
		flags |= im.TableFlags_BordersH
	case .Vertical:
		flags |= im.TableFlags_BordersV
	case .All:
		flags |= im.TableFlags_Borders
	case .Outer:
		flags |= im.TableFlags_BordersOuter
	case .Inner:
		flags |= im.TableFlags_BordersInner
	}

	// Not id_scope: ImGui pushes its own ID inside BeginTable and pops it in
	// EndTable, which runs after this proc returns.
	label := name
	if cfg.id != 0 {
		label = fmt.ctprintf("%s##%d", name, cfg.id)
	}

	// ImGui reads the cell padding while the rows are laid out, not only in
	// BeginTable, so it stays pushed until table_end.
	im.PushStyleVarImVec2(.CellPadding, PADDING[cfg.padding])

	if !im.BeginTable(label, i32(len(cfg.columns)), flags, {0, cfg.height}) {
		return false
	}
	table_stack[table_depth] = {
		columns = cfg.columns,
	}
	table_depth += 1

	for col in cfg.columns {
		im.TableSetupColumn(col.label, table_column_flags(col), col.width)
	}

	// Must come after the columns are set up and before the header row.
	freeze_rows: i32 = cfg.freeze_header && !cfg.no_headers ? 1 : 0
	if cfg.freeze_cols > 0 || freeze_rows > 0 {
		im.TableSetupScrollFreeze(i32(cfg.freeze_cols), freeze_rows)
	}
	if !cfg.no_headers {
		im.TableHeadersRow()
	}
	return true
}

@(private)
table_end :: proc(open: bool) {
	if open {
		table_depth -= 1
		im.EndTable()
	}
	im.PopStyleVar()
}

@(private)
table_column_flags :: proc(col: Table_Column) -> im.TableColumnFlags {
	flags: im.TableColumnFlags
	switch col.sizing {
	case .Stretch:
		flags += {.WidthStretch}
	case .Fixed:
		flags += {.WidthFixed}
	}
	if col.no_sort {flags += {.NoSort}}
	if col.no_resize {flags += {.NoResize}}
	if col.no_hide {flags += {.NoHide}}
	if col.no_reorder {flags += {.NoReorder}}
	if col.default_hide {flags += {.DefaultHide}}
	if col.default_sort {flags += {.DefaultSort}}
	return flags
}

// Starts a new row. `min_height` is the least height in pixels, padding included.
table_next_row :: proc(min_height: f32 = 0) {
	assert(table_depth > 0, "table_next_row must be inside a table")
	im.TableNextRow({}, min_height)
}

// Moves to the next cell of the row, wrapping to the next row after the last
// column. Returns false when the column is hidden or clipped, so its content can
// be skipped.
table_next_column :: proc() -> bool {
	assert(table_depth > 0, "table_next_column must be inside a table")
	return im.TableNextColumn()
}

// Index of the column the cursor is in, or -1 before the first table_next_column.
table_column_index :: proc() -> int {
	assert(table_depth > 0, "table_column_index must be inside a table")
	return int(im.TableGetColumnIndex())
}

// Text in the current cell, aligned by its column's `align`. Takes Odin's fmt
// verbs like text does. Other widgets in a cell are left aligned.
table_text :: proc(format: cstring, args: ..any) {
	assert(table_depth > 0, "table_text must be inside a table")
	level := &table_stack[table_depth - 1]

	align: Column_Align
	if col := int(im.TableGetColumnIndex()); col >= 0 && col < len(level.columns) {
		align = level.columns[col].align
	}

	str := text_format(format, ..args)
	if align != .Left {
		free := im.GetContentRegionAvail().x - im.CalcTextSize(str).x
		if free > 0 {
			im.SetCursorPosX(im.GetCursorPosX() + (align == .Right ? free : free / 2))
		}
	}
	im.TextUnformatted(str)
}

// The column the user sorted by, and whether it changed since the last call.
// Call it inside the table (the table needs `sortable`), then re-sort your data
// when `changed` is true. `ok` is false when no column is sorted.
//
//   if sort, changed, ok := ui.table_sort(); ok && changed {
//   	sort_users(sort.column, sort.ascending)
//   }
table_sort :: proc() -> (sort: Table_Sort, changed: bool, ok: bool) {
	assert(table_depth > 0, "table_sort must be inside a table")
	specs := im.TableGetSortSpecs()
	if specs == nil || specs.SpecsCount == 0 {
		return
	}
	first := specs.Specs
	sort = {int(first.ColumnIndex), first.SortDirection == .Ascending}
	changed = specs.SpecsDirty
	specs.SpecsDirty = false
	return sort, changed, true
}

// Every sort directive, most important first, for tables with `sort_multi`.
// Fills `buf` and returns the part used. `changed` is true when the sort changed
// since the last call.
table_sort_specs :: proc(buf: []Table_Sort) -> (sorts: []Table_Sort, changed: bool) {
	assert(table_depth > 0, "table_sort_specs must be inside a table")
	specs := im.TableGetSortSpecs()
	if specs == nil || specs.SpecsCount == 0 {
		return buf[:0], false
	}
	all := ([^]im.TableColumnSortSpecs)(specs.Specs)[:specs.SpecsCount]
	n := min(len(all), len(buf))
	for i in 0 ..< n {
		buf[i] = {int(all[i].ColumnIndex), all[i].SortDirection == .Ascending}
	}
	changed = specs.SpecsDirty
	specs.SpecsDirty = false
	return buf[:n], changed
}
