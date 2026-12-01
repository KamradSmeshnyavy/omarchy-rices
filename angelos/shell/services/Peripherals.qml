// omarchy: заглушка — у оригинала (Peripherals) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var _fullTold: ({})
    property var _phases: ""
    property var _told: ({})
    property var all
    property var any: false
    property var askCommand
    property var asking: false
    property var denied: 0
    property var fake: ""
    property var fromUPower
    property var graceMs: 600000
    property var grantLog: ""
    property var iconDir: ""
    property var kindIcons
    property var kinds
    property var live
    property var memory: ({})
    property var now: 0
    property var palettes
    property var polledAt: 0
    property var probed: []
    property var shown
    property var silent: false
    property var stops
    property var testing: false
    property var tools: ({})
    signal lowReached(var device, string level)
    function check() { return false }
    function demo(percent) { return false }
    function forget(id) { return false }
    function grant() { return false }
    function ipc(line) { return false }
    function kindIcon(kind) { return false }
    function kindLabel(kind) { return false }
    function move(id, by) { return false }
    function phases(t) { return false }
    function refresh() { return false }
    function setHidden(id, hide) { return false }
    function setKind(id, kind) { return false }
    function setName(id, name) { return false }
    function slug(s) { return false }
    function statusText(d) { return false }
    function stopsOf(palette, realm) { return false }
    function upKind(t) { return false }
}
