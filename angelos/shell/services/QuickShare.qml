// omarchy: заглушка — у оригинала (QuickShare) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var alias: ""
    property var busy: ""
    property var crashes: 0
    property var devices: ({})
    property var fingerprint: ""
    property var hostName: ""
    property var incoming: null
    property var jobSerial: 0
    property var jobs: ({})
    property var kdcState: ""
    property var myIp: ""
    property var nearby
    property var payload: []
    property var payloadText: ""
    property var port: ""
    property var ready: false
    property var receiving: false
    property var saveDir: ""
    property var sheetOpen: false
    property var startedAt: 0
    property var stopping: false
    property var wanted: false
    function addAddress(addr) { return false }
    function answer(id, accept) { return false }
    function cancel(job) { return false }
    function close() { return false }
    function command(obj) { return false }
    function esc(t) { return false }
    function isTrusted(fp) { return false }
    function jobFor(fp) { return false }
    function notify(title, body, actions, onAction, within) { return false }
    function onEvent(ev) { return false }
    function pushConfig() { return false }
    function restart() { return false }
    function reveal(paths) { return false }
    function scan() { return false }
    function sendTo(fp) { return false }
    function share(paths, text) { return false }
    function size(n) { return false }
    function trust(dev, on) { return false }
}
