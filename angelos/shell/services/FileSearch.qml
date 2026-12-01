// omarchy: заглушка — у оригинала (FileSearch) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var aliases
    property var answered: null
    property var asked: null
    property var busy: false
    property var cached: ({})
    property var cachedAt: 0
    property var enabled: false
    property var hits: []
    property var kindWords
    property var kinds
    property var missing: ({})
    property var preview: false
    property var thumbSizes
    function copyPath(h) { return false }
    function dateText(h) { return false }
    function kindOf(ext, isDir) { return false }
    function listThumbs() { return false }
    function macIcon(h) { return false }
    function miss(url) { return false }
    function open(h) { return false }
    function parse(text) { return false }
    function pixelIcon(h) { return false }
    function previewable(h) { return false }
    function reveal(h) { return false }
    function rows(text, limit) { return false }
    function run() { return false }
    function same(a, b) { return false }
    function sizeText(n) { return false }
    function thumbs(h) { return false }
    function uri(path) { return false }
    function want(text) { return false }
    function where(h) { return false }
}
