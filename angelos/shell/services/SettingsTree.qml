// omarchy: заглушка — у оригинала (SettingsTree) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var accountPage: ""
    property var categories
    property var data: ({})
    property var groupPages
    property var mac: false
    property var moreOpen: ({})
    property var pages
    property var pluginPages
    property var tree
    function blockPart(block) { return false }
    function catalogOf(src) { return false }
    function categoryOf(id) { return false }
    function fileOf(src) { return false }
    function hint(o) { return false }
    function inMore(id, src, name) { return false }
    function label(o) { return false }
    function page(id) { return false }
    function pageOfGroup(src, name) { return false }
    function parse() { return false }
    function partsOf(id, which) { return false }
    function resolve(id) { return ({ "page": String(id || "main"), "to": false }) }
    function setMoreOpen(id, open) { return false }
    function shown(p) { return false }
}
