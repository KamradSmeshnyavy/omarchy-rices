// omarchy: заглушка — у оригинала (Eq) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var active: false
    property var error: ""
    property var frequencies
    property var levels
    property var mixer: false
    property var offered: false
    property var outputChoices: []
    property var outputExplicit: false
    property var preset: ""
    property var ready: false
    property var rode: false
    property var routeActive: false
    property var routedApp: ""
    property var routedOutput: ""
    property var routingError: ""
    property var selectedOutput: ""
    property var selectedSource: ""
    property var sourceChoices: []
    property var sourceRecords: []
    property var spectrumConf: ""
    property var spectrumFifo: ""
    property var spectrumKey: ""
    property var spectrumLastFrame: 0
    property var spectrumLevels: []
    property var spectrumLive: false
    property var spectrumSpec: ""
    property var spectrumUnavailable: false
    property var spectrumWritten: ""
    property var viewers: 0
    property var watchers: 0
    function changeBand(index, gain) { return false }
    function defaultOutputFor(appName) { return false }
    function isMixer(name) { return false }
    function releaseRoute() { return false }
    function routeCommand(action) { return false }
    function send(line) { return false }
    function writeSpectrumConf() { return false }
}
