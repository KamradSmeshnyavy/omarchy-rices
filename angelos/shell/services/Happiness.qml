// omarchy: заглушка — у оригинала (Happiness) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var available: false
    property var dialogueUsable: false
    property var directing: false
    property var eligible: false
    property var introduced: false
    property var invited: false
    property var output: ""
    property var phase: ""
    property var playing: false
    property var releaseMark
    property var resumeOutput: ""
    property var resumePending: false
    property var safe: false
    property var savePath: ""
    property var savedOutput: ""
    property var screen
    property var swipeX: 0
    property var swipeY: 0
    property var zoom: 0
    signal leaving(bool keepRoom)
    function approach() { return false }
    function invite() { return false }
    function leave(keepRoom) { return false }
    function release(dx, dy, displayX, displayY) { return false }
    function resumeRoom() { return false }
}
