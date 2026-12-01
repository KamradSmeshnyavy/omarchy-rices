// omarchy: заглушка — у оригинала (SceneDepthText) это часть angelOS вне порта; переопределить в adapters/
import QtQuick
import Quickshell

Item {
    property var accent: "transparent"
    property var backdrop: 0.5
    property var canvasSize
    property var color: "transparent"
    property var cutFonts
    property var cutout: false
    property var fixed: ({})
    property var k: 1
    property var look: "neon"
    property var neonFx: 50
    property var pad: 6
    property var palette: []
    property var picked
    property var reflectionSource
    property var s: 0
    property var shadow: "transparent"
    property var styleIndex: 0
    property var text: ""
    property var textureFrom
    property var textureSource
    property var textured: true
    property var themeDark: false
    property var time: 0
    property var w: 0
    function charHash(i) { return false }
    function contrast(a, b) { return false }
    function inkOn(c) { return false }
    function lin(c) { return false }
    function luma(c) { return false }
    function nearest(want) { return false }
}
