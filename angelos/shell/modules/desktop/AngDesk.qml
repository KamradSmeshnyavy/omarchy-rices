import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../config"
import "../../services"

// omarchy: адаптер. Его .exe-окна на столе (clock.exe, sysmon.exe, music.exe…) — его же DesktopWidgetHost, но без
// его Background.qml (там его обои и меню стола): у него виджет — две копии, «лицо» рядом с обоями и невидимая
// копия для мыши на столе; здесь так же — лицо и копия для мыши в окнах слоя Bottom (лицо раньше — ниже) (оба под
// окнами приложений). Список и места — его Config.desktop.widgets (~/.config/omarchy/angelos/settings.json).
Variants {
    model: Quickshell.screens

    Scope {
        id: scope
        required property var modelData
        readonly property var mine: DesktopWidgets.widgets.filter(w => !w.screen || w.screen === scope.modelData.name).map(w => w.uid)

        PanelWindow {
            id: faceWin
            screen: scope.modelData
            anchors { left: true; right: true; top: true; bottom: true }
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "angelos-desk-face"
            // Bottom, не Background: на Background — его живые обои (AngLive), порядок окон одного слоя не гарантирован
            WlrLayershell.layer: WlrLayer.Bottom
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            mask: Region {}

            Item {
                id: faceArea
                anchors.fill: parent
                Repeater {
                    model: scope.mine
                    DesktopWidgetHost {
                        required property string modelData
                        role: "face"
                        uid: modelData
                        screenName: scope.modelData.name
                        area: faceArea
                    }
                }
            }
        }

        PanelWindow {
            id: inputWin
            screen: scope.modelData
            anchors { left: true; right: true; top: true; bottom: true }
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "angelos-desk"
            WlrLayershell.layer: WlrLayer.Bottom
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            // мышь ловят только сами виджеты
            mask: Region {
                id: hit
            }

            Item {
                id: deskArea
                anchors.fill: parent
                Repeater {
                    id: inputs
                    model: scope.mine
                    DesktopWidgetHost {
                        required property string modelData
                        uid: modelData
                        screenName: scope.modelData.name
                        area: deskArea
                    }
                }
            }
            // области виджетов → маска окна (пересчёт раз в 250 мс: виджеты таскают)
            Timer {
                interval: 250
                repeat: true
                running: true
                triggeredOnStart: true
                property string sig: ""
                onTriggered: {
                    const boxes = []
                    for (let i = 0; i < inputs.count; i++) {
                        const h = inputs.itemAt(i)
                        if (h && h.visible && h.width > 0)
                            boxes.push([Math.round(h.x), Math.round(h.y), Math.round(h.width), Math.round(h.height)])
                    }
                    const s = JSON.stringify(boxes)
                    if (s === sig)
                        return
                    sig = s
                    const rs = boxes.map(b => Qt.createQmlObject("import Quickshell; Region { x: " + b[0] + "; y: " + b[1] + "; width: " + b[2] + "; height: " + b[3] + " }", hit))
                    for (const r of hit.regions)
                        r.destroy()
                    hit.regions = rs
                }
            }
        }
    }
}
