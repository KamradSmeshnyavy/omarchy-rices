// omarchy: заглушка — у оригинала (Audio) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var appStreams
    property var micMuted: false
    property var micVolume: 0
    property var muted: false
    property var nodes
    property var ready: false
    property var sink
    property var sinks: []
    property var source
    property var sources: []
    property var streams
    property var volume: 0
    signal changed(string what)
    function byName(name) { return false }
    function isAppStream(n) { return false }
    function nodeName(n) { return false }
    function setDefaultSink(node) { return false }
    function setDefaultSource(node) { return false }
    function setVolume(v) { return false }
    function step(delta) { return false }
    function streamName(n) { return false }
    function toggleMic() { return false }
    function toggleMute() { return false }
}
