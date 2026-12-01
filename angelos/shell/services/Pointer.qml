// omarchy: заглушка — у оригинала (Pointer) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var over: false
    property var screen: ""
    property var source: ""
    property var x: 0
    property var y: 0
    function left(src, screenName) { return false }
    function report(src, screenName, px, py) { return false }
}
