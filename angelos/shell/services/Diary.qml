// omarchy: заглушка — у оригинала (Diary) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var atHand: false
    property var caughtTimes: 0
    property var doc: ({})
    property var file: ""
    property var hidden: false
    property var lastCaught: 0
    property var loadError: ""
    property var loaded: false
    property var openIds
    property var owned: false
    property var pages
    property var pendingMinutes: 0
    property var player
    property var preview: false
    property var readMarks
    property var returningSoon: false
    property var rules
    property var shown
    property var side: ""
    property var startAt: ""
    property var state
    property var thing
    property var thingId: ""
    property var tick: 0
    property var trust: 0
    property var trustStart: 0
    property var unread: 0
    property var walks: false
    property var watching: false
    function awayMinutes() { return false }
    function caught(kind) { return false }
    function close() { return false }
    function goNow() { return false }
    function isOpen(id) { return false }
    function leave(minutes) { return false }
    function listText() { return false }
    function lockText(p) { return false }
    function loseTrust(n) { return false }
    function markRead(id) { return false }
    function minutesBetween() { return false }
    function open(at) { return false }
    function page(id) { return false }
    function planWalk(minutes) { return false }
    function problems(d) { return false }
    function refresh() { return false }
    function resetRead() { return false }
    function resetTrust() { return false }
    function saveData(d) { return false }
    function sayLine(kind, ms) { return false }
    function sees(away) { return false }
    function subtitle() { return false }
    function text(p, key) { return false }
    function title() { return false }
    function written(p, vars) { return false }
}
