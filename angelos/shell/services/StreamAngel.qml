// omarchy: заглушка — у оригинала (StreamAngel) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var always: false
    property var castOpen: false
    property var command
    property var db: -100
    property var enabled: false
    property var error: ""
    property var hidden: false
    property var inputs: []
    property var level: 0
    property var live: false
    property var niriKeys: false
    property var niriRead: false
    property var obsLive: false
    property var obsUp: false
    property var preview: false
    property var screen
    property var shown: false
    property var talking: false
    property var threshold: 0
    property var using: ""
    property var view: ""
    property var wantKeys: false
    function set(mode) { return false }
    function syncKeys() { return false }
}
