// omarchy: заглушка — у оригинала (Laptop) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var _airBefore: false
    property var _fprintTool: false
    property var _hasBatteries: false
    property var airplane: false
    property var batteries
    property var battery
    property var canHibernate: false
    property var convertible: false
    property var docked: false
    property var env
    property var fprintEnrolled: 0
    property var fprintReader: false
    property var hasLid: false
    property var hasTouchpad: false
    property var hasTouchscreen: false
    property var info: ({})
    property var isLaptop: false
    property var keysLog: ""
    property var keysSkipped: []
    property var keysWanted: ""
    property var lidAction: ""
    property var lidClosed: false
    property var lidOurs: false
    property var limitNow: 0
    property var limitSettable: false
    property var limitStatus: ""
    property var limitSupported: false
    property var limitWanted: 0
    property var orientation: "normal"
    property var panel: ""
    property var preview: false
    property var probed: false
    property var rotating: false
    property var script: ""
    property var tablet: false
    signal flag(string icon, string text)
    function airplaneKey() { return false }
    function applyLimit() { return false }
    function has(what) { return false }
    function ipc(line) { return false }
    function lid(closed) { return false }
    function refresh() { return false }
    function refreshBattery() { return false }
    function refreshFingers() { return false }
    function setAirplane(on) { return false }
    function setRotationLock(on) { return false }
    function setTablet(on) { return false }
    function setTouchpad(on) { return false }
    function turn(o) { return false }
    function writeKeys() { return false }
}
