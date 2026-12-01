// omarchy: заглушка — у оригинала (Cursors) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var _attempt: ""
    property var _listed: false
    property var _pending: false
    property var active: ""
    property var angelStep: 0
    property var busy: false
    property var byCircle: false
    property var catalog: []
    property var circleTheme: ""
    property var demonStep: 0
    property var glitterOk: false
    property var heavenTheme: ""
    property var heavenly
    property var hellOn: false
    property var hellTheme: ""
    property var hellish: []
    property var log: ""
    property var macCursor: false
    property var macInstalled: false
    property var macTheme: ""
    property var mood: ""
    property var other: []
    property var script: ""
    property var serpArrow: false
    property var size: 0
    property var skinArrow: ""
    property var status: ({})
    property var theme: ""
    property var working: ""
    function allowed(t) { return false }
    function apply(themeName, sz) { return false }
    function colors() { return false }
    function entryOf(themeName) { return false }
    function install(id, thenApply) { return false }
    function isHell(themeName) { return false }
    function put(themeName, sz) { return false }
    function recolor() { return false }
    function refresh() { return false }
    function setHell(themeName) { return false }
    function sync() { return false }
    function wanted() { return false }
}
