// omarchy: заглушка — у оригинала (DeskMenu) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var builtins
    property var chosen: ""
    property var custom
    property var defaults
    property var deskHidden: ({})
    property var editTarget: "desktop"
    property var heavenly
    property var hellPick: ""
    property var hellPickOk: false
    property var hellish: false
    property var itemsMax: 8
    property var overlay: false
    property var overlayLook: ""
    property var pluginEntries
    property var quickMax: 6
    property var ring
    property var ringDefault
    property var style: ""
    property var styles
    property var targets
    property var windowCount: 0
    property var x11Pids: []
    function addCustom(label, icon, kind, target) { return false }
    function build(target, id, ctx) { return false }
    function catalog(target) { return false }
    function entry(id) { return false }
    function extras(target, ctx) { return false }
    function known(id, target) { return false }
    function layout(target) { return false }
    function menu(target, ctx) { return false }
    function minimizeDesk(screen) { return false }
    function moved(list, id, step) { return false }
    function pluginKey(e, i) { return false }
    function pluginOn(key) { return false }
    function removeCustom(id) { return false }
    function resetLayout(target) { return false }
    function run(id, screen) { return false }
    function runCustom(c) { return false }
    function setLayout(target, part, list) { return false }
    function setPluginOn(key, on) { return false }
    function setRing(i, id) { return false }
    function showDesktop(screen) { return false }
    function styleLabel(s) { return false }
    function targetLabel(t) { return false }
    function taskEntry(id, w, with_) { return false }
    function widgetEntry(id, ctx, with_) { return false }
    function widgetOwn(uid) { return false }
    function wsIdx(screen) { return false }
}
