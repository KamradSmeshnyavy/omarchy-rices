// omarchy: заглушка — у оригинала (Keybinds) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var angelosActions
    property var binds: []
    property var busy: false
    property var catalog
    property var failed: false
    property var file: ""
    property var ipc: "qs -c angelos ipc call angelos "
    property var loaded: false
    property var log: ""
    property var modNames
    property var niriActions
    property var niriNames
    property var profile: ""
    property var scanNames
    property var sections: []
    property var theme: ""
    function appFor(argv) { return false }
    function apply(ops) { return false }
    function args(action) { return false }
    function bindFor(key, exceptId) { return false }
    function compose(m, key) { return false }
    function describe(b) { return false }
    function isModifier(e) { return false }
    function keyName(e) { return false }
    function mods(e) { return false }
    function normKey(key) { return false }
    function pretty(key) { return false }
    function refresh() { return false }
}
