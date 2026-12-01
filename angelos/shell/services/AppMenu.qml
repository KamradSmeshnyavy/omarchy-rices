// omarchy: заглушка — у оригинала (AppMenu) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var _queue: []
    property var aboutApp: null
    property var aboutRe
    property var appId: ""
    property var appName: ""
    property var current: false
    property var entry
    property var filesEntry
    property var menus
    property var pid: 0
    property var prefsRe
    property var profile
    property var profileId: ""
    property var profiles: ({})
    property var quitRe
    property var registrar: false
    property var report
    property var settingsFront
    property var shellSettings: false
    property var shellSettingsIcon: "preferences-system"
    property var shellSettingsName: ""
    property var source: ""
    property var wanted: false
    property var window
    function _event(line) { return false }
    function _pump() { return false }
    function _send(obj) { return false }
    function _sendFocus() { return false }
    function action(name) { return false }
    function build() { return false }
    function closed(item) { return false }
    function desktopMenus() { return false }
    function fromActions(id, label, names, keys) { return false }
    function fromApp(list) { return false }
    function fromProfile(list, key) { return false }
    function frontmost() { return false }
    function helpItems() { return false }
    function isFullscreen(w) { return false }
    function isShellSettings(w) { return false }
    function item(id, label, act, extra) { return false }
    function keyText(keys) { return false }
    function niriAction(act, w) { return false }
    function opened(item) { return false }
    function prettyName(id) { return false }
    function profileMenus() { return false }
    function refresh() { return false }
    function sep(key) { return false }
    function settingsGo(id) { return false }
    function settingsMenus() { return false }
    function standardMenus() { return false }
    function stdAction(names, keys) { return false }
    function submenu(id, label, children) { return false }
    function takeItem(menus, re) { return false }
    function tidy(list) { return false }
    function tr(pair) { return false }
    function trigger(it) { return false }
    function windowMenu(menus) { return false }
    function wtypeArgs(keys) { return false }
}
