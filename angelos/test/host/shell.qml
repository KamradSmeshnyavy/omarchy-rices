import QtQuick
import Quickshell

// Живой просмотр хоста angelOS отдельным процессом (оболочку Omarchy не трогает):
//   ANG_SHELL=$PWD/shell quickshell -p test/host        — закрыть: Ctrl+C / kill
ShellRoot {
    Loader {
        source: "file://" + Quickshell.env("ANG_SHELL") + "/modules/AngHost.qml"
        onStatusChanged: if (status === Loader.Error)
            console.log("ANG-HOST-ERR")
        else if (status === Loader.Ready)
            console.log("ANG-HOST-READY")
    }
}
