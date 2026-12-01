// omarchy: заглушка — у оригинала (Bt) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var adapter
    property var available: false
    property var blocked: false
    property var connectedDevices
    property var devices
    property var discovering: false
    property var enabled: false
    property var hardBlocked: false
    property var lastError: ""
    property var nearby
    property var paired: []
    property var pairingDevice: null
    property var request: null
    property var rfBlocked: false
    property var serviceActive: false
    property var serviceInstalled: false
    property var users: 0
    property var wantOn: false
    function answer(ok, pin) { return false }
    function forget(d) { return false }
    function iconFor(d) { return false }
    function pair(d) { return false }
    function scan(on) { return false }
    function setEnabled(on) { return false }
    function startService() { return false }
    function toggleConnect(d) { return false }
}
