// omarchy: заглушка — у оригинала (Timers) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var items: []
    property var loaded: false
    property var restTip: null
    signal rang(string head, string body)
    function add(spec) { return false }
    function change(id, fn) { return false }
    function check() { return false }
    function clock(ms) { return false }
    function elapsed(it, now) { return false }
    function find(id) { return false }
    function human(ms) { return false }
    function lap(id) { return false }
    function left(it, now) { return false }
    function parse(text, bareMinutes) { return false }
    function ring(it, now) { return false }
    function set(list) { return false }
    function state(it) { return false }
    function stop(id) { return false }
    function title(it) { return false }
    function toggle(id) { return false }
}
