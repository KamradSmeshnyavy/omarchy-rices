// omarchy: заглушка — у оригинала (Search) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var _last
    property var _lat2ru
    property var _ru2lat
    property var actions
    property var apps
    property var learned: ({})
    function best(t, vs, extra) { return false }
    function bonuses(q) { return false }
    function callOf(action) { return false }
    function chosen(id) { return false }
    function keyOf(call) { return false }
    function norm(s) { return false }
    function query(text, limit, opts) { return false }
    function row(kind, id, title, sub, icon, s, run, more) { return false }
    function runBind(action) { return false }
    function textScore(t, v) { return false }
    function translit(q) { return false }
    function variants(q) { return false }
}
