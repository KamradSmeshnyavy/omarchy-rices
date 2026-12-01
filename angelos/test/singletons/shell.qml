import QtQuick
import Quickshell

// Запуск синглтонов перенесённого кода без окон: читает ключевые свойства и выходит.
//   ANG_SHELL=$PWD/shell quickshell -n -p test/singletons
ShellRoot {
    Component.onCompleted: {
        const b = "file://" + Quickshell.env("ANG_SHELL")
        const probe = (Quickshell.env("ANG_PROBE") || "Theme.accent Theme.dark Theme.hell Theme.u Theme.fontTitle Config.ready HellLook.palette.accent Angel.realm Story.circle")
            .split(/\s+/).filter(s => s)
        const body = probe.map(p => `try { console.log("ANG-P ${p} = " + JSON.stringify(${p})) } catch (e) { console.log("ANG-X ${p}: " + e) }`).join("\n")
        const src = `import QtQuick
import "${b}/config"
import "${b}/services"
QtObject { Component.onCompleted: { ${body} } }`
        try {
            Qt.createQmlObject(src, this, "probe")
        } catch (e) {
            console.log("ANG-ERR " + JSON.stringify(e.qmlErrors || String(e)))
        }
        const t = Qt.createQmlObject("import QtQuick; Timer { interval: " + (Quickshell.env("ANG_WAIT") || "1500") + "; running: true; onTriggered: { console.log('ANG-DONE'); Qt.quit() } }", this)
    }
}
