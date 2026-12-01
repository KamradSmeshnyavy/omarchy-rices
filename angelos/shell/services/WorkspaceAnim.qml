// omarchy: заглушка — у оригинала (WorkspaceAnim) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var busy: false
    property var captured: false
    property var current: ({ "id": "instant" })
    property var fxMs: 0
    property var legacy
    property var log: ""
    property var niriMs: 0
    property var niriPreset: ""
    property var niriSpeed: 1
    property var niriStale: false
    property var readDone: false
    property var routeSynced: false
    property var routed: false
    property var runtimeDir: ""
    property var slideMs: 0
    property var slowdown: 1
    property var socketPath: ""
    property var socketReady: false
    property var speed: 0
    property var styles
    signal captureRequested(string screen, string target, int dir)
    function go(target) { return false }
    function goDesk(ws) { return false }
    function niriAct(target) { return false }
    function pick(id) { return false }
    function preview(screen) { return false }
    function reapply() { return false }
    function refresh() { return false }
    function speedSynced(s) { return false }
    function stepDesk(output, up) { return false }
    function syncRoute() { return false }
    function wantsRoute(s) { return false }
    function write(s, route) { return false }
}
