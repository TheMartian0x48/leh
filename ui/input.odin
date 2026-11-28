package ui

import "base:intrinsics"
import "base:runtime"
import "core:fmt"

import im "deps:odin-imgui"

// INFO: start: text_buffer

// Growable text storage for the input widgets. ImGui edits a byte buffer in
// place; this one grows through ImGui's resize callback, so you never pick a
// size. The zero value is an empty buffer.
//
//   name: ui.Text_Buffer
//   ui.input_text(&name)
//   fmt.println(ui.buffer_value(&name))
Text_Buffer :: struct {
	buf: [dynamic]u8, // NUL-terminated, may have spare capacity after the text
}

TEXT_BUFFER_INITIAL :: 64

// Current text. Valid until the next edit; clone it to keep it.
buffer_value :: proc(t: ^Text_Buffer) -> string {
	if len(t.buf) == 0 {
		return ""
	}
	return string(cstring(raw_data(t.buf)))
}

// Replaces the text.
buffer_set :: proc(t: ^Text_Buffer, s: string) {
	buffer_ensure(t, len(s) + 1)
	for i in 0 ..< len(t.buf) {
		t.buf[i] = 0
	}
	copy(t.buf[:], s)
}

buffer_clear :: proc(t: ^Text_Buffer) {
	buffer_set(t, "")
}

buffer_destroy :: proc(t: ^Text_Buffer) {
	delete(t.buf)
	t^ = {}
}

@(private)
buffer_ensure :: proc(t: ^Text_Buffer, n := TEXT_BUFFER_INITIAL) {
	if len(t.buf) < n {
		resize(&t.buf, n) // new bytes are zeroed
	}
}

@(private)
buffer_resize_callback :: proc "c" (data: ^im.InputTextCallbackData) -> i32 {
	context = runtime.default_context()
	if .CallbackResize in data.EventFlag {
		t := (^Text_Buffer)(data.UserData)
		resize(&t.buf, int(data.BufSize))
		data.Buf = cstring(raw_data(t.buf))
	}
	return 0
}

// INFO: end: text_buffer

// INFO: start: input_text

Input_Text_Config :: struct {
	placeholder: cstring, // shown while empty
	password:    bool, // shows dots instead of the text
	read_only:   bool, // can be selected and copied, not edited
}

// Single-line text editor. Put it inside a ui.field. Returns true whenever the
// text changes.
input_text :: proc(t: ^Text_Buffer, cfg: Input_Text_Config = {}) -> bool {
	buffer_ensure(t)
	im.PushIDPtr(t)
	defer im.PopID()

	flags: im.InputTextFlags = {.CallbackResize}
	if cfg.password {
		flags += {.Password}
	}
	if cfg.read_only {
		flags += {.ReadOnly}
	}

	field_width()
	changed := im.InputTextWithHint(
		"##input",
		cfg.placeholder,
		cstring(raw_data(t.buf)),
		uint(len(t.buf)),
		flags,
		buffer_resize_callback,
		t,
	)
	field_capture()
	return changed
}

// INFO: end: input_text

// INFO: start: input_area

Input_Area_Config :: struct {
	rows:      int, // visible lines; 0 = 4
	wrap:      bool, // wrap long lines instead of scrolling sideways
	read_only: bool,
}

// Multi-line text editor. Put it inside a ui.field. Returns true whenever the
// text changes.
input_area :: proc(t: ^Text_Buffer, cfg: Input_Area_Config = {}) -> bool {
	buffer_ensure(t)
	im.PushIDPtr(t)
	defer im.PopID()

	flags: im.InputTextFlags = {.CallbackResize}
	if cfg.wrap {
		flags += {.WordWrap}
	}
	if cfg.read_only {
		flags += {.ReadOnly}
	}

	rows := cfg.rows > 0 ? cfg.rows : 4
	pad := field_pad_y()
	width := field_width_or(-1)
	size := im.Vec2{width, f32(rows) * im.GetTextLineHeight() + 2 * pad}

	changed := im.InputTextMultiline(
		"##input",
		cstring(raw_data(t.buf)),
		uint(len(t.buf)),
		size,
		flags,
		buffer_resize_callback,
		t,
	)
	field_capture(multiline = true)
	return changed
}


