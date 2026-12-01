// omarchy: заглушка — у оригинала (Serp) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var accent: "transparent"
    property var angelPalette
    property var awake: false
    property var barGap: 0
    property var barHeight: 0
    property var barPill: 0
    property var base: "transparent"
    property var blue: "transparent"
    property var blurOn: false
    property var cardFill: "transparent"
    property var cfg: ({ "glassTint": 0, "radius": 0 })
    property var crust: "transparent"
    property var font: ""
    property var glassOn: false
    property var green: "transparent"
    property var ground: "transparent"
    property var haloFloat: false
    property var hell: false
    property var hellPalette
    property var hover: "transparent"
    property var iconSize: 0
    property var isCircle: false
    property var line: "transparent"
    property var mantle: "transparent"
    property var mauve: "transparent"
    property var mediaAt: 0
    property var mediaNow: 0
    property var mediaPlaying: false
    property var mediaPos: 0
    property var mediaTick: 0
    property var mediaUsers: 0
    property var normal: 250
    property var notifsClearing: false
    property var on: false
    property var overlay: "transparent"
    property var pal
    property var paletteIds
    property var palettes: ({})
    property var panel: ""
    property var panelScreen: ""
    property var panelTab: ""
    property var peach: "transparent"
    property var pink: "transparent"
    property var quick: 150
    property var radius: 0
    property var radiusSmall: 0
    property var red: "transparent"
    property var s: 0
    property var selected: "transparent"
    property var settingsOpen: false
    property var settingsPage: "theme"
    property var slow: 400
    property var smallSize: 0
    property var solid: "transparent"
    property var subtext: "transparent"
    property var subtext0: "transparent"
    property var subtext1: "transparent"
    property var surface0: "transparent"
    property var surface1: "transparent"
    property var surface2: "transparent"
    property var teal: "transparent"
    property var text: "transparent"
    property var textSize: 0
    property var wallAccent: "transparent"
    property var wallDrawn: ({})
    property var wallFile: ""
    property var wallPalette
    property var widgetFaces: []
    property var yellow: "transparent"
    property var zoneNow: -1
    signal devicesToggled(string screen)
    signal trayToggled(string screen)
    function clearNotifs() { return false }
    function closePanel() { return false }
    function fontOk(f) { return false }
    function isOpen(kind, screenName) { return false }
    function lift(c, l) { return false }
    function mediaRead(force) { return false }
    function noteWallDrawn(screen, on) { return false }
    function openPanel(kind, screenName, tab) { return false }
    function paletteOf(id) { return false }
    function px(v) { return false }
    function setSkin(s) { return false }
    function togglePanel(kind, screenName, tab) { return false }
    function wallsDrawn(screens) { return false }
}
