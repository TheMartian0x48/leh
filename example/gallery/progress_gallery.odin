package gallery

import "core:fmt"
import "core:math"

import "leh:ui"
import im "deps:odin-imgui"

// The first bars are fixed; the last section fills and repeats on its own.
progress_gallery :: proc() {
	ui.separator_text("Kind")
	for kind in ui.Kind {
		ui.progress(
			0.6,
			{kind = kind, label = fmt.ctprintf("%v", kind), show_value = true, id = int(kind)},
		)
		ui.spacing()
	}

	ui.separator_text("Size")
	for size in ui.Size {
		ui.progress(0.4, {size = size, label = fmt.ctprintf("%v", size), id = 10 + int(size)})
		ui.spacing()
	}

	ui.separator_text("Radius")
	for radius in ui.Radius {
		ui.progress(
			0.7,
			{
				radius = radius,
				size = .Large,
				label = fmt.ctprintf("%v", radius),
				id = 20 + int(radius),
			},
		)
		ui.spacing()
	}

	ui.separator_text("Width")
	ui.progress(0.5, {width = 200, label = "200 px", id = 30})

	ui.separator_text("Animated")
	cycle := f32(math.mod(im.GetTime(), 4)) / 4
	ui.request_frame()
	ui.progress(cycle, {label = "Determinate", show_value = true, kind = .Success, id = 40})
	ui.spacing()
	ui.progress(0, {indeterminate = true, label = "Indeterminate", id = 41})
	ui.spacing()
	ui.progress(0, {indeterminate = true, kind = .Warning, id = 42})
}
