// omarchy: заглушка — у оригинала (MacGlass) это часть angelOS вне порта; переопределить в adapters/
import QtQuick
import Quickshell

Item {
    property var bevel: 0
    property var content
    property var fill: "transparent"
    property var highlight: true
    property var radius: 0
    property var refraction: 1
    property var shadow: true
    property var shadowSize: 0
    property var shadowY: 0
}
