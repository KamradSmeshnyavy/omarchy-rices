import QtQuick
import Quickshell

// Живой просмотр хоста Caelestia отдельным процессом (оболочку Omarchy не трогает):
//   test/host/run.sh   — печатает каталог запуска; закрыть: kill
//   quickshell -p <каталог> ipc call caelestia dashboard     — открыть его панель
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
