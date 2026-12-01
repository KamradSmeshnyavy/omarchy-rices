// omarchy: заглушка — у оригинала (Tour) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var _items: ({})
    property var active
    property var current
    property var launcherKeys: ""
    property var macKeys: false
    property var needs: ({})
    property var revision: 0
    property var running: false
    property var screen: ""
    property var step: 0
    property var steps
    function back() { return false }
    function keysFor(does, fallback) { return false }
    function next() { return false }
    function register(key, item, window) { return false }
    function screenOf(e) { return false }
    function start(where) { return false }
    function stop() { return false }
    function target(key) { return false }
    function unregister(key, item) { return false }
}
