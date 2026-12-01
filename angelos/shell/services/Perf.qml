// omarchy: заглушка — у оригинала (Perf) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var _frames: ({})
    property var _hooks: []
    property var _since: 0
    property var _spawns: ({})
    property var builtin
    property var guards: []
    property var sampling: false
    function addWindow(guard) { return false }
    function at(where) { return false }
    function collect() { return false }
    function dropWindow(guard) { return false }
    function kidsOf(o) { return false }
    function own(t) { return false }
    function report() { return false }
    function screenOf(o) { return false }
    function shown(win) { return false }
    function snapshot() { return false }
    function start(seconds) { return false }
    function stop() { return false }
    function typeName(o) { return false }
    function walk(visit) { return false }
    function winName(win) { return false }
    function windowsNow() { return false }
}
