// omarchy: заглушка — у оригинала (WindowConfig) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var _floatedByUs: []
    property var _pendingTaskmgr
    property var _settled: false
    property var _stackingLook
    property var apps: ({})
    property var aroundHalo: false
    property var busy: false
    property var center: "never"
    property var choices
    property var clipboardKeep: false
    property var defaultWidth: ""
    property var deskThrow: false
    property var deskThrowFeel: ""
    property var desktopMode: false
    property var dimOutputs
    property var floatAll: false
    property var frame: "focus"
    property var gaps: 16
    property var inactiveDim: false
    property var keepOnCopy: false
    property var loaded: false
    property var log: ""
    property var minimizeFade: false
    property var overviewFont: ""
    property var pixelCorners: false
    property var pixelOverview: false
    property var pixelShadow: false
    property var places: ({})
    property var presets: []
    property var remember: false
    property var taskmgr: null
    property var windowThrow
    signal modeFlipped(bool desktop, bool locked)
    function applyClipboardKeep() { return false }
    function applyCorners() { return false }
    function applyDeskThrow() { return false }
    function applyDim() { return false }
    function applyKeepOnCopy() { return false }
    function applyLive(appId, width) { return false }
    function applyMinimizeFade() { return false }
    function applyOverview() { return false }
    function applyRemember() { return false }
    function applyShadow() { return false }
    function applyStacking() { return false }
    function applyThrow() { return false }
    function label(w) { return false }
    function newDeskShown(output) { return false }
    function niriArg(w) { return false }
    function placeFor(appId) { return false }
    function placeOf(w) { return false }
    function save(changes) { return false }
    function setAppWidth(appId, width) { return false }
    function setFloatAll(on) { return false }
    function setPlace(appId, p) { return false }
    function setTaskManager(spec) { return false }
}
