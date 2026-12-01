// omarchy: заглушка — у оригинала (AppDuck) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var _from: 1
    property var _t0: 0
    property var curve: 2.5
    property var downMs: 450
    property var enabled: false
    property var level: 1
    property var live: false
    property var maxMs: 25000
    property var phase: ""
    property var saved: ({})
    property var stateFile: ""
    property var upMs: 3500
    function _apply() { return false }
    function _start(p) { return false }
    function _step() { return false }
    function _write() { return false }
    function duck() { return false }
    function release() { return false }
}
