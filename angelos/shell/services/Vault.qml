// omarchy: заглушка — у оригинала (Vault) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var _again: false
    property var _job: null
    property var _jobs: []
    property var _listAgain: false
    property var _openWanted: false
    property var backends: []
    property var busy: ""
    property var closed
    property var context: ""
    property var discreet: false
    property var enabled: false
    property var env
    property var error: ""
    property var errors: ({})
    property var installed
    property var items: []
    property var listed: false
    property var listing: false
    property var loaded: false
    property var managerBackends
    property var managerPluginDirs
    property var managerPlugins
    property var mine: []
    property var open
    property var prefixes
    property var probedAt: 0
    property var script: ""
    property var sessions: ({})
    property var tick: 0
    property var told: ""
    property var unset
    property var usedAt: 0
    property var wanted: ""
    function _opened(id, res) { return false }
    function _saved(id, mode) { return false }
    function act(args, done, typed) { return false }
    function asks(id) { return false }
    function backend(id) { return false }
    function copy(item, field) { return false }
    function find(q, limit) { return false }
    function fits(it, where) { return false }
    function forget(id) { return false }
    function ipc(line) { return false }
    function list() { return false }
    function lock(onlyMine) { return false }
    function mask(text) { return false }
    function match(query) { return false }
    function openSaved() { return false }
    function openSettings() { return false }
    function pump() { return false }
    function refresh() { return false }
    function remember(id, password, pin) { return false }
    function rows(q) { return false }
    function say(title, body) { return false }
    function setup(id, what) { return false }
    function sync() { return false }
    function touch() { return false }
    function unlock(id, password) { return false }
    function wantsPassword(id) { return false }
}
