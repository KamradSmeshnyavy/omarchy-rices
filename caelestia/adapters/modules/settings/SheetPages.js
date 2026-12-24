.pragma library
// caelestia: страницы окна настроек с опциями, общими для всех райсов (у остальных райсов это панель Super+Alt+I,
// kamradsmeshnyavy.widgets/sheet/SchemaShared.js). Ключ «sheet:…» — опция движка этой панели (services/SheetStore.qml).

var S = "sheet:"
var H = S + "config."
function toggle(key, label, subtext, extra) { return Object.assign({ type: "toggle", key: key, label: label, subtext: subtext || "" }, extra) }
function slider(key, label, icon, from, to, step, unit, extra) { return Object.assign({ type: "slider", key: key, label: label, icon: icon, from: from, to: to, step: step, unit: unit || "" }, extra) }
function select(key, label, subtext, options, extra) {
  return Object.assign({ type: "select", key: key, label: label, subtext: subtext || "",
    options: options.map(function (o) { return { value: String(o[0]), label: o[1] } }) }, extra)
}
function section(text) { return { type: "section", text: text } }
function on(key) { return { when: { key: H + key, value: true }, hide: true } }
function pad(row) { row.cap = "touchpad"; return row }
var RESET = { type: "custom", comp: "sheetReset" }

var DWINDLE = { when: { key: H + "general.layout", value: "dwindle" }, hide: true }
var MASTER = { when: { key: H + "general.layout", value: "master" }, hide: true }
var BLUR = on("decoration.blur.enabled")
var SHADOW = on("decoration.shadow.enabled")
var GLOW = on("decoration.glow.enabled")
var OWN_MOTION = { when: [{ key: H + "animations.enabled", value: true }, { key: S + "animation.preset", not: "theme" }], hide: true }

var windows = {
  id: "looknfeel", label: "Windows", icon: "select_window", category: "desktop",
  description: "Gaps, borders, tiling, transparency",
  rows: [
    section("Spacing"),
    slider(H + "general.gaps_in", "Between windows", "splitscreen", 0, 30, 1, "px"),
    slider(H + "general.gaps_out", "At the screen edges", "fit_screen", 0, 60, 1, "px"),
    slider(H + "general.gaps_workspaces", "Between workspaces", "view_carousel", 0, 60, 1, "px"),
    slider(H + "general.border_size", "Border width", "border_style", 0, 8, 1, "px"),
    slider(H + "decoration.rounding", "Corner rounding", "rounded_corner", 0, 30, 1, "px"),
    slider(H + "decoration.rounding_power", "Corner smoothness", "line_curve", 2, 8, 0.5, ""),
    section("Transparency"),
    slider(H + "decoration.active_opacity", "Active window", "opacity", 0.3, 1, 0.01, "%"),
    slider(H + "decoration.inactive_opacity", "Other windows", "opacity", 0.3, 1, 0.01, "%"),
    slider(H + "decoration.fullscreen_opacity", "Full screen", "fullscreen", 0.3, 1, 0.01, "%"),
    section("Tiling"),
    select(H + "general.layout", "Layout", "How new windows share the screen", [["dwindle", "Halves"], ["master", "Main and stack"]]),
    select(H + "dwindle.force_split", "New window opens", "", [[0, "Towards the mouse"], [1, "Left or top"], [2, "Right or bottom"]], DWINDLE),
    toggle(H + "dwindle.preserve_split", "Keep split direction", "Resizing a window doesn't turn the split around", DWINDLE),
    toggle(H + "dwindle.smart_split", "Split towards the cursor", "The quarter of the window under the cursor picks the side", DWINDLE),
    toggle(H + "dwindle.smart_resizing", "Smart resizing", "The nearest corner follows the mouse", DWINDLE),
    slider(H + "dwindle.default_split_ratio", "Share of a new window", "splitscreen_right", 0.2, 1.8, 0.05, "x", DWINDLE),
    slider(H + "master.mfact", "Main window size", "splitscreen_right", 0.1, 0.9, 0.05, "%", MASTER),
    select(H + "master.orientation", "Main window is", "", [["left", "On the left"], ["right", "On the right"], ["top", "On top"], ["bottom", "At the bottom"], ["center", "In the centre"]], MASTER),
    select(H + "master.new_status", "New window becomes", "", [["slave", "Part of the stack"], ["master", "The main one"]], MASTER),
    section("Behaviour"),
    toggle(H + "general.resize_on_border", "Resize by the border", "Drag a window's edge without holding Super"),
    slider(H + "general.extend_border_grab_area", "How far from the edge it catches", "drag_pan", 0, 40, 1, "px", on("general.resize_on_border")),
    toggle(H + "general.snap.enabled", "Snap floating windows", "They stick to each other and to the edges"),
    slider(H + "general.snap.window_gap", "Distance to a window", "select_window", 1, 40, 1, "px", on("general.snap.enabled")),
    slider(H + "general.snap.monitor_gap", "Distance to the edge", "fit_screen", 1, 40, 1, "px", on("general.snap.enabled")),
    toggle(H + "misc.focus_on_activate", "Focus windows that ask for it", "A link opened from another window switches to the browser"),
    toggle(H + "binds.workspace_back_and_forth", "Same workspace key goes back", "Pressing the current workspace's number returns to the previous one"),
    toggle(H + "misc.close_special_on_empty", "Close an empty scratchpad", "The hidden workspace goes away with its last window"),
    select(H + "input.focus_on_close", "After closing, focus", "", [[0, "The next window"], [1, "The window under the cursor"]]),
    RESET,
    { type: "nav", icon: "open_in_new", label: "More in Customizer", subtext: "Styles of windows shared by every rice, screen shaders", page: "customizer" }
  ]
}

