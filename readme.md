# leh

A themed widget library for Dear ImGui, written in Odin. Buttons, inputs, selects,
tabs, menus, tooltips, alerts, progress bars and more, all restyled from one `Theme`.

![demo-screenshot](./demo-screenshot.png)

## Install

Clone this repo and `odin-imgui` (see `scripts/setup_vendor.sh` for the tested
revision), then pass two collections to the compiler:

    odin build . -collection:leh=path/to/leh -collection:deps=path/to/leh/vendor

```odin
import im "deps:odin-imgui"
import "leh:ui"
```

`deps` must contain the `odin-imgui` package, built for your platform.
The Phosphor icon font is embedded, so no asset files are needed at run time.

## Use

```odin
im.CreateContext()
ui.font_load()    // text font + embedded icons; call before the backend init
ui.theme_init()   // restyle ImGui from the current theme

// every frame, between NewFrame and Render:
if ui.window("Demo", {fullscreen = true}) {
	if ui.button("Save", {kind = .Primary}) { ... }
	ui.tooltip("Writes the file to disk.")
}
```

Widgets take a config struct with sensible zero values. Procs that open a scope
(`window`, `panel`, `menu`, `tree_node`, ...) end themselves, so use
`if ui.panel(...) { ... }` with no matching end call.

Switch themes with `ui.theme_set(ui.THEME_LIGHT)`; see `ui/theme.odin` for the
built-in ones.

## Notes

- State such as the current theme is package-level, so the library assumes a
  single ImGui context.
- Animated widgets (indeterminate progress) call `ui.request_frame()`. If your
  loop sleeps while idle, keep drawing while `ui.frame_requested()` is true.
- The default text font is a system font (SF on macOS, Segoe UI on Windows, DejaVu
  elsewhere). If it is missing, ImGui's built-in font is used.

## Demo

    make run

Builds and runs the gallery in `example/`, one page per component.

## Licenses

Phosphor Icons: MIT, see `ui/fonts/LICENSE`.
