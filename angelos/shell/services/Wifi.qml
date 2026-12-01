// omarchy: заглушка — у оригинала (Wifi) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var available: false
    property var connected
    property var connectivityText: ""
    property var devices
    property var enabled: false
    property var hardwareEnabled: false
    property var hasWifi: false
    property var lastError: ""
    property var networks: []
    property var online: false
    property var pending: ""
    property var scanners: 0
    property var serviceActive: false
    property var serviceInstalled: false
    property var strength: 0
    property var wifiDevice
    property var wiredDevice
    function bars(s) { return false }
    function connect(n, psk) { return false }
    function disconnect(n) { return false }
    function forget(n) { return false }
    function needsPassword(n) { return false }
    function secured(n) { return false }
    function securityName(n) { return false }
    function setEnabled(on) { return false }
    function startService() { return false }
}
