// omarchy: заглушка — у оригинала (GameDebug) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var allowed: false
    property var core
    property var coreOn: false
    property var coreUrl: ""
    property var dir: ""
    property var fetched: false
    property var hasCore: false
    property var log: ""
    property var open: false
    property var shown: false
    property var skin: ""
    property var tab: "state"
    property var wantsFetch: false
    property var windowUrl: ""
    function command(line) { return false }
    function note(s) { return false }
    function probe() { return false }
    function toggle() { return false }
}
