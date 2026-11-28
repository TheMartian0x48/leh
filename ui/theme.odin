package ui

import im "deps:odin-imgui"

// Colors of one role (primary, danger, ...): fill in its normal / hovered /
// pressed states, the text drawn on that fill, and the border. Soft, outline
// and text shapes also use `border` as their text color, so it needs to read
// well on the page background.
Intent :: struct {
	base, hovered, active, text, border: Color,
}

// Every color the widgets use, by role. Widgets never name a shade, so
// switching theme restyles all of them.
//
//   ui.theme_set(ui.THEME_LIGHT)
//   ui.text_colored(ui.theme().text_muted, "Hint")
Theme :: struct {
	dark:                                   bool, // picks ImGui's base style for colors not listed here
	background:                             Color, // window and page
	surface, surface_hover, surface_active: Color, // fields, popups, tooltips, unselected tabs
	text, text_muted, border:               Color,
	primary, secondary:                     Intent,
	danger, success, warning, info:         Intent,
}

THEME_DARK :: Theme {
	dark           = true,
	background     = {0, 0, 0, 1},
	surface        = GRAY_700,
	surface_hover  = GRAY_600,
	surface_active = GRAY_500,
	text           = GRAY_100,
	text_muted     = GRAY_300,
	border         = GRAY_300,
	primary        = {BLUE_500, BLUE_400, BLUE_600, WHITE, BLUE_300},
	secondary      = {GRAY_600, GRAY_500, GRAY_700, GRAY_100, GRAY_300},
	danger         = {RED_500, RED_400, RED_600, WHITE, RED_300},
	success        = {GREEN_500, GREEN_400, GREEN_600, WHITE, GREEN_300},
	warning        = {AMBER_500, AMBER_400, AMBER_600, WHITE, AMBER_300},
	info           = {BLUE_500, BLUE_400, BLUE_600, WHITE, BLUE_300},
}

THEME_LIGHT :: Theme {
	dark           = false,
	background     = {0.96, 0.96, 0.98, 1},
	surface        = WHITE,
	surface_hover  = {0.92, 0.93, 0.95, 1},
	surface_active = {0.86, 0.88, 0.92, 1},
	text           = {0.10, 0.11, 0.15, 1},
	text_muted     = {0.40, 0.43, 0.52, 1},
	border         = {0.76, 0.78, 0.84, 1},
	primary        = {BLUE_500, BLUE_400, BLUE_600, WHITE, BLUE_600},
	secondary      = {
		{0.91, 0.92, 0.95, 1},
		{0.86, 0.88, 0.92, 1},
		{0.80, 0.82, 0.88, 1},
		{0.10, 0.11, 0.15, 1},
		{0.40, 0.43, 0.52, 1},
	},
	danger         = {RED_500, RED_400, RED_600, WHITE, RED_600},
	success        = {GREEN_500, GREEN_400, GREEN_600, WHITE, GREEN_600},
	warning        = {AMBER_500, AMBER_400, AMBER_600, {0.16, 0.10, 0.00, 1}, AMBER_600},
	info           = {BLUE_500, BLUE_400, BLUE_600, WHITE, BLUE_600},
}

// 0xRRGGBB -> Color
hex :: proc "contextless" (v: u32, a: f32 = 1) -> Color {
	return {f32((v >> 16) & 0xFF) / 255, f32((v >> 8) & 0xFF) / 255, f32(v & 0xFF) / 255, a}
}

// Blends a toward b by t (0-1); keeps a's alpha.
mix :: proc "contextless" (a, b: Color, t: f32) -> Color {
	return {a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t, a.z + (b.z - a.z) * t, a.w}
}

// Builds an Intent from one base color: hover is lightened, active is darkened.
// `text` is drawn on the fill. `border` defaults to the base color (it is also
// the text color for soft/outline/text shapes, so it must read on the page).
make_intent :: proc "contextless" (base: u32, text: u32, border: Maybe(u32) = nil) -> Intent {
	b := hex(base)
	return Intent {
		base = b,
		hovered = mix(b, WHITE, 0.14),
		active = mix(b, BLACK, 0.16),
		text = hex(text),
		border = hex(border.? or_else base),
	}
}

