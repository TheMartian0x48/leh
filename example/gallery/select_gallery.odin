package gallery

import "core:fmt"

import "leh:ui"

Fruit :: enum {
	Apple,
	Banana,
	Cherry,
	Date,
}

FRUITS := []ui.Select_Option(Fruit) {
	{label = "Apple", value = .Apple},
	{label = "Banana", value = .Banana, disabled = true},
	{label = "Cherry", value = .Cherry},
	{label = "Date", value = .Date},
}

COUNTRIES := []ui.Select_Option(int) {
	{"Argentina", 1, false},
	{"Australia", 2, false},
	{"Austria", 3, false},
	{"Belgium", 4, false},
	{"Brazil", 5, false},
	{"Canada", 6, false},
	{"Chile", 7, false},
	{"China", 8, false},
	{"Denmark", 9, false},
	{"Egypt", 10, true},
	{"Finland", 11, false},
	{"France", 12, false},
	{"Germany", 13, false},
	{"Greece", 14, false},
	{"India", 15, false},
	{"Ireland", 16, false},
	{"Italy", 17, false},
	{"Japan", 18, false},
	{"Kenya", 19, false},
	{"Mexico", 20, false},
	{"Netherlands", 21, false},
	{"Norway", 22, false},
	{"Peru", 23, false},
	{"Poland", 24, false},
	{"Portugal", 25, false},
	{"Spain", 26, false},
	{"Sweden", 27, false},
	{"Switzerland", 28, false},
	{"Turkey", 29, false},
	{"Vietnam", 30, false},
}

// Plain, searchable, clearable, disabled and sized selects. Values are static
// so selections survive between frames.
select_gallery :: proc() {
	@(static) plain: Maybe(Fruit)
	@(static) searchable: Maybe(Fruit)
	@(static) country: Maybe(int)
	@(static) clearable: Maybe(Fruit) = Fruit.Cherry
	@(static) disabled: Maybe(Fruit) = Fruit.Apple
	@(static) radii: [len(ui.Radius)]Maybe(Fruit)
	@(static) sizes: [len(ui.Size)]Maybe(Fruit)

	ui.separator_text("Plain")
	ui.text_colored(ui.theme().text_muted, "{placeholder = \"Pick a fruit\"}")
	ui.select("Fruit", &plain, FRUITS, {placeholder = "Pick a fruit"})

	ui.separator_text("Searchable")
	ui.text_colored(ui.theme().text_muted, "{searchable = true}")
	ui.select(
		"Fruit",
		&searchable,
		FRUITS,
		{placeholder = "Pick a fruit", searchable = true, id = 1},
	)

	ui.separator_text("Long list")
	ui.text_colored(ui.theme().text_muted, "{searchable = true, clearable = true}  30 int-backed options")
	ui.select(
		"Country",
		&country,
		COUNTRIES,
		{placeholder = "Pick a country", searchable = true, clearable = true},
	)
	if c, ok := country.?; ok {
		ui.text_colored(ui.theme().text_muted, "value = %d", c)
	}

	ui.separator_text("Clearable")
	ui.text_colored(ui.theme().text_muted, "{clearable = true}")
	ui.select(
		"Fruit",
		&clearable,
		FRUITS,
		{placeholder = "Pick a fruit", clearable = true, id = 2},
	)

	ui.separator_text("Size")
	for size in ui.Size {
		ui.text_colored(ui.theme().text_muted, "{{size = .%v, width = 220}}", size)
		ui.select(
			"",
			&sizes[size],
			FRUITS,
			{placeholder = "Pick", size = size, width = 220, id = 10 + int(size)},
		)
	}

	ui.separator_text("Radius")
	for radius in ui.Radius {
		ui.text_colored(ui.theme().text_muted, "{{radius = .%v, width = 220}}", radius)
		ui.select(
			"",
			&radii[radius],
			FRUITS,
			{placeholder = "Pick", radius = radius, width = 220, id = 20 + int(radius)},
		)
	}

	ui.separator_text("Disabled")
	ui.text_colored(ui.theme().text_muted, "{disabled = true}")
	ui.select("Fruit", &disabled, FRUITS, {disabled = true, id = 3})
}
