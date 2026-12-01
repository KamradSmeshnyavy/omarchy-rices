// omarchy: заглушка — у оригинала (StreamOverlay) это часть angelOS вне порта; переопределить в adapters/
import QtQuick
import Quickshell

Item {
    property var _capsSaid: false
    property var _darkSaid: false
    property var _fastSaid: 0
    property var _firstKey: 0
    property var _lastErase: 0
    property var _lastMouse: 0
    property var _lastTyping: 0
    property var _stressSaid: false
    property var alerts: []
    property var bestLine: ""
    property var camAngel
    property var capsLines
    property var chatters: 0
    property var clips: []
    property var contextLeft: []
    property var current: null
    property var day: 0
    property var elapsed: 0
    property var emoteOnly
    property var emotes
    property var eraseLines
    property var failLines
    property var fastLines
    property var heads
    property var idleLines
    property var lockScope
    property var loneBot
    property var mouseLines
    property var peak: 0
    property var people: []
    property var poll: null
    property var pollAt: 0
    property var questionLines
    property var queue: []
    property var recent: []
    property var replayLines
    property var replaying: false
    property var replyLines
    property var said: 0
    property var scLines
    property var scrollAnim: true
    property var seed: 1
    property var seen
    property var song: ""
    property var startedAt: 0
    property var tails
    property var target: 0
    property var typingLines
    property var viewers: 0
    property var winLines
    function alert(kind, title, sub) { return false }
    function chatter() { return false }
    function colorOf(nick) { return false }
    function contextLines() { return false }
    function endPoll(win) { return false }
    function fill(s) { return false }
    function humanize(text, p) { return false }
    function makePeople() { return false }
    function maybeAlert() { return false }
    function mouseMoved() { return false }
    function nextAlert() { return false }
    function onMeters(stress, dark) { return false }
    function person() { return false }
    function pick(list) { return false }
    function pollTick() { return false }
    function post(text, kind, who, amount) { return false }
    function rand() { return false }
    function say(lines, botLines) { return false }
    function typo(s) { return false }
    function wave(lines, count, spread) { return false }
}
