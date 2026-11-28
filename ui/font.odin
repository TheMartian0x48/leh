package ui

import "core:os"
import "core:path/filepath"
import "core:strings"

import im "deps:odin-imgui"

// Font settings. The zero value is the system UI font at 16 px with icons, so
// font_load({}) and font_load({size = 18}) both work.
Font_Config :: struct {
	name:      string, // shown in font_settings; "" = the file name, or "Built-in"
	path:      string, // .ttf/.ttc/.otf file; "" = the system UI font (DEFAULT_FONT_PATH)
	size:      f32, // pixels; 0 = 16
	builtin:   bool, // use ImGui's built-in font instead of a file
	no_icons:  bool, // skip the embedded Phosphor icon font

	// Extra vertical glyph nudge in pixels at the default size (positive =
	// down), added to the offsets tuned for the system font and Phosphor. Fonts
	// put the baseline at different heights, which makes text look low (or
	// high) in buttons; use these if labels or icons look off-centre.
	offset_y:      f32,
	icon_offset_y: f32,
}

// A font that font_load has added, in load order. The first one is the default.
@(private)
Font_Entry :: struct {
	name: cstring,
	font: ^im.Font,
}

@(private)
fonts: [dynamic]Font_Entry

@(private)
font_current: int // index into fonts of the font in use

@(private)
font_base_size: f32 // size of the first font; what font_settings resets to

// Embedded so icons work whatever the working directory is.
@(private)
PHOSPHOR := #load("fonts/Phosphor.ttf")

// System UI font; when it is missing ImGui's built-in font is used instead.
when ODIN_OS == .Darwin {
	DEFAULT_FONT_PATH :: "/System/Library/Fonts/SFNS.ttf"
} else when ODIN_OS == .Windows {
	DEFAULT_FONT_PATH :: "C:/Windows/Fonts/segoeui.ttf"
} else {
	DEFAULT_FONT_PATH :: "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
}

@(private)
FONT_SIZE :: 16.0

// Tuned for SF + Phosphor at 16px: lowercase text sits ~1.5px low in the line
// box and Phosphor icons ~1.5px high.
@(private)
FONT_TEXT_OFFSET_Y :: -1.0
@(private)
FONT_ICON_OFFSET_Y :: 1.0

// Loads a font, then merges the icon font into it so icons can be used inside
// any label (see icons.odin). Falls back to ImGui's built-in font when the file
// doesn't exist, so a bad path never crashes startup. Call after CreateContext
// and before the backend is initialised.
//
// Can be called several times: the first font is the default, the others are
// there for font_use and the picker in font_settings.
//
//   ui.font_load()
//   ui.font_load({name = "Mono", path = "/System/Library/Fonts/Menlo.ttc"})
font_load :: proc(cfg: Font_Config = {}) {
	atlas := im.GetIO().Fonts
	defer free_all(context.temp_allocator)

	size := cfg.size > 0 ? cfg.size : FONT_SIZE
	path := cfg.path != "" ? cfg.path : DEFAULT_FONT_PATH

	text := font_source(FONT_TEXT_OFFSET_Y + cfg.offset_y)
	font: ^im.Font
	if !cfg.builtin {
		font = font_add(atlas, path, size, &text)
	}
	name := cfg.name != "" ? cfg.name : (font != nil ? filepath.stem(path) : "Built-in")
	if font == nil {
		font = im.FontAtlas_AddFontDefault(atlas)
	}

	if !cfg.no_icons {
		// Merge into the font added above. Icons are fixed-width so they line up.
		// The atlas must not free the embedded data.
		icons := font_source(FONT_ICON_OFFSET_Y + cfg.icon_offset_y)
		icons.MergeMode = true
		icons.FontDataOwnedByAtlas = false
		icons.GlyphMinAdvanceX = size
		im.FontAtlas_AddFontFromMemoryTTF(atlas, raw_data(PHOSPHOR), i32(len(PHOSPHOR)), size, &icons)
	}

	if len(fonts) == 0 {
		font_base_size = size
	}
	append(&fonts, Font_Entry{strings.clone_to_cstring(name), font})
}

// Number of fonts loaded with font_load.
font_count :: proc() -> int {
	return len(fonts)
}

// Index (in load order) of the font in use.
font_index :: proc() -> int {
	return font_current
}

// Makes the font loaded `index`-th the default one, from the next frame on.
font_use :: proc(index: int) {
	assert(index >= 0 && index < len(fonts), "font_use: no such font")
	font_current = index
	im.GetIO().FontDefault = fonts[index].font
}

// Odin zero-inits, so the C++ constructor defaults must be set by hand.
@(private)
font_source :: proc(offset_y: f32) -> im.FontConfig {
	return {
		RasterizerMultiply = 1,
		RasterizerDensity  = 1,
		ExtraSizeScale     = 1,
		GlyphMaxAdvanceX   = max(f32),
		GlyphOffset        = {0, offset_y},
	}
}

@(private)
font_add :: proc(atlas: ^im.FontAtlas, path: string, size: f32, font_cfg: ^im.FontConfig) -> ^im.Font {
	if path == "" || !os.exists(path) {
		return nil
	}
	cpath := strings.clone_to_cstring(path, context.temp_allocator)
	return im.FontAtlas_AddFontFromFileTTF(atlas, cpath, size, font_cfg)
}


// Everything that can be tweaked per font_settings. Unset fields are the zero
// value (fills the available width).
//
//   ui.font_settings({width = 280})
Font_Settings_Config :: struct {
	width: f32, // 0 = fill the available width
	id:    int, // tells apart several font_settings
}

// Controls for the text font: which font, its base size, the app-wide scale and
// the display (DPI) scale. The text is drawn at base size x scale x DPI scale.
// The picker shows only when more than one font is loaded.
//
//   ui.font_settings()
font_settings :: proc(cfg: Font_Settings_Config = {}) {
	id_scope(cfg.id)

	style := im.GetStyle()

	if len(fonts) > 1 {
		options := make([]Select_Option(int), len(fonts), context.temp_allocator)
		for f, i in fonts {
			options[i] = {f.name, i, false}
		}
		picked: Maybe(int) = font_current
		if select("Font", &picked, options, {width = cfg.width}) {
			if i, ok := picked.?; ok {
				font_use(i)
			}
		}
	}

	if field({label = "Size", help = "Base size before any scale.", width = cfg.width}) {
		slider(&style.FontSizeBase, 8, 48, {clamp = true, format = "%.0f px"})
	}
	if field({label = "Scale", help = "Whole-app text scale.", width = cfg.width}) {
		slider(&style.FontScaleMain, 0.5, 3, {clamp = true, format = "%.2fx"})
	}
	if field({label = "DPI scale", help = "From the monitor's content scale.", width = cfg.width}) {
		slider(&style.FontScaleDpi, 0.5, 4, {clamp = true, format = "%.2fx"})
	}

	text_colored(theme().text_muted, "Drawn at %.1f px", im.GetFontSize())
	if button("Reset", {kind = .Secondary, shape = .Soft}) {
		style.FontSizeBase = font_base_size
		style.FontScaleMain = 1
		style.FontScaleDpi = 1
	}
}
