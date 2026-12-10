import QtQuick
import Quickshell

// Проверка переноса без окон: компилирует корни из vendor.json (и всё, что они тянут), печатает ошибки, выходит.
//   BRUTE_ROOTS="$(cd shell && git ls-files "*.qml")" quickshell -p rices/bruteon/test/compile        (BRUTE_CREATE=1 — ещё и создать объекты, без показа)
ShellRoot {
    id: root
    readonly property string base: "file://" + (Quickshell.env("BRUTE_SHELL") || "") + "/"
    property var roots: []

    Component.onCompleted: {
        roots = (Quickshell.env("BRUTE_ROOTS") || "").split(/\s+/).filter(s => s)
        let bad = 0
        for (const f of roots) {
            const c = Qt.createComponent(base + f, Component.PreferSynchronous)
            if (c.status === Component.Error) {
                bad++
                console.log("BRUTE-ERR " + f + "\n" + c.errorString())
            } else if (Quickshell.env("BRUTE_CREATE") === "1") {
                const o = c.createObject(null, {})
                console.log((o ? "BRUTE-OK+ " : "BRUTE-NOOBJ ") + f)
                if (o) o.destroy()
            } else {
                console.log("BRUTE-OK " + f)
            }
        }
        console.log("BRUTE-DONE bad=" + bad + " of " + roots.length)
        Qt.callLater(Qt.quit)
    }
}
