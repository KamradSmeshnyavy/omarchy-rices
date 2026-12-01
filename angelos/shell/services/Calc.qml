// omarchy: заглушка — у оригинала (Calc) это часть angelOS вне порта; переопределить в adapters/
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property var cacheFile: ""
    property var fetchedAt: 0
    property var fetching: false
    property var home: ""
    property var rateError: ""
    property var rates: null
    property var ratesTime: 0
    property var stale: false
    function copy(result) { return false }
    function evaluate(text) { return false }
    function fetchRates() { return false }
}
