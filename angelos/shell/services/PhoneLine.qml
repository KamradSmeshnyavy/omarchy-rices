// omarchy: заглушка — у оригинала (PhoneLine) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var _away: false
    property var _awaySince: 0
    property var _recent: ({})
    property var _renderQueue: []
    property var albumDir: ""
    property var bar: false
    property var batt
    property var battery: 0
    property var call: null
    property var contacts
    property var cracked: false
    property var day: 0
    property var dead: false
    property var devSister: ""
    property var dir: ""
    property var en: false
    property var giftTunes
    property var herCall: false
    property var hoursFull: 0
    property var hungry: false
    property var line: ""
    property var log
    property var looks
    property var loreSeen
    property var loreState
    property var loud: false
    property var missedCount: 0
    property var model: ""
    property var myTunes
    property var notice: ""
    property var noticeAt: 0
    property var now: 0
    property var on: false
    property var photobomb: ""
    property var pieces
    property var plugged: false
    property var quotas
    property var ready: false
    property var rendered: ({})
    property var ringing: false
    property var ringtone: ""
    property var save
    property var sister: ""
    property var sms
    property var speaking: false
    property var startedAt: 0
    property var stats
    property var talking: false
    property var today: ""
    property var tunes
    property var typed: 0
    property var unread: 0
    property var voiceNew: 0
    property var volume: 0
    property var who: ""
    signal ended()
    signal powered(bool on)
    signal texted(string from)
    function _battAt(b, t) { return false }
    function _battCheck() { return false }
    function _battSet(patch) { return false }
    function _log(entry) { return false }
    function _loreSave(patch) { return false }
    function _quota(patch) { return false }
    function _rebase() { return false }
    function _renderNext() { return false }
    function _say(i) { return false }
    function _store(m) { return false }
    function _toVoicemail(w, steps, lore, sis) { return false }
    function _wake() { return false }
    function answer() { return false }
    function answerTo(w, text, tag, lore) { return false }
    function ballAnswer() { return false }
    function bump(key, n) { return false }
    function choose(i) { return false }
    function decline() { return false }
    function dial(number) { return false }
    function drop() { return false }
    function dropPhoto(path) { return false }
    function ensure() { return false }
    function free() { return false }
    function garble(text, seed) { return false }
    function giftPiece() { return false }
    function hangUp() { return false }
    function info(text) { return false }
    function keepPhoto(path, w) { return false }
    function lockText(item) { return false }
    function locked(item) { return false }
    function loreNext() { return false }
    function loreOut() { return false }
    function maybe(when) { return false }
    function mend(quiet) { return false }
    function missed() { return false }
    function nameOf(w) { return false }
    function nameOfMsg(m) { return false }
    function note(midi) { return false }
    function pick(list, key) { return false }
    function play(name, k) { return false }
    function playTune(spec, k) { return false }
    function playVoicemail() { return false }
    function plug(on) { return false }
    function prank() { return false }
    function readAll(from) { return false }
    function receive(from, text, extra) { return false }
    function remember(w, text, tag) { return false }
    function render(spec, then) { return false }
    function replyOptions(m) { return false }
    function riddleToday() { return false }
    function ring(w, when, extra) { return false }
    function saidTo(w) { return false }
    function script(w, when) { return false }
    function seenLog() { return false }
    function selfieLine(w) { return false }
    function send(to, text, tag, re) { return false }
    function sendTune() { return false }
    function sinCount(kind) { return false }
    function sisterText() { return false }
    function smokeCheck() { return false }
    function tagOf(text) { return false }
    function tick() { return false }
    function tone(key) { return false }
    function tr(pair) { return false }
    function tuneMs(spec) { return false }
    function tunePath(spec) { return false }
    function voiced(text, sis) { return false }
    function vol(k) { return false }
    function wear(cat, id) { return false }
    function wearing(cat) { return false }
}
