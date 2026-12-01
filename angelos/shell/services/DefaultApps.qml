// omarchy: заглушка — у оригинала (DefaultApps) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var busy: false
    property var categories
    property var data: ({})
    property var log: ""
    function refresh() { return false }
    function set(category, id) { return false }
}
