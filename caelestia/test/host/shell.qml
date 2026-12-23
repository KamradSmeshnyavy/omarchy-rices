import QtQuick
import Quickshell

// Живой просмотр хоста Caelestia отдельным процессом (оболочку Omarchy не трогает):
//   CAE_SHELL=$PWD/shell env -u QT_SCALE_FACTOR quickshell -p test/host   — закрыть: kill (без -u масштаб двойной)
//   quickshell -p test/host ipc call caelestia open dashboard     — открыть его апплет
// CAE_PART=<файл в shell/> — вместо хоста одна его часть (например bar/Bar.qml).
ShellRoot {
    Loader {
        source: "file://" + Quickshell.env("CAE_SHELL") + "/" + (Quickshell.env("CAE_PART") || "Bar.qml")
        onStatusChanged: if (status === Loader.Error)
            console.log("CAE-HOST-ERR")
        else if (status === Loader.Ready)
            console.log("CAE-HOST-READY")
    }
}
