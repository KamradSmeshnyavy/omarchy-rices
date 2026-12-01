// omarchy: заглушка — у оригинала (Owner) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var admin: ""
    property var check: ""
    property var checkRepo: ""
    property var dir: ""
    property var enabled: false
    property var fetchNote: ""
    property var fetching: false
    property var hasDir: false
    property var hasMarker: false
    property var jobs
    property var login: ""
    property var markerPath: ""
    property var remote: ""
    property var verified: false
    signal refreshed
    function fetchTools() { return false }
    function recheck() { return false }
    function refresh() { return false }
}
