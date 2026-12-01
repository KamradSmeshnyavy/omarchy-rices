// omarchy: заглушка — у оригинала (Chests) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var affordable: 0
    property var best: 0
    property var cost: 1000000000
    property var count: 0
    property var freeReady: false
    property var open: false
    property var pendingLock: null
    property var results: []
    property var source: ""
    function close() { return false }
    function demo(n) { return false }
    function fromLock(r) { return false }
    function openBest() { return false }
    function openOne() { return false }
    function openTen() { return false }
}