var effects = {
  id: "effects", label: "Effects", icon: "blur_on", category: "desktop",
  description: "Blur, shadow, glow, dimming",
  rows: [
    section("Blur"),
    toggle(H + "decoration.blur.enabled", "Blur behind windows", "What is under a transparent window"),
    slider(H + "decoration.blur.size", "Size", "blur_medium", 1, 20, 1, "", BLUR),
    slider(H + "decoration.blur.passes", "Passes", "layers", 1, 8, 1, "", BLUR),
    slider(H + "decoration.blur.vibrancy", "Vibrancy", "colors", 0, 1, 0.05, "%", BLUR),
    slider(H + "decoration.blur.brightness", "Brightness", "brightness_6", 0.2, 1.5, 0.05, "x", BLUR),
    slider(H + "decoration.blur.contrast", "Contrast", "contrast", 0.2, 1.5, 0.05, "x", BLUR),
    slider(H + "decoration.blur.noise", "Grain", "grain", 0, 0.1, 0.005, "", BLUR),
    toggle(H + "decoration.blur.xray", "See through to the wallpaper", "Windows below are left out of the blur", BLUR),
    toggle(H + "decoration.blur.popups", "Blur menus too", "", BLUR),
    section("Shadow"),
    toggle(H + "decoration.shadow.enabled", "Window shadow"),
    slider(H + "decoration.shadow.range", "Range", "expand_content", 0, 60, 1, "px", SHADOW),
    slider(H + "decoration.shadow.render_power", "Falloff", "gradient", 1, 4, 1, "", SHADOW),
    slider(H + "decoration.shadow.scale", "Size", "aspect_ratio", 0.5, 1, 0.05, "%", SHADOW),
    toggle(H + "decoration.shadow.sharp", "Hard edges", "", SHADOW),
    section("Glow"),
    toggle(H + "decoration.glow.enabled", "Window glow"),
    slider(H + "decoration.glow.range", "Range", "expand_content", 0, 60, 1, "px", GLOW),
    slider(H + "decoration.glow.render_power", "Falloff", "gradient", 1, 4, 1, "", GLOW),
    section("Focus"),
    toggle(H + "decoration.dim_inactive", "Dim other windows"),
    slider(H + "decoration.dim_strength", "How dark", "brightness_4", 0, 1, 0.05, "%", on("decoration.dim_inactive")),
    toggle(H + "decoration.motion_blur.enabled", "Motion blur", "Windows smear while they move"),
    RESET
  ]
}

