// omarchy: заглушка — у оригинала (Wellbeing) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var _askedAt: 0
    property var _awaySince: 0
    property var _dirty: false
    property var _eyes: 0
    property var _last: 0
    property var _limitDay: ""
    property var _limitNext: 0
    property var _move: 0
    property var _pending: ""
    property var _ticks: 0
    property var _water: 0
    property var angelHere: false
    property var asking: ""
    property var cfg
    property var counting: false
    property var days: ({})
    property var here: false
    property var kinds
    property var loaded: false
    property var path: ""
    property var quietWhy: ""
    property var ready: false
    property var rev: 0
    property var todaySeconds: 0
    property var waterToday: 0
    function _presence() { return false }
    function add(dt) { return false }
    function answer(kind, id) { return false }
    function appName(id) { return false }
    function average(n) { return false }
    function buttons(kind) { return false }
    function check() { return false }
    function clear() { return false }
    function day(key) { return false }
    function dayKey(d) { return false }
    function drink() { return false }
    function dueIn(kind) { return false }
    function every(kind) { return false }
    function fmt(s) { return false }
    function hours(key) { return false }
    function lastDays(n) { return false }
    function lines(kind) { return false }
    function remind(kind, forced) { return false }
    function restTaken(kind) { return false }
    function restTip() { return false }
    function save() { return false }
    function setUsed(kind, v) { return false }
    function status() { return false }
    function text(kind) { return false }
    function tick() { return false }
    function title(kind) { return false }
    function topApps(key, n) { return false }
    function undrink() { return false }
    function used(kind) { return false }
}
