// omarchy: заглушка — у оригинала (Mission) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var desktopUnder: false
    property var leaveAsked: false
    property var screenName: ""
    property var shown: false
    function _hideWindows() { return false }
    function close() { return false }
    function open(screen) { return false }
    function toggle(screen) { return false }
}
