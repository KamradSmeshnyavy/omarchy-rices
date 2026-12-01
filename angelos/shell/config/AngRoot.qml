pragma Singleton
import QtQuick
import Quickshell

// omarchy: адаптер. У автора оболочка — корень Quickshell (Quickshell.shellDir); у нас его код лежит в
// rices/angelos/shell внутри плагинов Omarchy, поэтому vendor.py переписывает shellDir/shellPath() сюда.
Singleton {
    readonly property string dir: decodeURIComponent(Qt.resolvedUrl("..").toString().replace(/^file:\/\//, "").replace(/\/$/, ""))
    function path(p) {
        return dir + "/" + String(p).replace(/^\/+/, "")
    }
}
