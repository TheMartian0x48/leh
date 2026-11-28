// Component showcase: a menu of galleries, one per ui component.
package demo_app

import "core:fmt"

import im "deps:odin-imgui"

import "leh:ui"
import "gallery"

SIDEBAR_WIDTH :: 180

// Application state that outlives a single frame.
State :: struct {
	gallery: Gallery,
	theme:   Maybe(Theme_Name),
}

// Theme choices in the sidebar select.
Theme_Name :: enum {
	Dark,
	Light,
	Dracula,
	Nord,
	Catppuccin,
	Tokyo_Night,
	Gruvbox,
	Solarized_Light,
}

THEME_OPTIONS := []ui.Select_Option(Theme_Name) {
	{label = "Dark", value = .Dark},
	{label = "Light", value = .Light},
	{label = "Dracula", value = .Dracula},
	{label = "Nord", value = .Nord},
	{label = "Catppuccin", value = .Catppuccin},
	{label = "Tokyo Night", value = .Tokyo_Night},
	{label = "Gruvbox", value = .Gruvbox},
	{label = "Solarized Light", value = .Solarized_Light},
}

theme_by_name :: proc(name: Theme_Name) -> ui.Theme {
	switch name {
	case .Dark:
		return ui.THEME_DARK
	case .Light:
		return ui.THEME_LIGHT
	case .Dracula:
		return ui.THEME_DRACULA
	case .Nord:
		return ui.THEME_NORD
	case .Catppuccin:
		return ui.THEME_CATPPUCCIN
	case .Tokyo_Night:
		return ui.THEME_TOKYO_NIGHT
	case .Gruvbox:
		return ui.THEME_GRUVBOX
	case .Solarized_Light:
		return ui.THEME_SOLARIZED_LIGHT
	}
	return ui.THEME_DARK
}

// One entry per component gallery in the left-hand menu.
Gallery :: enum {
	Accordion,
	Alert,
	Button,
	Checkbox,
	Radio,
	Select,
	Input,
	List,
	Hyperlink,
	Tabs,
	Tooltip,
	Menu,
	Progress,
	Palette,
	Badge,
	Popup,
	Font,
	Text,
	Table,
}
main :: proc() {
	state := State {
		theme = Theme_Name.Gruvbox,
	}
	run("Odin UI demo", draw, &state)
}

// One full-window panel split in two: a radio menu on the left and the
// selected gallery on the right.
draw :: proc(data: rawptr) {
	state := (^State)(data)

	if ui.window("Galleries", {fullscreen = true}) {
		if ui.panel("menu", {dims = {SIDEBAR_WIDTH, 0}, border = true}) {
			for g in Gallery {
				ui.radio(fmt.ctprintf("%v", g), &state.gallery, g, {id = int(g)})
			}

			ui.spacing()
			ui.separator()
			ui.spacing()
			if ui.select("Theme", &state.theme, THEME_OPTIONS, {id = 100}) {
				if name, ok := state.theme.?; ok {
					ui.theme_set(theme_by_name(name))
				}
			}
		}

		im.SameLine()
		
	        //odinfmt: disable
		if ui.panel("content", {border = true}) {
			switch state.gallery {
			case .Accordion:    gallery.accordion_gallery()
			case .Alert:        gallery.alert_gallery()
			case .Button:       gallery.button_gallery()
			case .Checkbox:     gallery.checkbox_gallery()
			case .Radio:        gallery.radio_gallery()
			case .Select:       gallery.select_gallery()
			case .Input:        gallery.input_gallery()
			case .List:         gallery.list_gallery()
			case .Hyperlink:    gallery.hyperlink_gallery()
			case .Tabs:         gallery.tabs_gallery()
			case .Tooltip:      gallery.tooltip_gallery()
			case .Menu:         gallery.menu_gallery()
			case .Progress:     gallery.progress_gallery()
			case .Palette:      gallery.palette_gallery()
			case .Badge:        gallery.badge_gallery()
			case .Popup:        gallery.popup_gallery()
			case .Font:         gallery.font_gallery()
			case .Text:         gallery.text_gallery()
			case .Table:        gallery.table_gallery()
			}
		}
        //odinfmt: enable
	}
}
