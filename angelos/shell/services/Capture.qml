// omarchy: заглушка — у оригинала (Capture) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var camCtl: ""
    property var camCtlText: ""
    property var camWanted: false
    property var canRecord: false
    property var canReplay: false
    property var liveCropSupported: false
    property var liveCropWindow
    property var macTool: ""
    property var recAcc: 0
    property var recAgain: false
    property var recFile: ""
    property var recPaused: false
    property var recRegion: null
    property var recSince: 0
    property var recordTool: ""
    property var recording: false
    property var replayAudio
    property var replayCommand
    property var replayOn: false
    property var screenshotTool: ""
    property var sorting: false
    signal shotSaved(string path)
    function clip() { return false }
    function launch(tool, fallback, args) { return false }
    function mac(kind) { return false }
    function pauseRecord() { return false }
    function pickLiveCrop(windowId, screen) { return false }
    function recCheck() { return false }
    function recElapsed(now) { return false }
    function record() { return false }
    function regionOn(x, y, w, h) { return false }
    function saveShot(framePath, rect, opts, done) { return false }
    function saved(path) { return false }
    function screenshot(screen) { return false }
    function shotWhole(window) { return false }
    function stopRecord() { return false }
}
