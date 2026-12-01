// omarchy: заглушка — у оригинала (Notifs) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var afterUnlock: null
    property var history: []
    property var historyFile: ""
    property var hushText: ""
    property var live: ({})
    property var popupTarget
    property var popups: []
    property var replyTo: null
    property var unread: 0
    signal arrived(var info)
    function appWindow(n) { return false }
    function canOpen(n) { return false }
    function clearHistory() { return false }
    function close(n) { return false }
    function dismissPopup(n) { return false }
    function iconFor(n) { return false }
    function isScreenshot(info) { return false }
    function markRead() { return false }
    function menuFor(n) { return false }
    function open(n) { return false }
    function openEntry(h) { return false }
    function openLink(url) { return false }
    function popupScreen(haloScreens, focused) { return false }
    function privateOnAir(n) { return false }
    function removeHistory(id) { return false }
    function reply(n, text) { return false }
    function replyHint(n) { return false }
    function safeMarkup(text) { return false }
    function same(a, b) { return false }
    function save() { return false }
    function shownBody(n) { return false }
    function shownSummary(n) { return false }
}
