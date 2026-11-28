package ui

import im "deps:odin-imgui"

Hyperlink_Config :: struct {
	url:      cstring, // opened in the system browser on click
	disabled: bool, // greyed out and not clickable
	id:       int, // tells apart links with the same label
}

// Link-colored text that underlines on hover. Returns true when clicked.
//
//   if ui.hyperlink("Docs", {url = "https://odin-lang.org"}) { ... }
hyperlink :: proc(label: cstring, cfg: Hyperlink_Config = {}) -> bool {
	id_scope(cfg.id)

	im.BeginDisabled(cfg.disabled)
	defer im.EndDisabled()

	if cfg.url != nil {
		return im.TextLinkOpenURL(label, cfg.url)
	}
	return im.TextLink(label)
}
