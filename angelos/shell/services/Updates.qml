// omarchy: заглушка — у оригинала (Updates) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var _afterFailure: false
    property var _lastSay: ""
    property var _mode: ""
    property var _paperSettled: false
    property var _pending: null
    property var _qtTold: ""
    property var _shellChanged: false
    property var _snapshot: false
    property var _systemQt: false
    property var ahead: 0
    property var askRestart: false
    property var available: false
    property var backupDir: ""
    property var behind: 0
    property var blocked: false
    property var bornAt: 0
    property var branch: ""
    property var busy: false
    property var canRestore: false
    property var conflicts: []
    property var dirty: 0
    property var error: ""
    property var failedStage: ""
    property var failedUpdate: false
    property var failure: ""
    property var found: ""
    property var incoming: []
    property var landed: 0
    property var lastRun: ""
    property var lastStatus: ""
    property var log: []
    property var logTotal: 0
    property var managedDir: ""
    property var needsRestart: false
    property var paperForced: false
    property var paperNotes
    property var paperShown: false
    property var qtMismatch: ""
    property var release: null
    property var remote: ""
    property var repo: ""
    property var restored: false
    property var script: ""
    property var scriptEnv
    property var state: "idle"
    property var systemPackages: -1
    property var trusted: true
    property var upstream: ""
    function addLog(line) { return false }
    function check() { return false }
    function checkError(v) { return false }
    function clean(line) { return false }
    function clone() { return false }
    function failureText(stage, msg) { return false }
    function find() { return false }
    function maybeNotify() { return false }
    function nextStep(stage) { return false }
    function putPaperAway() { return false }
    function readLast() { return false }
    function restartLater() { return false }
    function restartShell() { return false }
    function restore() { return false }
    function runsFilesOf(dir) { return false }
    function stageText(stage) { return false }
    function update() { return false }
}
