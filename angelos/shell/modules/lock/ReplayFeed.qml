// omarchy: заглушка — у оригинала (ReplayFeed) это часть angelOS вне порта; переопределить в adapters/
import QtQuick
import Quickshell

Item {
    property var active: false
    property var file: ""
    property var folder: ""
    property var frames: 0
    property var showing: false
}
