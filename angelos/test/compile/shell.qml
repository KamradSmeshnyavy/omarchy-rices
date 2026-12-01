import QtQuick
import Quickshell

// Проверка переноса без окон: компилирует корни из vendor.json (и всё, что они тянут), печатает ошибки, выходит.
//   ANG_ROOTS="$(jq -r '.roots[]' vendor.json)" quickshell -p rices/angelos/test/compile        (ANG_CREATE=1 — ещё и создать объекты, без показа)
ShellRoot {
    id: root
    readonly property string base: "file://" + (Quickshell.env("ANG_SHELL") || "") + "/"
    property var roots: []

    Component.onCompleted: {
        roots = (Quickshell.env("ANG_ROOTS") || "").split(/\s+/).filter(s => s)
        let bad = 0
        for (const f of roots) {
            const c = Qt.createComponent(base + f, Component.PreferSynchronous)
            if (c.status === Component.Error) {
                bad++
                console.log("ANG-ERR " + f + "\n" + c.errorString())
            } else if (Quickshell.env("ANG_CREATE") === "1") {
                const o = c.createObject(null, {})
                console.log((o ? "ANG-OK+ " : "ANG-NOOBJ ") + f)
                if (o) o.destroy()
            } else {
                console.log("ANG-OK " + f)
            }
        }
        console.log("ANG-DONE bad=" + bad + " of " + roots.length)
        Qt.callLater(Qt.quit)
    }
}
