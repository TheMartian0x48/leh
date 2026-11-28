package ui

import im "deps:odin-imgui"

Color :: im.Vec4

// Build a Color from 0-255 RGB(A) bytes.
rgb :: proc "contextless" (r, g, b: u8, a: u8 = 255) -> Color {
	return {f32(r) / 255, f32(g) / 255, f32(b) / 255, f32(a) / 255}
}

// Same color with a different alpha (0-1).
with_alpha :: proc "contextless" (c: Color, a: f32) -> Color {
	return {c.x, c.y, c.z, a}
}

// Neutrals
WHITE :: Color{1.00, 1.00, 1.00, 1}
BLACK :: Color{0.00, 0.00, 0.00, 1}
TRANSPARENT :: Color{0, 0, 0, 0}

GRAY_100 :: Color{0.88, 0.89, 0.92, 1}
GRAY_300 :: Color{0.45, 0.47, 0.55, 1}
GRAY_500 :: Color{0.30, 0.31, 0.36, 1}
GRAY_600 :: Color{0.22, 0.23, 0.27, 1}
GRAY_700 :: Color{0.17, 0.18, 0.22, 1}

// Blue (primary)
BLUE_300 :: Color{0.40, 0.62, 1.00, 1}
BLUE_400 :: Color{0.27, 0.53, 0.96, 1}
BLUE_500 :: Color{0.20, 0.45, 0.90, 1}
BLUE_600 :: Color{0.14, 0.36, 0.78, 1}

// Red (danger)
RED_300 :: Color{1.00, 0.55, 0.55, 1}
RED_400 :: Color{0.85, 0.30, 0.30, 1}
RED_500 :: Color{0.75, 0.22, 0.22, 1}
RED_600 :: Color{0.60, 0.16, 0.16, 1}

// Green (success)
GREEN_300 :: Color{0.55, 0.88, 0.60, 1}
GREEN_400 :: Color{0.28, 0.68, 0.38, 1}
GREEN_500 :: Color{0.20, 0.58, 0.30, 1}
GREEN_600 :: Color{0.14, 0.45, 0.22, 1}

// Amber (warning)
AMBER_300 :: Color{1.00, 0.82, 0.40, 1}
AMBER_400 :: Color{0.90, 0.62, 0.15, 1}
AMBER_500 :: Color{0.80, 0.52, 0.10, 1}
AMBER_600 :: Color{0.65, 0.42, 0.08, 1}
