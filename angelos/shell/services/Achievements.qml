// omarchy: заглушка — у оригинала (Achievements) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var _badCond: ({})
    property var _customCount: -1
    property var _times: ({})
    property var active: false
    property var canShow: false
    property var condVars
    property var counts
    property var current: null
    property var doc: ({})
    property var earned: 0
    property var eventIds
    property var events
    property var feats
    property var file: ""
    property var fns
    property var fromPlugins
    property var got
    property var kindsSeen
    property var list
    property var loadError: ""
    property var loaded: false
    property var mute: 0
    property var own
    property var queue: []
    property var startedAt: 0
    property var tiers
    property var total: 0
    function _stamp(name, n) { return false }
    function announce(a, hell) { return false }
    function announceDiary(pages, hell) { return false }
    function changedByHand() { return false }
    function check() { return false }
    function condError(expr) { return false }
    function count(event) { return false }
    function ctx() { return false }
    function descOf(a) { return false }
    function eventLabel(id) { return false }
    function find(id) { return false }
    function giverOf(item) { return false }
    function grant(id, quiet) { return false }
    function has(id) { return false }
    function itemEarned(item) { return false }
    function kinds(event) { return false }
    function knownEvent(on) { return false }
    function listText() { return false }
    function met(a, vars) { return false }
    function nameOf(a) { return false }
    function note(event, key, times) { return false }
    function pluginAchieve(pid, aid) { return false }
    function pluginProgress(pid, aid, n) { return false }
    function problems(d) { return false }
    function progress(a) { return false }
    function pump() { return false }
    function resetAll() { return false }
    function resetCounts() { return false }
    function revoke(id) { return false }
    function saveData(d) { return false }
    function settled() { return false }
    function shown() { return false }
    function simulate(event, key, times) { return false }
    function status() { return false }
    function streak(event, sec) { return false }
    function tierName(n) { return false }
}
