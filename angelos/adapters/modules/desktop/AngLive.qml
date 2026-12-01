import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../../config"
import "../../services"
import "../../widgets"

// omarchy: адаптер. Его «полуживые» обои (widgets/LiveWall.qml + shaders/live_wall.frag; маску сцены находит его
// scripts/live-wall.py: небо, облака, вода, кольцо, водопад; подсказки — <обои>.scene.json рядом) поверх обоев
// Omarchy: окно слоя Background на каждом экране рисует текущие обои его шейдером — звёзды мерцают и падают,
// по воде бегут блики, раз в 12–35 с редкое событие. Пока его кадр не готов (маска считается, идёт переход обоев
// фонового плагина), окно прозрачно — под ним обычный фон. Обои — ~/.local/state/omarchy/current/background.
Variants {
    model: Quickshell.screens

    Scope {
        id: scope
        required property var modelData
        property string path: ""

        Process {
            id: which
            command: ["readlink", "-f", Quickshell.env("HOME") + "/.local/state/omarchy/current/background"]
            stdout: StdioCollector {
                onStreamFinished: {
                    const p = text.trim()
                    if (p !== scope.path)
                        scope.path = p
                }
            }
        }
        // обои меняются без события, которое тут видно: спрашиваем раз в 2 с (readlink — копейки)
        Timer {
            interval: 2000
            repeat: true
            running: true
            triggeredOnStart: true
            onTriggered: if (!which.running)
                which.running = true
        }

        PanelWindow {
            screen: scope.modelData
            anchors {
                left: true
                right: true
                top: true
                bottom: true
            }
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "angelos-live"
            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            mask: Region {}
            visible: true  // прозрачное, без ввода; показ решает его LiveWall (у невидимого окна и он «невидим»)

            Image {
                id: pic
                anchors.fill: parent
                source: scope.path ? "file://" + scope.path : ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: false
                visible: false
            }
            ShaderEffectSource {
                id: picTex
                sourceItem: pic
                hideSource: true
                live: false
                recursive: false
                anchors.fill: parent
                visible: false
                Connections {
                    target: pic
                    function onStatusChanged() {
                        if (pic.status === Image.Ready)
                            picTex.scheduleUpdate()
                    }
                }
            }
            LiveWall {
                id: live
                anchors.fill: parent
                screenName: scope.modelData.name
                path: pic.status === Image.Ready ? scope.path : ""
                picture: picTex
                allowed: pic.status === Image.Ready
            }
        }
    }
}
