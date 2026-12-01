// omarchy: заглушка — у оригинала (SerpSidebarPanel) это часть angelOS вне порта; переопределить в adapters/
import QtQuick
import Quickshell

Item {
    property var along: 0
    property var edge: "right"
    property var gap: 0
    property var host: null
    property var island
    property var pad: 0
    property var screenName: ""
    property var settingsSkin: "goldengate"
    property var slideAt: 0
    property var toggles: []
    property var vertical: false
    function lucide(t) { return false }
}
