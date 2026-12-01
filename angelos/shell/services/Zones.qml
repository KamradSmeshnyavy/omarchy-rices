// omarchy: заглушка — у оригинала (Zones) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var parts: ({})
    property var path: ""
    function drop(screen, key) { return false }
    function report(screen, key, edge, px) { return false }
    function write() { return false }
}
