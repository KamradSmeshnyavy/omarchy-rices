// omarchy: заглушка — у оригинала (SettingsSearch) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var _docsNow
    property var _en: "qwertyuiop[]asdfghjkl;'zxcvbnm,.`"
    property var _endings
    property var _expanded: ({})
    property var _got: false
    property var _hits: ({})
    property var _pageInfoText: ""
    property var _pages
    property var _raw: ""
    property var _results: ({})
    property var _rows
    property var _ru: "йцукенгшщзхъфывапролджэячсмитьбюё"
    property var _warm: []
    property var aliases
    property var allSynonyms
    property var common
    property var conceptData: ({})
    property var conceptIndex
    property var concepts
    property var docs: []
    property var entries: []
    property var heavenGroups
    property var hellOnly
    property var index
    property var keywords: ({})
    property var loaded: false
    property var names
    property var pageInfo: ({})
    property var settling: false
    property var stopwords
    property var synonymWords
    property var synonyms
    property var vocabulary
    property var weak
    property var weakSet
    function _inHeaven(e) { return false }
    function complete(text) { return false }
    function conceptsFor(phrase) { return false }
    function dist(a, b, max) { return false }
    function expand(q) { return false }
    function hitsFor(v) { return false }
    function keywordsOf(e) { return false }
    function load() { return false }
    function logMiss(q) { return false }
    function meaningful(phrase) { return false }
    function norm(s) { return false }
    function reload() { return false }
    function scoreAll(qwords, phrase) { return false }
    function search(text, limit) { return false }
    function stem(w) { return false }
    function swapLayout(s) { return false }
    function withinOne(a, b) { return false }
    function wordScore(q, t) { return false }
    function words(s) { return false }
}
