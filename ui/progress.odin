package ui

import "core:fmt"
import "core:math"

import im "deps:odin-imgui"

// Bar height.
// Everything that can be tweaked per progress bar. Unset fields are the zero
// value (Primary, Default size, radius .Default, fills the available width).
//
//   ui.progress(0.42, {label = "Uploading", show_value = true})
//   ui.progress(0, {indeterminate = true, kind = .Warning})
Progress_Config :: struct {
	kind:          Kind,
	size:          Size,
	radius:        Radius,
	width:         f32, // 0 = fill the available width
	label:         cstring, // above the bar, left-aligned
	show_value:    bool, // percentage above the bar, right-aligned
	indeterminate: bool, // ignores the value and slides a segment back and forth
	id:            int, // tells apart bars with the same label
}

@(private)
PROGRESS_HEIGHT := [Size]f32 {
	.Default = 15,
	.Small   = 12,
	.Large   = 18,
}

@(private)
PROGRESS_SEGMENT :: 0.35 // indeterminate segment, as a fraction of the width

@(private)
PROGRESS_SPEED :: 0.8 // indeterminate sweeps per second

// Horizontal bar. `value` is 0..1 and is clamped. The label and percentage sit
// above the bar.
progress :: proc(value: f32, cfg: Progress_Config = {}) {
	id_scope(cfg.id)

	t := theme()
	c := intent(cfg.kind)
	draw := im.GetWindowDrawList()
	width := cfg.width > 0 ? cfg.width : im.GetContentRegionAvail().x

	// Label row.
	if cfg.label != "" || cfg.show_value {
		pos := im.GetCursorScreenPos()
		if cfg.label != "" {
			im.DrawList_AddText(draw, pos, im.GetColorU32ImVec4(t.text), cfg.label)
		}
		if cfg.show_value {
			text := fmt.ctprintf("%d%%", int(math.round(clamp(value, 0, 1) * 100)))
			size := im.CalcTextSize(text)
			im.DrawList_AddText(
				draw,
				{pos.x + width - size.x, pos.y},
				im.GetColorU32ImVec4(t.text_muted),
				text,
			)
		}
		im.Dummy({width, im.GetTextLineHeight()})
	}

	// Track.
	height := PROGRESS_HEIGHT[cfg.size]
	lo := im.GetCursorScreenPos()
	hi := im.Vec2{lo.x + width, lo.y + height}
	radius := min(RADIUS[cfg.radius], height / 2)
	im.Dummy({width, height})
	im.DrawList_AddRectFilled(draw, lo, hi, im.GetColorU32ImVec4(t.surface), radius)

	// Fill.
	from, to := lo.x, lo.x
	if cfg.indeterminate {
		request_frame()
		seg := width * PROGRESS_SEGMENT
		phase := f32(math.mod(im.GetTime() * PROGRESS_SPEED, 1))
		left := lo.x - seg + (width + seg) * phase
		from, to = max(left, lo.x), min(left + seg, hi.x)
	} else {
		to = lo.x + width * clamp(value, 0, 1)
	}
	if to > from {
		im.DrawList_AddRectFilled(
			draw,
			{from, lo.y},
			{to, hi.y},
			im.GetColorU32ImVec4(c.base),
			radius,
		)
	}
	im.DrawList_AddRect(draw, lo, hi, im.GetColorU32ImVec4(t.border), radius)
}
