// omarchy: заглушка — у оригинала (Skin) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var accent: "transparent"
    property var accentText: "transparent"
    property var bigSize: 0
    property var cardRadius: 0
    property var controlHeight: 0
    property var danger: "transparent"
    property var dark: false
    property var font: ""
    property var force: ""
    property var glass: false
    property var hell: false
    property var hover: "transparent"
    property var iconSize: 0
    property var mac: false
    property var macWidgets: false
    property var mono: ""
    property var name: ""
    property var ok: "transparent"
    property var padding: 0
    property var pixel: false
    property var radius: 0
    property var reduceTransparency: false
    property var renderType: 0
    property var separator: "transparent"
    property var settingsSkin: ""
    property var shadow: "transparent"
    property var smallSize: 0
    property var spacing: 0
    property var sunken: "transparent"
    property var surface: "transparent"
    property var surfaceAlt: "transparent"
    property var text: "transparent"
    property var textDim: "transparent"
    property var textFaint: "transparent"
    property var textSize: 0
    property var titleFont: ""
    property var titleSize: 0
    property var warn: "transparent"
    function fontSize(role) { return false }
    function ink(screenName) { return false }
    function mix(a, b, t) { return false }
    function ms(v) { return false }
    function px(n) { return false }
    function title(name) { return false }
}
