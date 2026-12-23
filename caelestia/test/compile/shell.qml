import QtQuick
import Quickshell

// Проверка переноса без окон: компилирует корни из vendor.json (и всё, что они тянут), печатает ошибки, выходит.
//   CAE_ROOTS="$(cd shell && git ls-files "*.qml")" quickshell -p rices/caelestia/test/compile        (CAE_CREATE=1 — ещё и создать объекты, без показа)
ShellRoot {
    id: root
    readonly property string base: "file://" + (Quickshell.env("CAE_SHELL") || "") + "/"
    property var roots: []

    Component.onCompleted: {
        roots = (Quickshell.env("CAE_ROOTS") || "").split(/\s+/).filter(s => s)
        let bad = 0
        for (const f of roots) {
            const c = Qt.createComponent(base + f, Component.PreferSynchronous)
            if (c.status === Component.Error) {
                bad++
                console.log("CAE-ERR " + f + "\n" + c.errorString())
            } else if (Quickshell.env("CAE_CREATE") === "1") {
                const o = c.createObject(null, {})
                console.log((o ? "CAE-OK+ " : "CAE-NOOBJ ") + f)
                if (o) o.destroy()
            } else {
                console.log("CAE-OK " + f)
            }
        }
        console.log("CAE-DONE bad=" + bad + " of " + roots.length)
        Qt.callLater(Qt.quit)
    }
}
