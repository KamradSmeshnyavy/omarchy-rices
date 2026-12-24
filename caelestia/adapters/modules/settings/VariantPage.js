.pragma library
// caelestia: страница «Вариант» окна настроек — сам вариант и то, чем его подстраивают: бар, рамка, свои части.
// Изменения запоминаются для каждого варианта отдельно (backend Customizer, apply variant).

function only(v) { return { key: "look.variant", value: v } }
function not(v) { return { key: "look.variant", not: v } }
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
    row("select", "bar.position", "Where the bar is", { when: not("notch"), hide: true, options: [LEFT, RIGHT, TOP, BOTTOM] }),
    row("select", "bar.position", "Where the bar is", { when: only("notch"), hide: true, subtext: "At the bottom it is a dock; the top is taken by the island", options: [BOTTOM, LEFT, RIGHT] }),
    row("slider", "bar.size", "Bar thickness", { icon: "width", from: 24, to: 64, step: 1, unit: "px", commit: "release" }),
    row("toggle", "bar.persistent", "Always visible", { subtext: "Off, the bar slides out when the pointer reaches its edge" }),
    row("toggle", "bar.apps.enabled", "Apps in the bar", { subtext: "Pinned and running" }),
    row("select", "bar.workspaces.display", "Workspaces look like", { options: [
      { value: "shapes", label: "Shapes", icon: "category" }, { value: "numbers", label: "Numbers", icon: "pin" }] }),
    row("toggle", "bar.clock.enabled", "Clock in the bar"),
    row("toggle", "bar.clock.showDate", "Date next to the clock", { when: { key: "bar.clock.enabled", value: true } }),
    { type: "nav", icon: "dock_to_bottom", label: "Everything about the bar", subtext: "Order of the items, tray, status icons, scrolling", page: "taskbar" },

    section("Frame"),
    row("slider", "border.thickness", "Frame thickness", { icon: "border_outer", from: 0, to: 30, step: 1, unit: "px", subtext: "0 is no frame" }),
    row("slider", "border.rounding", "Rounding of the frame and panels", { icon: "rounded_corner", from: 0, to: 48, step: 1, unit: "px" }),
    row("slider", "appearance.scale.rounding", "Rounding of cards and buttons", { icon: "crop_square", from: 0, to: 1.5, step: 0.05, unit: "x", commit: "release" }),
    row("slider", "border.smoothing", "How softly panels flow out", { icon: "join", from: 2, to: 40, step: 1, unit: "px" }),
    row("toggle", "appearance.shadow", "Shadow"),

    section("Glass", only("glass")),
    row("slider", "glass.opacity", "Opacity", { when: only("glass"), hide: true, icon: "opacity", from: 0.3, to: 1, step: 0.01, unit: "%" }),
    row("select", "glass.tone", "Tone", { when: only("glass"), hide: true, options: [
      { value: "milk", label: "Frosted", icon: "ac_unit" }, { value: "clear", label: "Clear", icon: "circle" }, { value: "smoke", label: "Smoked", icon: "dark_mode" }] }),
    row("slider", "glass.lensFrost", "Frost", { when: only("glass"), hide: true, icon: "blur_on", from: 0, to: 1, step: 0.05, unit: "%" }),
    row("slider", "glass.refraction", "Refraction", { when: only("glass"), hide: true, icon: "lens_blur", from: 0, to: 2, step: 0.05, unit: "x" }),

    section("Island", only("notch")),
    row("toggle", "look.island.media", "Music", { when: only("notch"), hide: true, subtext: "The track while something is playing" }),
    row("toggle", "look.island.timer", "Timer", { when: only("notch"), hide: true, subtext: "Time left of the timer or the focus session" }),
    row("toggle", "look.island.notes", "Notifications", { when: only("notch"), hide: true, subtext: "Off, they come as ordinary cards" }),

    section("Desktop", only("zen")),
    row("toggle", "look.zen.clock", "Large clock", { when: only("zen"), hide: true }),
    row("slider", "look.zen.scale", "Clock size", { when: [only("zen"), { key: "look.zen.clock", value: true }], hide: true, icon: "format_size", from: 0.4, to: 1.4, step: 0.05, unit: "x", commit: "release" }),
    row("toggle", "look.zen.depth", "Behind the subject of the wallpaper", { when: [only("zen"), { key: "look.zen.clock", value: true }], hide: true }),
    row("toggle", "look.zen.lyrics", "Song line", { when: only("zen"), hide: true, subtext: "The lyrics, or the track if there are none" }),
    row("toggle", "background.visualiser.enabled", "Audio visualiser", { when: only("zen"), hide: true }),

    { type: "custom", comp: "variantReset" }
  ]
}
