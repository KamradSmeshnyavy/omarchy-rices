import QtQuick
import Quickshell
import Quickshell.Io
import "../../config"
import "../../services"
import "../../widgets"
import "widgets"

// omarchy: адаптер. Дашборд райса AngelOS — его «стрим» как на его скриншоте pixel-dark: большое окно LIVE с его
// fastfetch (стиль stream: эмблема в «вебкамере», показания — чатом; рисует его FastfetchPreview по выводу его
// scripts/fastfetch_style.py preview с аргументами темы из angelos.json), рядом его clock.exe, sysmon.exe и music.exe
// в его PxWindow. Хост — kamradsmeshnyavy.widgets/DashAng.qml (окно, Esc, клик мимо).
Item {
    id: root
    property bool open: false
    property string screenName: ""
    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    readonly property var widget: ({
            "size": "m",
            "settings": {}
        })

    property var ff: ({
            "cols": 0,
            "lines": []
        })
    FileView {
        id: tok
        path: Quickshell.env("HOME") + "/.local/state/omarchy/current/theme/angelos.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
    }
    Process {
        id: ffRun
        command: {
            let a = []
            try {
                a = JSON.parse(tok.text()).fastfetchArgs || []
            } catch (e) {}
            return ["python3", AngRoot.dir + "/scripts/fastfetch_style.py", "preview"].concat(a.filter(x => x !== "--anim" && x !== "0"))
        }
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.ff = JSON.parse(text)
                } catch (e) {}
            }
        }
    }
    onOpenChanged: if (open && !ffRun.running)
        ffRun.running = true

    Row {
        id: row
        spacing: Theme.u * 8

        PxWindow {
            id: live
            title: I18n.exe("stream")
            icon: "heart"
            width: ffView.implicitWidth + Theme.u * 8
            height: ffView.implicitHeight + titleHeight + Theme.u * 10
            FastfetchPreview {
                id: ffView
                x: Theme.u * 4
                y: live.titleHeight + Theme.u * 4
                width: implicitWidth
                height: implicitHeight
                screen: root.ff
                background: Theme.sunken
                foreground: Theme.text
                font: Theme.fontMono
                animate: false
            }
        }

        Column {
            spacing: Theme.u * 6
            PxWindow {
                id: clockWin
                title: I18n.exe("clock")
                icon: "clock"
                width: Math.max(Theme.u * 120, clock.implicitWidth + Theme.u * 10)
                height: clock.implicitHeight + titleHeight + Theme.u * 10
                ClockWidget {
                    id: clock
                    x: Theme.u * 5
                    y: clockWin.titleHeight + Theme.u * 5
                    screenName: root.screenName
                    widget: root.widget
                    size: "m"
                }
            }
            PxWindow {
                id: sysWin
                title: I18n.exe("sysmon")
                icon: "chip"
                width: Math.max(Theme.u * 120, sys.implicitWidth + Theme.u * 10)
                height: sys.implicitHeight + titleHeight + Theme.u * 10
                SysmonWidget {
                    id: sys
                    x: Theme.u * 5
                    y: sysWin.titleHeight + Theme.u * 5
                    screenName: root.screenName
                    widget: root.widget
                    size: "m"
                    awake: root.open
                }
            }
            PxWindow {
                id: musWin
                title: I18n.exe("music")
                icon: "music"
                width: Math.max(Theme.u * 120, mus.implicitWidth + Theme.u * 10)
                height: mus.implicitHeight + titleHeight + Theme.u * 10
                MusicPlayer {
                    id: mus
                    x: Theme.u * 5
                    y: musWin.titleHeight + Theme.u * 5
                    screenName: root.screenName
                    widget: root.widget
                }
            }
        }
    }
}
