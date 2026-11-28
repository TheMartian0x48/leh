package gallery

import "core:fmt"

import "leh:ui"

// Text, text area, number and search inputs in the states a form needs.
// Buffers are static so edits survive between frames.
input_gallery :: proc() {
	@(static) plain, with_icon, password, invalid, help, disabled, read_only, area, query, secret: ui.Text_Buffer
	@(static) small, large: ui.Text_Buffer
	@(static) count: int = 3
	@(static) ratio: f32 = 0.5
	@(static) weight: f64 = 72.5
	@(static) clamped: int = 5
	@(static) ready: bool

	if !ready {
		ui.buffer_set(&read_only, "Read only text")
		ui.buffer_set(&disabled, "Disabled text")
		ui.buffer_set(&invalid, "nope")
		ready = true
	}

	input_number_demo()
	input_slider_demo()

	if ui.tree_node("Password", false) {
		@(static) reveal: bool
		if ui.field({label = "Password", prefix = ui.ICON_LOCK_SIMPLE, width = 320, id = 41}) {
			ui.input_password(&secret, {placeholder = "Password", reveal = reveal})
		}
		ui.checkbox("Show password", &reveal, {id = 42})
	}

	ui.separator_text("Text")
	ui.text_colored(ui.theme().text_muted, "{label = \"Name\"}")
	if ui.field({label = "Name"}) {
		ui.input_text(&plain, {placeholder = "Your name"})
	}

	ui.text_colored(ui.theme().text_muted, "{prefix = ICON_ENVELOPE}")
	if ui.field({label = "Email", prefix = ui.ICON_ENVELOPE}) {
		ui.input_text(&with_icon, {placeholder = "you@example.com"})
	}

	ui.text_colored(ui.theme().text_muted, "{help = \"...\"}")
	if ui.field({label = "Username", help = "Letters and digits only.", id = 1}) {
		ui.input_text(&help, {placeholder = "ada"})
	}

	ui.text_colored(ui.theme().text_muted, "{error = \"...\"}")
	if ui.field({label = "Email", error = "Enter a valid email address.", id = 2}) {
		ui.input_text(&invalid)
	}

	ui.text_colored(ui.theme().text_muted, "{password}")
	if ui.field({label = "Password", id = 3}) {
		ui.input_text(&password, {placeholder = "Password", password = true})
	}

	ui.text_colored(ui.theme().text_muted, "{read_only}")
	if ui.field({label = "Read only", id = 4}) {
		ui.input_text(&read_only, {read_only = true})
	}

	ui.text_colored(ui.theme().text_muted, "{disabled = true}")
	if ui.field({label = "Disabled", disabled = true, id = 5}) {
		ui.input_text(&disabled)
	}

	ui.separator_text("Size and radius")
	for size in ui.Size {
		ui.text_colored(ui.theme().text_muted, "{{size = .%v, width = 240}}", size)
		buf := size == .Small ? &small : &large
		if ui.field({size = size, width = 240, id = 10 + int(size)}) {
			ui.input_text(buf, {placeholder = fmt.ctprintf("%v", size)})
		}
	}
	for radius in ui.Radius {
		ui.text_colored(
			ui.theme().text_muted,
			"{{radius = .%v, width = 240}}", radius,
		)
		if ui.field({radius = radius, width = 240, id = 20 + int(radius)}) {
			ui.input_text(&small, {placeholder = fmt.ctprintf("%v", radius)})
		}
	}

	ui.separator_text("Text area")
	ui.text_colored(ui.theme().text_muted, "{rows = 4, wrap = true}")
	if ui.field({label = "Notes", help = "Wraps long lines.", id = 6}) {
		ui.input_area(&area, {rows = 4, wrap = true})
	}


	ui.separator_text("Search")
	ui.text_colored(ui.theme().text_muted, "input_search()")
	ui.input_search(&query, {label = "Find", width = 320, id = 40})
}


