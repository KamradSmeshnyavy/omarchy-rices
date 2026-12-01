// omarchy: заглушка — у оригинала (PopupManager) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var active: null
    property var dismissed: null
    property var dismissedAt: 0
    property var lazy: []
    property var registered: []
    function barPressed() { return false }
    function close(popup) { return false }
    function registerLazy(popup) { return false }
    function registerPopup(popup) { return false }
    function showPanel(name, output) { return false }
    function toggle(popup) { return false }
    function unregisterLazy(popup) { return false }
    function unregisterPopup(popup) { return false }
}