// INFO: end: input_area

// INFO: start: input_search

// Text input with a magnifier on the left and a clear button on the right
// that appears once there is text. Draws its own field; label, help, error,
// size, radius, width, disabled and id come from `cfg` (prefix is overridden).
// Returns true whenever the text changes.
//
//   ui.input_search(&query, {label = "Find"})
input_search :: proc(
	t: ^Text_Buffer,
	cfg: Field_Config = {},
	placeholder: cstring = "Search",
) -> (
	changed: bool,
) {
	height := field_height(cfg.size)
	c := cfg
	c.prefix = ICON_MAGNIFYING_GLASS
	total := cfg.width > 0 ? cfg.width : im.GetContentRegionAvail().x
	c.width = total - height - im.GetStyle().ItemSpacing.x

	if field(c) {
		changed = input_text(t, {placeholder = placeholder})
		im.SameLine()
		if clear_button(height, cfg.radius, buffer_value(t) == "") {
			buffer_clear(t)
			changed = true
		}
	}
	return
}

// INFO: end: input_search

// INFO: start: input_password

Input_Password_Config :: struct {
	placeholder: cstring, // shown while empty
	reveal:      bool, // show the text instead of dots
}

// Single-line editor for secrets: dots instead of the text, and no clipboard
// cut or copy. Put it inside a ui.field. Returns true whenever the text changes.
//
//   if ui.field({label = "Password", prefix = ui.ICON_LOCK_SIMPLE}) {
//       ui.input_password(&password, {placeholder = "Password"})
//   }
input_password :: proc(t: ^Text_Buffer, cfg: Input_Password_Config = {}) -> bool {
	buffer_ensure(t)
	im.PushIDPtr(t)
	defer im.PopID()

	flags: im.InputTextFlags = {.CallbackResize}
	if !cfg.reveal {
		flags += {.Password}
	}

	field_width()
	changed := im.InputTextWithHint(
		"##input",
		cfg.placeholder,
		cstring(raw_data(t.buf)),
		uint(len(t.buf)),
		flags,
		buffer_resize_callback,
		t,
	)
	field_capture()
	return changed
}


// INFO: end: input_password

// INFO: start: input_number

Input_Number_Config :: struct {
	step:      f64, // size of the +/- buttons; 0 = no buttons
	fast_step: f64, // step while Ctrl is held; 0 = none
	hex:       bool, // integers only: show and edit in hexadecimal
	read_only: bool,
	format:    cstring, // printf style, e.g. "%.2f"; nil = the type's default
}

// Number editor for any integer or float type. Put it inside a ui.field to get
// a label, prefix / suffix and focus ring. Returns true whenever the value changes.
//
//   if ui.field({label = "Count", suffix = "px"}) {
//   	ui.input_number(&count, {step = 1})
//   }
input_number :: proc(
	v: ^$T,
	cfg: Input_Number_Config = {},
) -> bool where intrinsics.type_is_integer(T) ||
	intrinsics.type_is_float(T) {
	im.PushIDPtr(v)
	defer im.PopID()

	format := cfg.format
	when intrinsics.type_is_integer(T) {
		if format == nil {
			format = int_format(T, cfg.hex)
		}
	}

	// ImGui reads the steps as `T`.
	step, step_fast: T
	p_step, p_step_fast: rawptr
	if cfg.step != 0 {
		step = T(cfg.step)
		p_step = &step
	}
	if cfg.fast_step != 0 {
		step_fast = T(cfg.fast_step)
		p_step_fast = &step_fast
	}

	flags: im.InputTextFlags
	if cfg.hex {
		flags += {.CharsHexadecimal}
	}
	if cfg.read_only {
		flags += {.ReadOnly}
	}

	field_width()
	changed := im.InputScalar("##input", number_data_type(T), v, p_step, p_step_fast, format, flags)
	field_capture()
	return changed
}

// INFO: end: input_number

// INFO: start: slider

Slider_Config :: struct {
	kind:        Kind, // colors the grab
	clamp:       bool, // typed values (Ctrl+Click) are clamped to the range too
	logarithmic: bool, // slides on a log scale
	no_input:    bool, // can't be typed into
	format:      cstring, // printf style, e.g. "%.2f"; nil = the type's default
}

