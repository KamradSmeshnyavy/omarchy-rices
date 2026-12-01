// omarchy: заглушка — у оригинала (MonoAudio) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var master: ""
    property var on: false
    property var restored: false
    property var twin
    property var twinName: "angelos_mono"
    property var watched
    function isTwin(n) { return false }
    function run(device) { return false }
    function sync() { return false }
}
