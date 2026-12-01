// omarchy: заглушка — у оригинала (Halo) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var callApp: ""
    property var callMuted: false
    property var callNames
    property var callSince: 0
    property var chat: null
    property var clock: 0
    property var coverFile: ""
    property var coverTurn: 0
    property var coverUrl: ""
    property var dodged: []
    property var flash: null
    property var flashHeld: false
    property var flashNote: null
    property var gameOn: false
    property var hidden: false
    property var hiddenUntil: 0
    property var items: []
    property var notch: 0
    property var pillHeight: 0
    property var rang: null
    property var scale: 0
    property var seenSomewhere: false
    property var skin: ""
    property var strip: 0
    property var takesNotifications: false
    property var weatherWanted: false
    signal openAsked(string screen)
    function callLabel(n) { return false }
    function callMute() { return false }
    function callNodes() { return false }
    function callOpen() { return false }
    function coverFetch() { return false }
    function dodge(name, away) { return false }
    function flashDone() { return false }
    function flashOf(kind, data, ms) { return false }
    function hideFor(ms) { return false }
    function on(name) { return false }
    function openOn(screen) { return false }
    function osdLevel(what) { return false }
    function restoreHidden() { return false }
    function seen(name) { return false }
    function show() { return false }
    function takesOsd(kind, screen) { return false }
    function toastOf(kind, d) { return false }
}
