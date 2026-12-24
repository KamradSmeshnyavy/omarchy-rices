.pragma library
// caelestia: страница «Вариант» окна настроек — сам вариант и то, чем его подстраивают: бар, рамка, свои части.
// Изменения запоминаются для каждого варианта отдельно (backend Customizer, apply variant).

function only(v) { return { key: "look.variant", value: v } }
function not(v) { return { key: "look.variant", not: v } }
// у кого рамка есть и у кого вместо неё отступ
var FRAMED = ["classic", "glass", "notch", "zen", "slate", "matrix", "duo"]
var FLOATY = ["islands", "solo", "skew"]
// у кого вверху остров
var ISLE = ["classic", "glass", "zen", "slate", "matrix", "duo"].map(not)
// окна вплотную: где бар и рамка сплошные
var FLUSH = ["notch", "zen", "slate", "duo", "islands", "solo", "skew"].map(not)
function row(type, key, label, extra) { return Object.assign({ type: type, key: key, label: label }, extra) }
function section(text, when) { return { type: "section", text: text, when: when, hide: true } }

var LEFT = { value: "left", label: "Left", icon: "align_horizontal_left" }
var RIGHT = { value: "right", label: "Right", icon: "align_horizontal_right" }
var TOP = { value: "top", label: "Top", icon: "vertical_align_top" }
var BOTTOM = { value: "bottom", label: "Bottom", icon: "vertical_align_bottom" }

