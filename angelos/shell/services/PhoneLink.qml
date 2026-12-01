// omarchy: заглушка — у оригинала (PhoneLink) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var adb: ({})
    property var apps: []
    property var call: null
    property var camDevice: ""
    property var device: null
    property var hasKdc: false
    property var linked: false
    property var log: ""
    property var notifications: []
    property var open: false
    property var scrcpy: false
    property var sessions: []
    property var thread: null
    property var threads: []
    property var wanted: false
    function running(key) { return false }
    function send(c) { return false }
    function setupCamera() { return false }
    function show() { return false }
    function toggle() { return false }
}
