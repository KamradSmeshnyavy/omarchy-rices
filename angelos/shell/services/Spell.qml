// omarchy: заглушка — у оригинала (Spell) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var _id: 0
    property var _queue: []
    property var _unsent: []
    property var _waiting: ({})
    property var active
    property var catalog: []
    property var engine: true
    property var epoch: 0
    property var error: ""
    property var installed: []
    property var loaded: false
    property var off
    property var on: false
    property var ready: false
    property var script: ""
    property var working: ({})
    function _ask(req, cb) { return false }
    function _pump() { return false }
    function _run(what, code) { return false }
    function check(text, cb) { return false }
    function forget(word) { return false }
    function install(code) { return false }
    function ipc(line) { return false }
    function learn(word) { return false }
    function refresh() { return false }
    function remove(code) { return false }
    function setOn(code, on) { return false }
    function suggest(word, cb) { return false }
    function title(d) { return false }
    function want() { return false }
}