var motion = {
  id: "winMotion", label: "Window animations", icon: "animation", category: "desktop",
  description: "How windows and workspaces move",
  rows: [
    toggle(H + "animations.enabled", "Animations"),
    select(S + "animation.preset", "Character", "", [["theme", "As in the variant"], ["calm", "Calm"], ["balanced", "Balanced"], ["snappy", "Snappy"], ["bouncy", "Bouncy"], ["custom", "Custom"]],
      { when: { key: H + "animations.enabled", value: true }, hide: true }),
    slider(S + "animation.speed", "Speed", "speed", 0.3, 2.5, 0.05, "x", OWN_MOTION),
    select(S + "animation.window", "Windows appear", "", [["popin 90%", "Growing a little"], ["popin 60%", "Growing"], ["slide", "Sliding in"], ["gnomed", "As in GNOME"]], OWN_MOTION),
    select(S + "animation.workspace", "Workspaces change", "", [["slide", "Sideways"], ["slidevert", "Vertically"], ["fade", "Fading"], ["slidefade", "Sideways and fading"], ["slidefadevert", "Vertically and fading"]], OWN_MOTION),
    section("Details"),
    toggle(H + "misc.animate_manual_resizes", "Animate resizing with the mouse"),
    toggle(H + "misc.animate_mouse_windowdragging", "Animate dragging"),
    RESET
  ]
}

var input = {
  id: "input", label: "Mouse and keyboard", icon: "mouse", category: "system",
  description: "Pointer, touchpad, gestures, key repeat",
  rows: [
    section("Mouse"),
    slider(H + "input.sensitivity", "Sensitivity", "speed", -1, 1, 0.05, ""),
    select(H + "input.accel_profile", "Acceleration", "", [["adaptive", "The faster, the further"], ["flat", "None"]]),
    select(H + "input.follow_mouse", "Focus follows the mouse", "", [[0, "Off"], [1, "Always"], [2, "On click"], [3, "Loose"]]),
    toggle(H + "input.natural_scroll", "Natural scrolling", "The page follows the finger"),
    slider(H + "input.scroll_factor", "Scroll speed", "swap_vert", 0.2, 3, 0.1, "x"),
    toggle(H + "input.left_handed", "Left-handed", "Swaps the buttons"),
    pad(section("Touchpad")),
    pad(toggle(H + "input.touchpad.natural_scroll", "Natural scrolling", "The page follows the finger")),
    pad(toggle(H + "input.touchpad.tap_to_click", "Tap to click")),
    pad(toggle(H + "input.touchpad.tap_and_drag", "Tap and drag")),
    pad(toggle(H + "input.touchpad.disable_while_typing", "Off while typing", "Guards against the palm")),
    pad(toggle(H + "input.touchpad.middle_button_emulation", "Both buttons are the middle one")),
    pad(slider(H + "input.touchpad.scroll_factor", "Scroll speed", "swap_vert", 0.2, 3, 0.1, "x")),
    pad(section("Gestures")),
    pad(toggle(H + "gestures.workspace_swipe_invert", "Natural direction", "Workspaces follow the fingers")),
    pad(slider(H + "gestures.workspace_swipe_distance", "Swipe length", "swipe", 100, 700, 10, "px")),
    pad(toggle(H + "gestures.workspace_swipe_create_new", "Swipe past the last workspace", "Opens a new one")),
    section("Keyboard"),
    slider(H + "input.repeat_rate", "Repeats per second", "keyboard_double_arrow_right", 5, 80, 1, ""),
    slider(H + "input.repeat_delay", "Delay before repeating", "timer", 100, 800, 10, " ms"),
    section("Cursor"),
    slider(H + "cursor.inactive_timeout", "Hide when idle", "visibility_off", 0, 15, 1, " s"),
    toggle(H + "cursor.hide_on_key_press", "Hide while typing"),
    toggle(H + "cursor.no_warps", "Never jump to windows", "The cursor stays where you left it"),
    select(H + "cursor.warp_on_change_workspace", "Jump on workspace change", "", [[0, "Off"], [1, "To the last window"], [2, "Always"]]),
    select(H + "cursor.no_hardware_cursors", "Drawn by the compositor", "Helps when the cursor flickers or lags", [[2, "By itself"], [0, "Never"], [1, "Always"]]),
    Object.assign(toggle(H + "misc.mouse_move_focuses_monitor", "Mouse moves focus between screens"), { cap: "multimonitor" }),
    slider(H + "cursor.zoom_factor", "Screen magnifier", "zoom_in", 1, 4, 0.25, "x"),
    RESET
  ]
}