// Drag handle over the range lo..hi (lo may be greater than hi to reverse it).
// Put it inside a ui.field to get a label, prefix / suffix and focus ring.
// Returns true whenever the value changes.
//
//   if ui.field({label = "Volume"}) {
//   	ui.slider(&volume, 0, 100, {clamp = true})
//   }
slider :: proc(
	v: ^$T,
	lo, hi: T,
	cfg: Slider_Config = {},
) -> bool where intrinsics.type_is_integer(T) ||
	intrinsics.type_is_float(T) {
	im.PushIDPtr(v)
	defer im.PopID()

	lo, hi := lo, hi
	slider_check_range(lo, hi)
	format := slider_format(T, cfg)

	slider_push_colors(cfg.kind)
	defer im.PopStyleColor(2)

	field_width()
	changed := im.SliderScalar("##input", number_data_type(T), v, &lo, &hi, format, slider_flags(cfg))
	field_capture()
	return changed
}

// Same as slider, standing up: low at the bottom. `dims` is its size in pixels.
slider_vertical :: proc(
	v: ^$T,
	dims: Vec2,
	lo, hi: T,
	cfg: Slider_Config = {},
) -> bool where intrinsics.type_is_integer(T) ||
	intrinsics.type_is_float(T) {
	im.PushIDPtr(v)
	defer im.PopID()

	lo, hi := lo, hi
	slider_check_range(lo, hi)
	format := slider_format(T, cfg)

	slider_push_colors(cfg.kind)
	defer im.PopStyleColor(2)

	return im.VSliderScalar("##input", dims, number_data_type(T), v, &lo, &hi, format, slider_flags(cfg))
}

@(private)
slider_flags :: proc(cfg: Slider_Config) -> im.SliderFlags {
	flags: im.SliderFlags
	if cfg.clamp {
		flags += {.ClampOnInput}
	}
	if cfg.logarithmic {
		flags += {.Logarithmic}
	}
	if cfg.no_input {
		flags += {.NoInput}
	}
	return flags
}

@(private)
slider_format :: proc($T: typeid, cfg: Slider_Config) -> cstring {
	when intrinsics.type_is_integer(T) {
		if cfg.format == nil {
			return int_format(T, false)
		}
	}
	return cfg.format
}

// Pushes the grab colors of `kind` (2 entries; the caller pops them).
@(private)
slider_push_colors :: proc(kind: Kind) {
	c := intent(kind)
	im.PushStyleColorImVec4(.SliderGrab, c.base)
	im.PushStyleColorImVec4(.SliderGrabActive, c.active)
}

// ImGui only accepts integer bounds within half of the type's range (it needs
// room to interpolate), so anything outside would panic inside it.
@(private)
slider_check_range :: proc(lo, hi: $T) {
	when intrinsics.type_is_integer(T) {
		limit_lo, limit_hi := min(T) / 2, max(T) / 2
		fmt.assertf(
			lo >= limit_lo && lo <= limit_hi && hi >= limit_lo && hi <= limit_hi,
			"slider: range %v..%v is outside the %v limit [%v, %v]",
			lo,
			hi,
			typeid_of(T),
			limit_lo,
			limit_hi,
		)
	}
}

// INFO: end: slider

// printf format for an integer type. ImGui passes the value as its full width,
// so 64-bit types need the `ll` length or only the low 32 bits get printed.
@(private)
int_format :: proc($T: typeid, hex: bool) -> cstring {
	when size_of(T) == 8 {
		if hex {return "%08llX"}
		return intrinsics.type_is_unsigned(T) ? "%llu" : "%lld"
	} else {
		if hex {return "%08X"}
		return intrinsics.type_is_unsigned(T) ? "%u" : "%d"
	}
}

@(private)
number_data_type :: proc($T: typeid) -> im.DataType {
	when intrinsics.type_is_float(T) {
		return size_of(T) == 4 ? .Float : .Double
	} else {
		signed := !intrinsics.type_is_unsigned(T)
		switch size_of(T) {
		case 1:
			return signed ? .S8 : .U8
		case 2:
			return signed ? .S16 : .U16
		case 4:
			return signed ? .S32 : .U32
		}
		return signed ? .S64 : .U64
	}
}