var page = {
  id: "variant", label: "Variant", icon: "dashboard_customize", category: "appearance",
  description: "Shape of the shell, the bar and the frame",
  rows: [
    { type: "custom", comp: "variantPicker" },

    section("Bar"),
    row("select", "bar.position", "Where the bar is", { when: [not("notch"), not("solo"), not("duo")], hide: true, options: [LEFT, RIGHT, TOP, BOTTOM] }),
    row("select", "bar.position", "Where the bar is", { when: only("notch"), hide: true, subtext: "At the bottom it is a dock; the top is taken by the island", options: [BOTTOM, LEFT, RIGHT] }),
    row("slider", "bar.size", "Bar thickness", { icon: "width", from: 24, to: 64, step: 1, unit: "px", commit: "release" }),
    row("toggle", "bar.persistent", "Always visible", { when: not("solo"), hide: true, subtext: "Off, the bar slides out when the pointer reaches its edge" }),
    row("toggle", "bar.apps.enabled", "Apps in the bar", { subtext: "Pinned and running" }),
    row("select", "bar.workspaces.display", "Workspaces look like", { options: [
      { value: "shapes", label: "Shapes", icon: "category" }, { value: "numbers", label: "Numbers", icon: "pin" }, { value: "leds", label: "LEDs", icon: "more_vert" }] }),
    row("toggle", "bar.clock.enabled", "Clock in the bar"),
    { type: "custom", comp: "clockPicker" },
    row("toggle", "bar.clock.showDate", "Date next to the clock", { when: { key: "bar.clock.enabled", value: true } }),
    { type: "nav", icon: "dock_to_bottom", label: "Everything about the bar", subtext: "Order of the items, tray, status icons, scrolling", page: "taskbar" },

    section("Frame"),
    row("slider", "look.floating.gap", "Distance from the screen edges", { when: FRAMED.map(not), hide: true, icon: "padding", from: 0, to: 40, step: 1, unit: "px", subtext: "There is no frame: panels float" }),
    row("slider", "border.thickness", "Frame thickness", { when: FLOATY.map(not), hide: true, icon: "border_outer", from: 0, to: 30, step: 1, unit: "px", subtext: "0 is no frame" }),
    row("slider", "border.rounding", "Rounding of the frame and panels", { icon: "rounded_corner", from: 0, to: 48, step: 1, unit: "px" }),
    row("slider", "appearance.scale.rounding", "Rounding of cards and buttons", { icon: "crop_square", from: 0, to: 1.5, step: 0.05, unit: "x", commit: "release" }),
    row("slider", "border.smoothing", "How softly panels flow out", { icon: "join", from: 2, to: 40, step: 1, unit: "px" }),
    row("toggle", "appearance.shadow", "Shadow"),

    section("Windows", FLUSH),
    row("toggle", "look.flush", "Windows flush with the bar", { when: FLUSH, hide: true, subtext: "No gaps and no borders: windows touch the bar, the frame and each other" }),

    section("Glass", only("glass")),
    row("slider", "glass.opacity", "Opacity", { when: only("glass"), hide: true, icon: "opacity", from: 0.3, to: 1, step: 0.01, unit: "%" }),
    row("select", "glass.tone", "Tone", { when: only("glass"), hide: true, options: [
      { value: "milk", label: "Frosted", icon: "ac_unit" }, { value: "clear", label: "Clear", icon: "circle" }, { value: "smoke", label: "Smoked", icon: "dark_mode" }] }),
    row("slider", "glass.lensFrost", "Frost", { when: only("glass"), hide: true, icon: "blur_on", from: 0, to: 1, step: 0.05, unit: "%" }),
    row("slider", "glass.refraction", "Refraction", { when: only("glass"), hide: true, icon: "lens_blur", from: 0, to: 2, step: 0.05, unit: "x" }),

    section("Island", ISLE),
    row("toggle", "look.solo.reserve", "Keep its row free", { when: only("solo"), hide: true, subtext: "Off, the island hangs over the windows" }),
    row("toggle", "look.island.media", "Music", { when: ISLE, hide: true, subtext: "The track while something is playing" }),
    row("toggle", "look.island.lyrics", "Song line", { when: ISLE.concat({ key: "look.island.media", value: true }, { key: "dashboard.lyrics", value: true }), hide: true, subtext: "The line being sung instead of the title" }),
    row("toggle", "look.island.timer", "Timer", { when: ISLE, hide: true, subtext: "Time left of the timer or the focus session" }),
    row("toggle", "look.island.notes", "Notifications", { when: ISLE, hide: true, subtext: "Off, they come as ordinary cards" }),

    section("Dock", only("duo")),
    row("slider", "look.duo.magnify", "Magnification under the pointer", { when: only("duo"), hide: true, icon: "zoom_in", from: 1, to: 1.5, step: 0.05, unit: "x" }),
    row("toggle", "look.duo.persistent", "Dock always visible", { when: only("duo"), hide: true, subtext: "Off, it slides out when the pointer reaches the bottom edge" }),
    row("toggle", "look.duo.reserve", "Windows stay above the dock", { when: only("duo"), hide: true }),
    { type: "nav", when: only("duo"), hide: true, icon: "apps", label: "Apps in the dock", subtext: "Pinned, groups, folders", page: "taskbarApps" },

    section("Dots and line", only("matrix")),
    row("select", "look.matrix.palette", "Colours", { when: only("matrix"), hide: true, options: [
      { value: "theme", label: "From the theme", icon: "palette" }, { value: "mono", label: "Black and white", icon: "contrast" }] }),
    row("slider", "look.matrix.line", "Line thickness", { when: only("matrix"), hide: true, icon: "line_weight", from: 0, to: 4, step: 0.5, unit: "px", subtext: "The line runs along the frame and around every open panel" }),
    row("select", "look.matrix.font", "Font", { when: only("matrix"), hide: true, options: [
      { value: "system", label: "Same as the system", icon: "terminal" }, { value: "pixel", label: "Pixel", icon: "grid_on" }, { value: "caelestia", label: "Google Sans", icon: "text_fields" }] }),
    row("toggle", "look.matrix.dots", "Large text in dots", { when: only("matrix"), hide: true, subtext: "Clock and big numbers" }),

    section("Desktop", only("zen")),
    row("toggle", "look.zen.clock", "Large clock", { when: only("zen"), hide: true }),
    row("slider", "look.zen.scale", "Clock size", { when: [only("zen"), { key: "look.zen.clock", value: true }], hide: true, icon: "format_size", from: 0.4, to: 1.4, step: 0.05, unit: "x", commit: "release" }),
    row("toggle", "look.zen.depth", "Behind the subject of the wallpaper", { when: [only("zen"), { key: "look.zen.clock", value: true }], hide: true }),
    row("toggle", "look.zen.lyrics", "Song line", { when: only("zen"), hide: true, subtext: "The lyrics, or the track if there are none" }),
    row("toggle", "background.visualiser.enabled", "Audio visualiser", { when: only("zen"), hide: true }),

    { type: "custom", comp: "variantReset" }
  ]
}
