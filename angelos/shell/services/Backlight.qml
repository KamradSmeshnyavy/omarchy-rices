// omarchy: заглушка — у оригинала (Backlight) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var _want: -1
    property var available: false
    property var dev
    property var kbd: 0
    property var kbdAvailable: false
    property var kbdDev
    property var kbdMax: 0
    property var level: 0
    property var max: 0
    property var raw: 0
    property var sys: ""
    signal changed(string kind)
    function dim() { return false }
    function down() { return false }
    function kbdCycle() { return false }
    function logind(args) { return false }
    function set(l, quiet) { return false }
    function setKbd(v, quiet) { return false }
    function step(d) { return false }
    function toRaw(l) { return false }
    function undim() { return false }
    function up() { return false }
}
