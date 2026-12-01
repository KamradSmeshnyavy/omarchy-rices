// omarchy: заглушка — у оригинала (KeyCast) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var _fw
    property var _n: 0
    property var command
    property var drum: false
    property var error: ""
    property var items: []
    property var on: false
    property var polkitOpen: false
    property var promptWindow: false
    property var secret: false
    property var secretFields: 0
    property var shellSecret: false
    signal tapped(string side)
    function _add(text, kind) { return false }
    function _tell() { return false }
    function toggle() { return false }
}
