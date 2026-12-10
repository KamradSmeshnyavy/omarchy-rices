import QtQuick
import "../../config"
import "../../services"
import "../../widgets"

// omarchy: адаптер. Плеер райса AngelOS (Super+Alt+M) — его music.exe: окно PxWindow, сверху его спектр
// (MusicSpectrum: 32 столбика × 14 блоков, accent2 → accent), под ним его MusicPlayer (обложка, трек, кнопки;
// в аду — горящая пластинка). Хост — kamradsmeshnyavy.widgets/players/PlayerAng.qml.
PxWindow {
    id: win
    property string screenName: ""
    // omarchy: его цвета и шрифты — хосту (кнопки «текст» / «полный экран» под окном, облик полного экрана)
    readonly property var pal: ({
            "face": Theme.face, "text": Theme.text, "accent": Theme.accent, "accent2": Theme.accent2,
            "shadow": Theme.shadow, "panel": Theme.panel, "dark": Theme.dark, "u": Theme.u,
            "fontTitle": Theme.hell ? Theme.fontHell : Theme.fontTitle, "fontBody": Theme.hell ? Theme.fontHellText : Theme.fontBody
        })
    readonly property var widget: ({
            "size": "m",
            "settings": {}
        })
    title: I18n.exe("music")
    icon: "music"
    width: Math.max(Theme.u * 170, col.implicitWidth + Theme.u * 10)
    height: col.implicitHeight + titleHeight + Theme.u * 10

    Column {
        id: col
        x: Theme.u * 5
        y: win.titleHeight + Theme.u * 5
        spacing: Theme.u * 4
        MusicSpectrum {
            screenName: win.screenName
            widget: win.widget
            fitWidth: Theme.u * 160
        }
        MusicPlayer {
            screenName: win.screenName
            widget: win.widget
        }
    }
}
