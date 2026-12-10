import QtQuick
import Quickshell

// Живой просмотр хоста Bruteon отдельным процессом (оболочку Omarchy не трогает):
//   BRUTE_SHELL=$PWD/shell env -u QT_SCALE_FACTOR quickshell -p test/host   — закрыть: kill (без -u масштаб двойной)
//   quickshell -p test/host ipc call bruteon open dashboard     — открыть его апплет
// BRUTE_PART=<файл в shell/> — вместо хоста одна его часть (например bar/Bar.qml).
ShellRoot {
    Loader {
        source: "file://" + Quickshell.env("BRUTE_SHELL") + "/" + (Quickshell.env("BRUTE_PART") || "BruteHost.qml")
        onStatusChanged: if (status === Loader.Error)
            console.log("BRUTE-HOST-ERR")
        else if (status === Loader.Ready)
            console.log("BRUTE-HOST-READY")
    }
}
