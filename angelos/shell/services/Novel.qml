// omarchy: заглушка — у оригинала (Novel) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var _after: null
    property var _lastTick: 0
    property var baseShow: false
    property var canShow: false
    property var dir: ""
    property var editorHere: false
    property var editorPath: ""
    property var enabled: false
    property var line: null
    property var loaded: false
    property var noteOpen: false
    property var paper: null
    property var pendingChapter: ""
    property var sceneBusy: false
    property var scenes: ({})
    property var sprites: ({})
    property var state
    property var stateLoaded: false
    property var stories: ({})
    property var wantsClick: false
    signal dropped
    function advance() { return false }
    function appName(w) { return false }
    function canShowFor(thread) { return false }
    function choose(i) { return false }
    function click() { return false }
    function ctx() { return false }
    function edit() { return false }
    function eventOf(sc) { return false }
    function forceDrop() { return false }
    function forceQuestion() { return false }
    function freshState() { return false }
    function go(thread, id) { return false }
    function holds(cond) { return false }
    function isDemon(who) { return false }
    function loadState() { return false }
    function log(node, choice) { return false }
    function maybeStart(trigger) { return false }
    function noteRead() { return false }
    function playScene(trigger) { return false }
    function rangeMs(r, a, b) { return false }
    function reload() { return false }
    function remember(id, thread) { return false }
    function reset() { return false }
    function resumeScene() { return false }
    function resumed() { return false }
    function run(thread) { return false }
    function save() { return false }
    function sceneFor(trigger) { return false }
    function sceneShown() { return false }
    function sceneStale() { return false }
    function sceneStatus() { return false }
    function setVars(set, thread) { return false }
    function setWait(thread, wait) { return false }
    function showPaper(title, text, from) { return false }
    function spriteFile(who, name) { return false }
    function startChapter(id) { return false }
    function startScene(id) { return false }
    function started() { return false }
    function status() { return false }
    function stopScene() { return false }
    function story() { return false }
    function storyOf(thread) { return false }
    function tick() { return false }
    function triggerOf(id) { return false }
    function txt(s, thread) { return false }
    function waitsFor(thread) { return false }
    function whoName(who) { return false }
}
