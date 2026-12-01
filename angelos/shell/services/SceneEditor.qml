// omarchy: заглушка — у оригинала (SceneEditor) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var allowed: false
    property var claude: false
    property var dir: ""
    property var hasWindow: true
    property var open: false
    property var picture: ""
    property var shown: false
    property var windowUrl: ""
    signal asked(string picture)
    function close() { return false }
    function command(line) { return false }
    function edit(path) { return false }
    function probe() { return false }
}
