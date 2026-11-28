// Window, OpenGL and ImGui setup shared by the example apps.
package demo_app

import im "deps:odin-imgui"
import "deps:odin-imgui/imgui_impl_glfw"
import "deps:odin-imgui/imgui_impl_opengl3"

import "leh:ui"

import gl "vendor:OpenGL"
import "vendor:glfw"

WINDOW_WIDTH :: 800
WINDOW_HEIGHT :: 600

GL_VERSION_MAJOR :: 3
GL_VERSION_MINOR :: 2
GLSL_VERSION :: "#version 150"

// Frames to keep drawing after the last input event. ImGui needs a few to
// settle hover, popups and focus after something changes.
SETTLE_FRAMES :: 3

// Longest sleep while idle, in seconds. Also the text cursor blink rate.
IDLE_TIMEOUT :: 0.5

// Opens a window and calls `draw(data)` between NewFrame and Render until the
// window is closed. Sleeps while nothing happens, so an idle app uses almost
// no CPU; it draws on any input, and a few frames after.
run :: proc(title: cstring, draw: proc(data: rawptr), data: rawptr = nil) {
	window := window_create(title)
	defer window_destroy(window)

	// Registered before ImGui's own callbacks so those chain to ours.
	watch_input(window)

	imgui_init(window)
	defer imgui_shutdown()

	settle := SETTLE_FRAMES
	for !glfw.WindowShouldClose(window) {
		if settle > 0 {
			glfw.PollEvents()
		} else {
			glfw.WaitEventsTimeout(IDLE_TIMEOUT)
		}

		// Holding a button (a drag) produces no events, but needs frames.
		if im.GetIO().MouseDown[0] || im.GetIO().MouseDown[1] {
			settle = SETTLE_FRAMES
		}

		frame_begin()
		draw(data)
		frame_end(window)

		// Animations (progress bars) keep the loop from sleeping.
		if ui.frame_requested() {
			settle = max(settle, 2)
		}

		// Any input since the last frame restarts the countdown.
		settle = max(settle - 1, 0)
		if input_seen {
			input_seen = false
			settle = SETTLE_FRAMES
		}
	}
}

// Set by the GLFW callbacks below; read and cleared by the frame loop.
@(private)
input_seen: bool

@(private)
watch_input :: proc(window: glfw.WindowHandle) {
	glfw.SetCursorPosCallback(window, proc "c" (_: glfw.WindowHandle, _, _: f64) {input_seen = true})
	glfw.SetMouseButtonCallback(window, proc "c" (_: glfw.WindowHandle, _, _, _: i32) {input_seen = true})
	glfw.SetScrollCallback(window, proc "c" (_: glfw.WindowHandle, _, _: f64) {input_seen = true})
	glfw.SetKeyCallback(window, proc "c" (_: glfw.WindowHandle, _, _, _, _: i32) {input_seen = true})
	glfw.SetCharCallback(window, proc "c" (_: glfw.WindowHandle, _: rune) {input_seen = true})
	glfw.SetWindowFocusCallback(window, proc "c" (_: glfw.WindowHandle, _: i32) {input_seen = true})
	glfw.SetWindowRefreshCallback(window, proc "c" (_: glfw.WindowHandle) {input_seen = true})
	glfw.SetFramebufferSizeCallback(window, proc "c" (_: glfw.WindowHandle, _, _: i32) {input_seen = true})
}

// Creates the window and makes its OpenGL context current.
@(private)
window_create :: proc(title: cstring) -> glfw.WindowHandle {
	assert(cast(bool)glfw.Init())

	glfw.WindowHint(glfw.CONTEXT_VERSION_MAJOR, GL_VERSION_MAJOR)
	glfw.WindowHint(glfw.CONTEXT_VERSION_MINOR, GL_VERSION_MINOR)
	glfw.WindowHint(glfw.OPENGL_PROFILE, glfw.OPENGL_CORE_PROFILE)
	glfw.WindowHint(glfw.OPENGL_FORWARD_COMPAT, 1)

	window := glfw.CreateWindow(WINDOW_WIDTH, WINDOW_HEIGHT, title, nil, nil)
	assert(window != nil)

	glfw.MakeContextCurrent(window)
	glfw.SwapInterval(1) // vsync

	gl.load_up_to(GL_VERSION_MAJOR, GL_VERSION_MINOR, proc(p: rawptr, name: cstring) {
		(cast(^rawptr)p)^ = glfw.GetProcAddress(name)
	})
	return window
}

@(private)
window_destroy :: proc(window: glfw.WindowHandle) {
	glfw.DestroyWindow(window)
	glfw.Terminate()
}

@(private)
imgui_init :: proc(window: glfw.WindowHandle) {
	im.CHECKVERSION()
	im.CreateContext()
	ui.font_load()
	when ODIN_OS == .Darwin {
		ui.font_load({name = "Menlo", path = "/System/Library/Fonts/Menlo.ttc", offset_y = 1})
	}
	ui.theme_init()

	imgui_impl_glfw.InitForOpenGL(window, true)
	imgui_impl_opengl3.Init(GLSL_VERSION)
}

@(private)
imgui_shutdown :: proc() {
	imgui_impl_opengl3.Shutdown()
	imgui_impl_glfw.Shutdown()
	im.DestroyContext()
}

@(private)
frame_begin :: proc() {
	imgui_impl_opengl3.NewFrame()
	imgui_impl_glfw.NewFrame()
	im.NewFrame()
}

@(private)
frame_end :: proc(window: glfw.WindowHandle) {
	im.Render()

	w, h := glfw.GetFramebufferSize(window)
	gl.Viewport(0, 0, w, h)
	bg := ui.theme().background
	gl.ClearColor(bg.x, bg.y, bg.z, bg.w)
	gl.Clear(gl.COLOR_BUFFER_BIT)
	imgui_impl_opengl3.RenderDrawData(im.GetDrawData())

	glfw.SwapBuffers(window)
}