// These are built with procs, so they are variables rather than constants.
//
//   ui.theme_set(ui.THEME_DRACULA)

THEME_DRACULA := Theme {
	dark           = true,
	background     = hex(0x282A36),
	surface        = hex(0x343746),
	surface_hover  = hex(0x44475A),
	surface_active = hex(0x565A75),
	text           = hex(0xF8F8F2),
	text_muted     = hex(0x8F9AC9),
	border         = hex(0x44475A),
	primary        = make_intent(0xBD93F9, 0x282A36),
	secondary      = make_intent(0xFF79C6, 0x282A36),
	danger         = make_intent(0xFF5555, 0x282A36),
	success        = make_intent(0x50FA7B, 0x282A36),
	warning        = make_intent(0xF1FA8C, 0x282A36),
	info           = make_intent(0x8BE9FD, 0x282A36),
}

THEME_NORD := Theme {
	dark           = true,
	background     = hex(0x2E3440),
	surface        = hex(0x3B4252),
	surface_hover  = hex(0x434C5E),
	surface_active = hex(0x4C566A),
	text           = hex(0xECEFF4),
	text_muted     = hex(0xA3ADBF),
	border         = hex(0x4C566A),
	primary        = make_intent(0x88C0D0, 0x2E3440),
	secondary      = make_intent(0x81A1C1, 0x2E3440),
	danger         = make_intent(0xBF616A, 0xECEFF4, 0xD08770),
	success        = make_intent(0xA3BE8C, 0x2E3440),
	warning        = make_intent(0xEBCB8B, 0x2E3440),
	info           = make_intent(0x5E81AC, 0xECEFF4, 0x81A1C1),
}

// Catppuccin Mocha
THEME_CATPPUCCIN := Theme {
	dark           = true,
	background     = hex(0x1E1E2E),
	surface        = hex(0x313244),
	surface_hover  = hex(0x45475A),
	surface_active = hex(0x585B70),
	text           = hex(0xCDD6F4),
	text_muted     = hex(0xA6ADC8),
	border         = hex(0x45475A),
	primary        = make_intent(0x89B4FA, 0x11111B),
	secondary      = make_intent(0xCBA6F7, 0x11111B),
	danger         = make_intent(0xF38BA8, 0x11111B),
	success        = make_intent(0xA6E3A1, 0x11111B),
	warning        = make_intent(0xF9E2AF, 0x11111B),
	info           = make_intent(0x89DCEB, 0x11111B),
}

THEME_TOKYO_NIGHT := Theme {
	dark           = true,
	background     = hex(0x1A1B26),
	surface        = hex(0x24283B),
	surface_hover  = hex(0x2F334D),
	surface_active = hex(0x3B4261),
	text           = hex(0xC0CAF5),
	text_muted     = hex(0x7982B8),
	border         = hex(0x3B4261),
	primary        = make_intent(0x7AA2F7, 0x1A1B26),
	secondary      = make_intent(0xBB9AF7, 0x1A1B26),
	danger         = make_intent(0xF7768E, 0x1A1B26),
	success        = make_intent(0x9ECE6A, 0x1A1B26),
	warning        = make_intent(0xE0AF68, 0x1A1B26),
	info           = make_intent(0x7DCFFF, 0x1A1B26),
}

THEME_GRUVBOX := Theme {
	dark           = true,
	background     = hex(0x282828),
	surface        = hex(0x3C3836),
	surface_hover  = hex(0x504945),
	surface_active = hex(0x665C54),
	text           = hex(0xEBDBB2),
	text_muted     = hex(0xA89984),
	border         = hex(0x504945),
	primary        = make_intent(0x83A598, 0x282828),
	secondary      = make_intent(0xD3869B, 0x282828),
	danger         = make_intent(0xFB4934, 0x282828),
	success        = make_intent(0xB8BB26, 0x282828),
	warning        = make_intent(0xFABD2F, 0x282828),
	info           = make_intent(0x8EC07C, 0x282828),
}

