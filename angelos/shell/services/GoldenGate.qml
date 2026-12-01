// omarchy: заглушка — у оригинала (GoldenGate) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var _probed: ({})
    property var _probing: null
    property var _wallKey: ""
    property var _wantDefault: false
    property var _watched: ""
    property var accent: "transparent"
    property var accentText: "#ffffff"
    property var barGlass: "transparent"
    property var barHeight: 0
    property var barLight: ({})
    property var barWalls
    property var blurOn: false
    property var choices
    property var chosen: false
    property var contentBg: "transparent"
    property var controlBg: "transparent"
    property var dark: false
    property var dockEdge: ""
    property var font: ""
    property var fontsTried: []
    property var gameMode: false
    property var glassEdge: "transparent"
    property var glassFill: "transparent"
    property var glassFx: false
    property var glassHighlight: "transparent"
    property var groupBg: "transparent"
    property var haloInBar: false
    property var haloPill: 0
    property var hell: false
    property var hookInstalled: false
    property var hoverBg: "transparent"
    property var iconSize: 0
    property var islandGap: 0
    property var islandHeight: 0
    property var islands: false
    property var label: "transparent"
    property var lightRims
    property var lights
    property var limits
    property var live: false
    property var menuPad: 0
    property var menuRadius: 0
    property var menuRow: 0
    property var monoFont: ""
    property var morphHandler: null
    property var on: false
    property var overviewZoom: 0.5
    property var panel: ""
    property var panelRadius: 0
    property var panelScreen: ""
    property var reduceTransparency: false
    property var s: 0
    property var secondaryLabel: "transparent"
    property var separator: "transparent"
    property var shadow: "transparent"
    property var sidebarBg: "transparent"
    property var smallSize: 0
    property var tertiaryLabel: "transparent"
    property var textSize: 0
    property var themeKeys
    property var tint: 0
    property var wallTheme: ""
    property var walls: ({})
    property var windowBg: "transparent"
    property var windowRadius: 16
    function _same(a, b) { return false }
    function _set(w) { return false }
    function arrive() { return false }
    function barBand(screenName) { return false }
    function barInk(screenName) { return false }
    function closePanel() { return false }
    function giveBackWallpaper() { return false }
    function glass(extra) { return false }
    function openPanel(kind, screenName) { return false }
    function ours(p) { return false }
    function probeNext() { return false }
    function putWallpaper() { return false }
    function px(v) { return false }
    function resetTheme() { return false }
    function sanitize() { return false }
    function setSkin(s) { return false }
    function swapWalls() { return false }
    function togglePanel(kind, screenName) { return false }
}