input_number_demo :: proc() {
	if ui.tree_node("Integer", false) {
		if ui.field({label = " i8"}) {
			@(static) v_i8: i8 = 4
			old := v_i8
			if ui.input_number(&v_i8, {step = 1, fast_step = 5}) {
				fmt.printfln("i8 changed from %d to %d", old, v_i8)
			}
		}
		if ui.field({label = "i16"}) {
			@(static) v_i16: i16 = 4
			old := v_i16
			if ui.input_number(&v_i16, {step = 1, fast_step = 5}) {
				fmt.printfln("i16 changed from %d to %d", old, v_i16)
			}
		}
		if ui.field({label = "i32"}) {
			@(static) v_i32: i32 = 4
			old := v_i32
			if ui.input_number(&v_i32, {step = 1, fast_step = 5}) {
				fmt.printfln("i32 changed from %d to %d", old, v_i32)
			}
		}
		if ui.field({label = "i64"}) {
			@(static) v_i64: i64 = 4
			old := v_i64
			if ui.input_number(&v_i64, {step = 1, fast_step = 5}) {
				fmt.printfln("i64 changed from %d to %d", old, v_i64)
			}
		}

		if ui.field({label = " u8"}) {
			@(static) v_u8: u8 = 4
			old := v_u8
			if ui.input_number(&v_u8, {step = 1, fast_step = 5}) {
				fmt.printfln("u8 changed from %d to %d", old, v_u8)
			}
		}
		if ui.field({label = "u16"}) {
			@(static) v_u16: u16 = 4
			old := v_u16
			if ui.input_number(&v_u16, {step = 1, fast_step = 5}) {
				fmt.printfln("u16 changed from %d to %d", old, v_u16)
			}
		}
		if ui.field({label = "u32"}) {
			@(static) v_u32: u32 = 4
			old := v_u32
			if ui.input_number(&v_u32, {step = 1, fast_step = 5}) {
				fmt.printfln("u32 changed from %d to %d", old, v_u32)
			}
		}
		if ui.field({label = "u64"}) {
			@(static) v_u64: u64 = 4
			old := v_u64
			if ui.input_number(&v_u64, {step = 1, fast_step = 5}) {
				fmt.printfln("u64 changed from %d to %d", old, v_u64)
			}
		}
	}

	if ui.tree_node("Float", false) {
		if ui.field({label = "f32"}) {
			@(static) v_f32: f32 = 4.231
			old := v_f32
			if ui.input_number(&v_f32, {step = 1, fast_step = 5}) {
				fmt.printfln("f32 changed from %v to %v", old, v_f32)
			}
		}
		if ui.field({label = "f64"}) {
			@(static) v_f64: f64 = 4.321
			old := v_f64
			if ui.input_number(&v_f64, {step = 1, fast_step = 5}) {
				fmt.printfln("f64 changed from %v to %v", old, v_f64)
			}
		}
	}

}


