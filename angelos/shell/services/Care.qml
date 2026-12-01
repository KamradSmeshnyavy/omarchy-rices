// omarchy: заглушка — у оригинала (Care) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var authError: ""
    property var checks
    property var chosenBytes: 0
    property var extraChecks: []
    property var finished: false
    property var freed: 0
    property var gameBusy: false
    property var gameResult: null
    property var games: null
    property var gamesScanning: false
    property var items
    property var lang: ""
    property var lastScan: 0
    property var needsRoot: false
    property var picked: ({})
    property var progress: ({})
    property var rebar: null
    property var report: null
    property var running: false
    property var scanning: false
    property var score: 0
    function callHelper(text) { return false }
    function gameFix(args) { return false }
    function gameScan() { return false }
    function gameSetup() { return false }
    function isPicked(id) { return false }
    function open() { return false }
    function pick(id, on) { return false }
    function rebarWarn() { return false }
    function scan() { return false }
    function size(n) { return false }
    function start() { return false }
}
