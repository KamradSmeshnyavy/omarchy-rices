// omarchy: заглушка — у оригинала (IdleWatch) это часть angelOS вне порта; переопределить в adapters/
import QtQuick
import Quickshell

Scope {
    property var enabled: true
    property var isIdle: false
    property var respectInhibitors: true
    property var timeout: 60
}
