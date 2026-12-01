// omarchy: заглушка — у оригинала (MetaTap) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var status: "off"
    property var wanted: false
    function coversOutput(w) { return false }
    function tap() { return false }
}
