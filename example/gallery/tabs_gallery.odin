package gallery

import "core:fmt"

import "leh:ui"
import im "deps:odin-imgui"

// Every shape and padding, then the per-tab options. State is static so
// closed tabs and edits survive between frames.
tabs_gallery :: proc() {
	@(static) open: [4]bool
	@(static) ready: bool
	@(static) name, email, bio: ui.Text_Buffer
	@(static) notify_email, notify_push: bool = true, false
	@(static) theme: Theme
	@(static) dirty: bool
	@(static) saved: bool
	if !ready {
		open = true
		ui.buffer_set(&name, "Ada Lovelace")
		ui.buffer_set(&email, "ada@example.com")
		ready = true
	}
	id := 0

	if ui.tree_node("Shape", false) {
		for shape in ui.Tab_Shape {
			ui.text_colored(ui.theme().text_muted, "{{shape = .%v}}", shape)
			id += 1
			if ui.tab_bar("shape", {shape = shape, id = id}) {
				if ui.tab_item("Avocado") {
					ui.text("This is the Avocado tab.")
				}
				if ui.tab_item("Broccoli") {
					ui.text("This is the Broccoli tab.")
				}
				if ui.tab_item("Cucumber") {
					ui.text("This is the Cucumber tab.")
				}
			}
			ui.spacing()
		}
	}

	if ui.tree_node("Padding", false) {
		for padding in ui.Padding {
			ui.text_colored(ui.theme().text_muted, "{{padding = .%v}}", padding)
			id += 1
			if ui.tab_bar("padding", {shape = .Boxed, padding = padding, id = id}) {
				if ui.tab_item("One") {
					if padding == .Default {
						ui.button("Setting Btn")
					}
				}
				if ui.tab_item("Two") {}
			}
			ui.spacing()
		}
	}

	if ui.tree_node("Radius", false) {
		for radius in ui.Radius {
			ui.text_colored(ui.theme().text_muted, "{{radius = .%v}}", radius)
			id += 1
			if ui.tab_bar("radius", {radius = radius, id = id}) {
				if ui.tab_item("One") {}
				if ui.tab_item("Two") {}
			}
			ui.spacing()
		}
	}

	if ui.tree_node("Icons", false) {
		ui.text_colored(ui.theme().text_muted, "{icon = ICON_*}")
		if ui.tab_bar("icons", {shape = .Boxed, id = 50}) {
			if ui.tab_item("Home", {icon = ui.ICON_HOUSE}) {
				ui.text("Home")
			}
			if ui.tab_item("Users", {icon = ui.ICON_USERS}) {
				ui.text("Users")
			}
			if ui.tab_item("Settings", {icon = ui.ICON_GEAR}) {
				ui.text("Settings")
			}
		}
	}

	if ui.tree_node("Closable, unsaved, reorderable", false) {
		ui.text_colored(
			ui.theme().text_muted,
			"{reorderable = true, list_button = true}  {closable = true}  {unsaved = true}",
		)
		if ui.tab_bar("closable", {reorderable = true, list_button = true, id = 51}) {
			names := [?]cstring{"Report", "Notes", "Draft", "Todo"}
			for name, i in names {
				if !open[i] {
					continue
				}
				if ui.tab_item(
					name,
					{closable = true, unsaved = i == 2, icon = ui.ICON_FILE},
					&open[i],
				) {
					ui.text("Contents of %s.", name)
				}
			}
		}
		if ui.button("Reopen all", {kind = .Secondary, shape = .Outline, id = 52}) {
			open = true
		}
	}

	if ui.tree_node("Fit", false) {
		for fit in ui.Tab_Fit {
			ui.text_colored(ui.theme().text_muted, "{{fit = .%v}}  in a 260px child", fit)
			id += 1
			if ui.panel(fmt.ctprintf("fit%d", id), {dims = {260, 70}, border = true}) {
				if ui.tab_bar("fit", {fit = fit, id = id}) {
					for n in 1 ..= 8 {
						if ui.tab_item(fmt.ctprintf("Tab number %d", n)) {}
					}
				}
			}
		}
	}

	if ui.tree_node("Enriched") {
		if ui.tab_bar("account", {shape = .Boxed, id = 60}) {
			if ui.tab_item("Overview", {icon = ui.ICON_CHART_LINE}) {
				ui.spacing()
				ui.alert(
					"Welcome back",
					"Your profile is complete. Two reports are waiting for review.",
					{kind = .Info, shape = .Soft, id = 61},
				)
				ui.text_colored(ui.theme().text_muted, "Signed in as")
				im.SameLine()
				ui.text("%s", ui.buffer_value(&email))
			}

			if ui.tab_item("Profile", {icon = ui.ICON_USER, unsaved = dirty}) {
				ui.spacing()
				if ui.field({label = "Name", width = 320, id = 62}) {
					if ui.input_text(&name) {
						dirty, saved = true, false
					}
				}
				if ui.field({label = "Email", prefix = ui.ICON_ENVELOPE, width = 320, id = 63}) {
					if ui.input_text(&email) {
						dirty, saved = true, false
					}
				}
				if ui.field(
					{label = "Bio", help = "A line or two about you.", width = 320, id = 64},
				) {
					if ui.input_area(&bio, {rows = 3, wrap = true}) {
						dirty, saved = true, false
					}
				}
				if ui.button(ui.ICON_FLOPPY_DISK + " Save", {disabled = !dirty, id = 65}) {
					dirty, saved = false, true
				}
				if saved {
					im.SameLine()
					ui.text_colored(ui.theme().success.border, "Saved")
				}
			}

			if ui.tab_item("Settings", {icon = ui.ICON_GEAR}) {
				ui.spacing()
				ui.text_colored(ui.theme().text_muted, "Notifications")
				ui.checkbox("Email me about activity", &notify_email, {id = 66})
				ui.checkbox("Push notifications", &notify_push, {id = 67})
				ui.spacing()
				ui.text_colored(ui.theme().text_muted, "Theme")
				for t, i in Theme {
					ui.radio(
						fmt.ctprintf("%v", t),
						&theme,
						t,
						{horizontal = i > 0, id = 68 + int(t)},
					)
				}
			}

			if ui.tab_item("Activity", {icon = ui.ICON_BELL}) {
				ui.spacing()
				events := [?]struct {
					kind:           ui.Kind,
					title, message: cstring,
				} {
					{.Success, "Report published", "Q3 summary went live."},
					{.Warning, "Storage almost full", "92% of your quota is used."},
					{.Danger, "Sign-in failed", "A login from a new device was blocked."},
				}
				for e, i in events {
					ui.alert(e.title, e.message, {kind = e.kind, shape = .Outline, id = 80 + i})
				}
			}
		}
	}
}
