// omarchy: заглушка — у оригинала (Minimize) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var _flightN: 0
    property var _loaded: false
    property var _queue: []
    property var _to: ({})
    property var builtin: true
    property var canFly: false
    property var dir: ""
    property var dockEdge: ({})
    property var dockSlots: ({})
    property var dockZone: ({})
    property var effect: ""
    property var flightMs: 0
    property var flights: []
    property var flying
    property var hidden: ({})
    property var hiddenWindows
    property var hookLib: ""
    property var lastDesk: ({})
    property var order: []
    property var origin: ({})
    property var shots: ({})
    property var socketPath: ""
    property var stateFile: ""
    property var windows: []
    signal requested(int wid, string source)
    signal slotsWanted(string output)
    function _away(q) { return false }
    function _next() { return false }
    function _restoreNow(id) { return false }
    function _setTo(id, ws) { return false }
    function currentDesk(output) { return false }
    function fly(id, output, rect, back) { return false }
    function forget(id) { return false }
    function fromApp(line) { return false }
    function fromNiri(id, output, rect, snapshot) { return false }
    function hiddenOf(appId) { return false }
    function hiddenOn(output) { return false }
    function hide(id) { return false }
    function isAppHidden(w) { return false }
    function isMinimized(w) { return false }
    function landed(key) { return false }
    function minimize(id) { return false }
    function noteDesks() { return false }
    function outputOf(w) { return false }
    function rectOf(w, output) { return false }
    function request(wid, source) { return false }
    function restore(id, instant, output) { return false }
    function restoreAll() { return false }
    function slotOf(output, id) { return false }
    function tidy() { return false }
    function tiledPos(w, s) { return false }
    function unhide(appId, focusId, output) { return false }
    function wsOf(w) { return false }
}
