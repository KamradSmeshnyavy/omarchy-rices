// omarchy: заглушка — у оригинала (LockStream) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var claimable: false
    property var claims: 0
    property var cycleDay: 0
    property var days: 1
    property var file: ""
    property var fives: 0
    property var followers: 0
    property var lastClaim: ""
    property var lastDay: ""
    property var loaded: false
    property var notified: []
    property var pity4: 0
    property var pity5: 0
    property var rewards
    property var seen: ({})
    property var streak: 0
    property var today: ""
    property var watching: false
    property var wishes: 0
    function appName(w) { return false }
    function baseViewers(d) { return false }
    function claim() { return false }
    function dayKey(d) { return false }
    function kindOf(appId, name) { return false }
    function rollViewers(d) { return false }
    function save() { return false }
    function snapshot() { return false }
    function touch() { return false }
    function wish(dry) { return false }
}
