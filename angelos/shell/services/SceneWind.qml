// omarchy: заглушка — у оригинала (SceneWind) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var calm: 1
    property var calmTo: 1
    property var climate: 0.35
    property var climateDir: 1
    property var climateTo: 0.35
    property var dir: 1
    property var pulse: 0
    property var seed: 0.5
    property var settled: false
    property var strength: 0
    function gust(size) { return false }
    function hash(n) { return false }
    function noise(x) { return false }
    function weather() { return false }
}