input_slider_demo :: proc() {
	if ui.tree_node("Slider Integer", false) {
		// Bounds are half the type's range, the most ImGui allows.
		if ui.field({label = "slider_i8"}) {
			@(static) slider_i8: i8 = 4
			old := slider_i8
			if ui.slider(&slider_i8, -64, 63) {
				fmt.printfln("i8 changed from %d to %d", old, slider_i8)
			}
		}
		if ui.field({label = "slider_i16"}) {
			@(static) slider_i16: i16 = 4
			old := slider_i16
			if ui.slider(&slider_i16, -16384, 16383) {
				fmt.printfln("i16 changed from %d to %d", old, slider_i16)
			}
		}
		if ui.field({label = "slider_i32"}) {
			@(static) slider_i32: i32 = 4
			old := slider_i32
			if ui.slider(&slider_i32, -1073741824, 1073741823) {
				fmt.printfln("i32 changed from %d to %d", old, slider_i32)
			}
		}
		if ui.field({label = "slider_i64"}) {
			@(static) slider_i64: i64 = 4
			old := slider_i64
			if ui.slider(&slider_i64, -4611686018427387904, 4611686018427387903) {
				fmt.printfln("i64 changed from %d to %d", old, slider_i64)
			}
		}

		if ui.field({label = "slider_u8"}) {
			@(static) slider_u8: u8 = 4
			old := slider_u8
			if ui.slider(&slider_u8, 0, 127) {
				fmt.printfln("u8 changed from %d to %d", old, slider_u8)
			}
		}
		if ui.field({label = "slider_u16"}) {
			@(static) slider_u16: u16 = 4
			old := slider_u16
			if ui.slider(&slider_u16, 0, 32767) {
				fmt.printfln("u16 changed from %d to %d", old, slider_u16)
			}
		}
		if ui.field({label = "slider_u32"}) {
			@(static) slider_u32: u32 = 4
			old := slider_u32
			if ui.slider(&slider_u32, 0, 2147483647) {
				fmt.printfln("u32 changed from %d to %d", old, slider_u32)
			}
		}
		if ui.field({label = "slider_u64"}) {
			@(static) slider_u64: u64 = 4
			old := slider_u64
			if ui.slider(&slider_u64, 0, 9223372036854775807) {
				fmt.printfln("u64 changed from %d to %d", old, slider_u64)
			}
		}
	}

	if ui.tree_node("Slider kind", false) {
		for kind in ui.Kind {
			if ui.field({label = fmt.ctprintf("%v", kind), id = 60 + int(kind)}) {
				@(static) values: [len(ui.Kind)]f32 = {25, 50, 75, 40, 60, 90}
				ui.slider(&values[kind], 0, 100)
			}
		}
	}

	if ui.tree_node("Slider Float", false) {
		if ui.field({label = "Slider f32"}) {
			@(static) slider_f32: f32 = 4.231
			old := slider_f32
			if ui.slider(&slider_f32, 0, 1000, {clamp = true}) {
				fmt.printfln("f32 changed from %v to %v", old, slider_f32)
			}
		}
		if ui.field({label = "Slider Reverse f32"}) {
			@(static) slider_f32: f32 = 4.231
			old := slider_f32
			if ui.slider(&slider_f32, 1000, 0, {clamp = true}) {
				fmt.printfln("f32 changed from %v to %v", old, slider_f32)
			}
		}
		if ui.field({label = "Slider f64"}) {
			@(static) slider_f64: f64 = 4.321
			old := slider_f64
			if ui.slider(&slider_f64, -1000, 1000) {
				fmt.printfln("f64 changed from %v to %v", old, slider_f64)
			}
		}
	}


	if ui.tree_node("Vertical Slider Float", false) {
		if ui.field({label = "Slider f32"}) {
			ui.same_line()
			@(static) slider_f32: f32 = 4.231
			old := slider_f32
			if ui.slider_vertical(&slider_f32, [2]f32{30, 100}, 0, 1000, {clamp = true}) {
				fmt.printfln("f32 changed from %v to %v", old, slider_f32)
			}
		}
		ui.same_line()
		if ui.field({label = "Slider Reverse f32"}) {
			ui.same_line()
			@(static) slider_f32: f32 = 4.231
			old := slider_f32
			if ui.slider_vertical(&slider_f32, [2]f32{30, 100}, 1000, 0, {clamp = true}) {
				fmt.printfln("f32 changed from %v to %v", old, slider_f32)
			}
		}
		ui.same_line()
		if ui.field({label = "Slider f64"}) {
			ui.same_line()
			@(static) slider_f64: f64 = 4.321
			old := slider_f64
			if ui.slider_vertical(&slider_f64, [2]f32{30, 100}, -1000, 1000) {
				fmt.printfln("f64 changed from %v to %v", old, slider_f64)
			}
		}
	}

}