var reading = {
  id: "reading", label: "Reading", icon: "menu_book", category: "system",
  description: "The screen as a printed page",
  rows: [
    toggle(S + "reading.on", "Reading mode", "Paper and ink instead of the desktop, windows without gaps and effects"),
    section("Page"),
    select(S + "reading.tone", "Paper", "", [["light", "Light paper"], ["dark", "Dark paper"], ["auto", "As the theme"]]),
    select(S + "reading.invert", "Invert colours", "By area turns only what is opposite to the page: a dark terminal becomes paper, a light PDF stays", [["smart", "By area"], ["never", "Never"], ["always", "Always"]]),
    slider(S + "reading.texture", "Paper texture", "texture", 0, 2, 0.25, "x")
  ]
}

var power = {
  id: "idle", label: "Idle and screen", icon: "bedtime", category: "system",
  description: "Screensaver, lock, waking, frame rate",
  rows: [
    section("Idle"),
    slider(S + "idle.screensaver", "Screensaver after", "slideshow", 0, 60, 1, " min", { zero: "Off" }),
    slider(S + "idle.lock", "Lock after", "lock", 0, 120, 1, " min", { zero: "Off" }),
    toggle(H + "misc.mouse_move_enables_dpms", "Wake by moving the mouse"),
    toggle(H + "misc.key_press_enables_dpms", "Wake by a key"),
    section("Screen"),
    select(H + "misc.vrr", "Variable refresh rate", "If the screen can do it", [[0, "Off"], [1, "Always"], [2, "In full screen"]]),
    toggle(H + "debug.vfr", "Save power when nothing moves", "The screen isn't redrawn for nothing"),
    select(H + "render.direct_scanout", "Straight to the screen", "A full screen game skips the compositor: less lag", [[0, "Off"], [1, "On"], [2, "Games only"]]),
    toggle(H + "debug.overlay", "Show frame rate"),
    section("Other"),
    toggle(H + "misc.middle_click_paste", "Paste with the middle button"),
    toggle(H + "misc.enable_anr_dialog", "Warn about frozen apps"),
    RESET
  ]
}

// Вид обоев и шрифты — на странице «Обои и стиль»
var DRAWN = { when: { key: S + "look.look", not: "color" }, hide: true }
var style = [
  section("Wallpaper look"),
  select(S + "look.look", "Draw the wallpaper as", "The picture itself isn't changed", [["color", "It is"], ["mono", "Black and white"], ["dots", "Dots"], ["ascii", "Characters"], ["ascii-mono", "Grey characters"]]),
  slider(S + "look.pitch", "Dot size", "grid_on", 4, 32, 1, "px", DRAWN),
  slider(S + "look.bright", "Light", "light_mode", 10, 100, 5, " %", DRAWN),
  section("Fonts"),
  { type: "custom", comp: "sheetFont" }
]

var subpages = { customizer: { title: "Customizer", rows: [{ type: "custom", comp: "looknfeel" }] } }

// Страницы автора + наши: «Окна» занимают место его Look'n'feel, ввод и простой — рядом с клавишами
function extend(pages, own) {
  var out = []
  pages.forEach(function (p) {
    if (p.id === "looknfeel") return
    if (p.id === "keybinds") out.push(windows, effects, motion, input)
    if (p.id === "style") {
      var at = p.rows.findIndex(function (r) { return r.type === "section" && r.text === "Transparency" })
      p.rows = p.rows.slice(0, at).concat(style.slice(0, 4), p.rows.slice(at), style.slice(4))
    }
    out.push(p)
    if (p.id === "keybinds") out.push(reading, power)
  })
  for (var id in subpages) own[id] = subpages[id]
  return out
}

// Ключи движка, которые нужны странице
function keys(rows) {
  var out = []
  ;(rows || []).forEach(function (r) {
    if (r.key && r.key.indexOf(S) === 0) out.push(r.key.slice(S.length))
  })
  return out
}
