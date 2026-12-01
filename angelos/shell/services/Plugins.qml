// omarchy: заглушка — у оригинала (Plugins) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var _all: []
    property var _ctx: ({})
    property var _removedKey: ""
    property var barWidgets: []
    property var bundledDir: ""
    property var currentTheme: ""
    property var desktopWidgets: []
    property var enabledIds: ""
    property var enabledPlugins: []
    property var launcherProviders
    property var loadDirs: ({})
    property var menuComponents
    property var menuEntries: []
    property var plugins: []
    property var removed: []
    property var retired
    property var scanning: false
    property var services
    property var settingsPages
    property var sidebarWidgets
    property var themeNames
    property var trashDir: ""
    property var userDir: ""
    signal created(string id, bool ok)
    signal moveFailed(string why)
    function _move(from, to) { return false }
    function _split() { return false }
    function byId(id) { return false }
    function context(p) { return false }
    function create(id, name) { return false }
    function erase(entry) { return false }
    function isCore(p) { return false }
    function isEnabled(p) { return false }
    function isRemoved(id) { return false }
    function reload() { return false }
    function remove(id) { return false }
    function restore(entry) { return false }
    function run(entry) { return false }
    function saveSettings(id, obj) { return false }
    function setEnabled(id, on) { return false }
    function setLoadDir(id, dir) { return false }
    function settingsOf(id) { return false }
    function supportsCurrent(p) { return false }
    function themeKind(p) { return false }
    function themeLabel(p) { return false }
    function themeWarning(p) { return false }
    function themesOf(p) { return false }
    function url(p, rel) { return false }
}