// Solarized Light
THEME_SOLARIZED_LIGHT := Theme {
	dark           = false,
	background     = hex(0xFDF6E3),
	surface        = hex(0xEEE8D5),
	surface_hover  = hex(0xE6DFC8),
	surface_active = hex(0xDDD6BE),
	text           = hex(0x073642),
	text_muted     = hex(0x657B83),
	border         = hex(0xD3CBB1),
	primary        = make_intent(0x268BD2, 0xFDF6E3),
	secondary      = make_intent(0x6C71C4, 0xFDF6E3),
	danger         = make_intent(0xDC322F, 0xFDF6E3),
	success        = make_intent(0x859900, 0xFDF6E3),
	warning        = make_intent(0xB58900, 0xFDF6E3),
	info           = make_intent(0x2AA198, 0xFDF6E3),
}

@(private)
current_theme := THEME_DARK

// The theme widgets draw with. Read it each frame, don't keep a copy.
theme :: proc() -> ^Theme {
	return &current_theme
}

// Switches theme; takes effect on the next widget drawn. Safe to call before
// ImGui starts: ImGui's own colors are then set by theme_apply, which the
// example shell calls once its context exists.
theme_set :: proc(t: Theme) {
	current_theme = t
	if im.GetCurrentContext() != nil {
		theme_apply()
	}
}

// Restyles ImGui's own colors from the current theme. Call once after creating
// the ImGui context (theme_set does it for later changes).
theme_init :: proc() {
	theme_apply()
}

// Colors a checked checkbox / selected radio: one flat fill in every state.
@(private)
control_on :: proc() -> Intent {
	p := current_theme.primary
	return {p.base, p.base, p.base, p.text, p.border}
}

// Colors of an unchecked checkbox / unselected radio.
@(private)
control_off :: proc() -> Intent {
	t := &current_theme
	return {t.surface, t.surface_hover, t.surface_active, t.text, t.border}
}

// Sets the ImGui style colors that widgets here don't push themselves: window
// and popup backgrounds, default text, scrollbars, tables, tree headers.
@(private)
theme_apply :: proc() {
	t := &current_theme
	if t.dark {
		im.StyleColorsDark()
	} else {
		im.StyleColorsLight()
	}

	c := &im.GetStyle().Colors
	set :: proc(c: ^[im.Col.COUNT]im.Vec4, col: im.Col, v: Color) {
		c[int(col)] = v
	}

	set(c, .Text, t.text)
	set(c, .TextDisabled, t.text_muted)
	set(c, .WindowBg, t.background)
	set(c, .ChildBg, TRANSPARENT)
	set(c, .PopupBg, t.surface)
	set(c, .Border, t.border)
	set(c, .FrameBg, t.surface)
	set(c, .FrameBgHovered, t.surface_hover)
	set(c, .FrameBgActive, t.surface)
	set(c, .CheckMark, t.primary.text)

	set(c, .Button, t.secondary.base)
	set(c, .ButtonHovered, t.secondary.hovered)
	set(c, .ButtonActive, t.secondary.active)

	set(c, .Header, t.primary.base)
	set(c, .HeaderHovered, t.surface_hover)
	set(c, .HeaderActive, t.surface_active)

	set(c, .ScrollbarBg, TRANSPARENT)
	set(c, .ScrollbarGrab, t.surface_active)
	set(c, .ScrollbarGrabHovered, t.text_muted)
	set(c, .ScrollbarGrabActive, t.text_muted)

	set(c, .Separator, t.border)
	set(c, .SliderGrab, t.primary.base)
	set(c, .SliderGrabActive, t.primary.active)

	set(c, .TableHeaderBg, t.surface_hover)
	set(c, .TableBorderStrong, t.border)
	set(c, .TableBorderLight, t.border)
	set(c, .TableRowBg, TRANSPARENT)
	set(c, .TableRowBgAlt, with_alpha(t.surface, 0.5))

	set(c, .TextSelectedBg, with_alpha(t.primary.base, 0.35))
	set(c, .TextLink, t.primary.border)
	set(c, .NavCursor, t.primary.border)
}
