// omarchy: заглушка — у оригинала (SystemInfo) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var gear: []
    property var gearCatalog: []
    property var gearMine
    property var gearThreshold: 100
    property var info: ({})
    property var powerProfile: ""
    function refresh() { return false }
    function saveGear(rows) { return false }
}
