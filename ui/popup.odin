package ui

import im "deps:odin-imgui"

// Everything that can be tweaked per popup. Unset fields are the zero value
// (a plain popup, sized to its content, radius .Default).
//
//   if ui.popup("confirm", {modal = true, width = 320}) { ... }
Popup_Config :: struct {
	modal:   bool, // dims the app and blocks input behind it until closed
	width:   f32, // 0 = fit the content
	radius:  Radius,
	padding: Padding,
}

// Marks the popup `id` as open. Call it once, on the frame something happens
// (a click), not every frame; then draw it every frame with popup().
//
//   if ui.button("Delete") { ui.popup_open("confirm") }
popup_open :: proc(id: cstring) {
	im.OpenPopup(id)
}

// Closes the popup being drawn. Call it from inside the popup's `if`.
popup_close :: proc() {
	im.CloseCurrentPopup()
}

// True while the popup `id` is open.
popup_is_open :: proc(id: cstring) -> bool {
	return im.IsPopupOpen(id)
}

// Floating panel on top of the app, closed by clicking outside it or pressing
// Escape (a modal closes only through popup_close). Returns true while open.
// Its position and size are never saved to imgui.ini: a saved position would win
// over the centering of a modal, and a popup that was once squeezed against the
// screen edge would keep reopening there.
// No matching end call is needed. Draw it every frame; it shows only after
// popup_open.
//
//   if ui.popup("options") {
//   	ui.checkbox("Show grid", &grid)
//   }
@(deferred_out = popup_end)
popup :: proc(id: cstring, cfg: Popup_Config = {}) -> bool {
	t := theme()
	// Read when the window is created and, for the Header colors, while its
	// items are drawn, so they stay pushed until popup_end.
	im.PushStyleColorImVec4(.PopupBg, t.surface)
	im.PushStyleColorImVec4(.Border, t.surface_active)
	im.PushStyleColorImVec4(.Text, t.text)
	im.PushStyleColorImVec4(.Header, t.surface_hover)
	im.PushStyleColorImVec4(.HeaderHovered, t.surface_hover)
	im.PushStyleColorImVec4(.HeaderActive, t.surface_active)
	im.PushStyleColorImVec4(.ModalWindowDimBg, {0, 0, 0, 0.5})
	// ImGui reads the Window* vars for a modal and the Popup* ones for a plain
	// popup, so set both.
	radius := RADIUS[cfg.radius]
	im.PushStyleVar(.PopupRounding, radius)
	im.PushStyleVar(.PopupBorderSize, 1)
	im.PushStyleVar(.WindowRounding, radius)
	im.PushStyleVar(.WindowBorderSize, 1)
	im.PushStyleVarImVec2(.WindowPadding, PADDING[cfg.padding])

	if cfg.width > 0 {
		im.SetNextWindowSize({cfg.width, 0})
	}
	if cfg.modal {
		// Every frame, not just when it appears: the popup sizes itself to its content,
		// and on the first frame that size is not final (wrapped text, lists). Centering
		// once would leave it where the first guess put it. It can't be moved (NoMove),
		// so there is nothing to fight.
		im.SetNextWindowPos(im.Viewport_GetCenter(im.GetMainViewport()), .Always, {0.5, 0.5})
		return im.BeginPopupModal(id, nil, {.NoTitleBar, .AlwaysAutoResize, .NoMove, .NoSavedSettings})
	}
	return im.BeginPopup(id, {.NoSavedSettings})
}

@(private)
popup_end :: proc(open: bool) {
	if open {
		im.EndPopup()
	}
	im.PopStyleVar(5)
	im.PopStyleColor(7)
}
