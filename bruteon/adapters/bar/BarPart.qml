import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Widgets
import "../components"
import "../services"

// omarchy: адаптер. Его бар (bar/Bar.qml) по частям — модулями kamradsmeshnyavy.bar (BruteModule.qml грузит этот файл
// с kind), чтобы бар настраивался в Customizer: состав и порядок модулей, положение, высота, отступы, скругление,
// рамка и тень — у нашего бара (скин bruteon: острова цвета его base с его обводкой). Разметка и поведение частей —
// его код из Bar.qml почти дословно:
//   power      — персиковая клавиша питания (его меню питания)
//   workspaces — его столы
//   tasks      — зелёная клавиша «Tasks» (его задачи)
//   island     — его «динамический остров»: место в баре держит заглушка его ширины, сам остров — во всплывающем
//                окне над ней (разворачивается вниз за пределы бара, окно бара его не режет)
//   status     — клавиша с треем, звуком, Bluetooth и Wi-Fi; ПКМ по звуку — его микшер во всплывающем окне
//   clock      — клавиша часов (его календарь; ПКМ — дата)
//   bell       — розовый колокольчик (история уведомлений; ПКМ — «Не беспокоить»)
Item {
    id: part

    property string kind: "clock"
    property bool above: true          // бар сверху (остров и микшер раскрываются вниз)

    implicitWidth: loader.item ? loader.item.width : 0
    implicitHeight: 28

    Component.onCompleted: {
        // его апплеты держат фокус вместе с окном бара: клик по бару не закрывает их
        var w = part.QsWindow.window;
        if (w && !AppState.barWindow) AppState.barWindow = w;
    }

    Loader {
        id: loader
        anchors.centerIn: parent
        sourceComponent: ({ power: powerC, workspaces: workspacesC, tasks: tasksC, island: islandC, status: statusC,
                            clock: clockC, bell: bellC })[part.kind] || null
    }

    // ── Power ──
    Component {
        id: powerC
        KeycapButton {
            width: 32; height: 28
            radius: Theme.rChip
            shadowOffset: 3
            icon: "󰐥"
            iconSize: 13
            color: Theme.peach
            onClicked: AppState.powerOpen = !AppState.powerOpen
        }
    }

    // ── Workspaces ──
    Component {
        id: workspacesC
        Item {
            height: 28
            width: ws.width
            Workspaces { id: ws; anchors.centerIn: parent }
        }
    }

    // ── Tasks ──
    Component {
        id: tasksC
        KeycapButton {
            height: 28
            width: 76
            radius: Theme.rChip
            shadowOffset: 3
            icon: "󰄲"
            text: "Tasks"
            iconSize: 13
            textSize: Theme.fsBody
            color: Theme.mint
            onClicked: AppState.tasksOpen = !AppState.tasksOpen
        }
    }

    // ── Island ──
    Component {
        id: islandC
        Item {
            id: slot
            // место в баре — ширина острова, но только когда он успокоился: следить за ней на каждом кадре анимации
            // значит перекладывать весь бар 60 раз в секунду (рывки); сам остров растёт поверх во всплывающем окне
            property real held: 160
            width: held
            height: 28
            Timer { id: settle; interval: 380; onTriggered: slot.held = pill.isExpanded ? slot.held : pill.width }
            Connections { target: pill; function onWidthChanged() { settle.restart() } }
            Component.onCompleted: settle.start()
            PopupWindow {
                id: islandWin
                visible: !!slot.QsWindow.window
                color: "transparent"
                implicitWidth: 1100
                implicitHeight: 620
                anchor.item: slot
                anchor.rect.x: slot.width / 2 - implicitWidth / 2
                // верх острова — по верху острова бара (44 px вокруг клавиш 28 px)
                anchor.rect.y: part.above ? (slot.height - 44) / 2 : slot.height - implicitHeight + (44 - slot.height) / 2
                mask: Region { item: pill }
                DynamicIsland {
                    id: pill
                    parentWindow: islandWin
                    isReady: true
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: part.above ? 0 : islandWin.implicitHeight - height
                }
            }
        }
    }

    // ── Status ──
    Component {
        id: statusC
        Item {
            id: statusSocket
            height: 28
            width: statusLayout.width + 18

            readonly property real volumeLevel: Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio ? Pipewire.defaultAudioSink.audio.volume : 0.0
            readonly property bool volumeMuted: Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio ? Pipewire.defaultAudioSink.audio.muted : false
            readonly property bool bluetoothEnabled: Bluetooth.defaultAdapter ? Bluetooth.defaultAdapter.enabled : false
            readonly property bool bluetoothConnected: {
                if (!bluetoothEnabled || !Bluetooth.devices) return false;
                var list = Bluetooth.devices.values || [];
                for (var i = 0; i < list.length; i++) if (list[i] && list[i].connected) return true;
                return false;
            }
            readonly property bool wifiConnected: Networking.connectivity !== NetworkConnectivity.None
            property bool mixerOpen: false

            PwObjectTracker { objects: Pipewire.defaultAudioSink ? [Pipewire.defaultAudioSink] : [] }
            TrayMenu { id: trayMenu }

            KeycapShadow {
                offset: 3
                radius: Theme.rChip
            }

            Rectangle {
                anchors.fill: parent
                radius: Theme.rChip
                color: Theme.base
                border.color: Theme.line
                border.width: 1.5

                Row {
                    id: statusLayout
                    anchors.centerIn: parent
                    spacing: Theme.spMd

                    Row {
                        id: trayLayout
                        spacing: Theme.spMd
                        anchors.verticalCenter: parent.verticalCenter
                        visible: trayRepeater.count > 0

                        Repeater {
                            id: trayRepeater
                            model: SystemTray.items
                            delegate: Item {
                                id: trayItem
                                required property var modelData
                                width: 20; height: 20
                                anchors.verticalCenter: parent.verticalCenter

                                IconImage {
                                    source: trayItem.modelData.icon
                                    width: 14; height: 14
                                    anchors.centerIn: parent
                                    layer.enabled: !Theme.isDark && !Theme.software
                                    layer.effect: ShaderEffect {
                                        property color ink: Theme.ink
                                        fragmentShader: Qt.resolvedUrl("shaders/tray.frag.qsb")
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                                    Timer {
                                        id: clickTimer
                                        interval: 250
                                        onTriggered: trayItem.modelData.activate()
                                    }
                                    onClicked: (mouse) => {
                                        if (mouse.button === Qt.RightButton || trayItem.modelData.onlyMenu) {
                                            if (trayItem.modelData.hasMenu) trayMenu.open(trayItem, trayItem.modelData.menu);
                                        } else {
                                            clickTimer.restart();
                                        }
                                    }
                                    onDoubleClicked: (mouse) => {
                                        if (mouse.button !== Qt.LeftButton || trayItem.modelData.onlyMenu) return;
                                        clickTimer.stop();
                                        trayItem.modelData.activate();
                                    }
                                }
                            }
                        }
                    }

                    Rectangle {
                        width: 1; height: 10
                        color: Theme.ink
                        opacity: 0.15
                        anchors.verticalCenter: parent.verticalCenter
                        visible: trayRepeater.count > 0
                    }

                    // Audio
                    Item {
                        width: 16; height: 20
                        anchors.verticalCenter: parent.verticalCenter
                        Text {
                            anchors.centerIn: parent
                            text: statusSocket.volumeMuted ? "󰝟" : (statusSocket.volumeLevel >= 0.6 ? "󰕾" : (statusSocket.volumeLevel >= 0.3 ? "󰖀" : "󰕿"))
                            font.family: Theme.font
                            font.pixelSize: 12
                            color: statusSocket.volumeMuted ? Theme.outline : Theme.ink
                            scale: volumeMouse.containsMouse ? 1.15 : 1.0
                            Behavior on scale { NumberAnimation { duration: Theme.durFast; easing.type: Easing.OutCubic } }
                        }
                        MouseArea {
                            id: volumeMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                            onClicked: (mouse) => {
                                if (mouse.button === Qt.RightButton) {
                                    statusSocket.mixerOpen = !statusSocket.mixerOpen;
                                    if (statusSocket.mixerOpen) mixer.scanAudioSources();
                                } else if (Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio) {
                                    Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"]);
                                }
                            }
                            onWheel: (wheel) => {
                                if (!Pipewire.defaultAudioSink || !Pipewire.defaultAudioSink.audio) return;
                                var audio = Pipewire.defaultAudioSink.audio;
                                if (wheel.angleDelta.y > 0) {
                                    audio.volume = Math.min(1.0, audio.volume + 0.05);
                                    if (audio.muted) audio.muted = false;
                                } else if (wheel.angleDelta.y < 0) {
                                    audio.volume = Math.max(0.0, audio.volume - 0.05);
                                }
                            }
                        }
                    }

                    // Bluetooth
                    Item {
                        width: 16; height: 20
                        anchors.verticalCenter: parent.verticalCenter
                        Text {
                            anchors.centerIn: parent
                            text: statusSocket.bluetoothConnected ? "󰂱" : (statusSocket.bluetoothEnabled ? "󰂯" : "󰂲")
                            font.family: Theme.font
                            font.pixelSize: 12
                            color: statusSocket.bluetoothEnabled ? Theme.ink : Theme.outline
                            scale: btMouse.containsMouse ? 1.15 : 1.0
                            Behavior on scale { NumberAnimation { duration: Theme.durFast; easing.type: Easing.OutCubic } }
                        }
                        MouseArea {
                            id: btMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                            onClicked: (mouse) => {
                                if (mouse.button === Qt.MiddleButton) {
                                    if (Bluetooth.defaultAdapter) Bluetooth.defaultAdapter.enabled = !Bluetooth.defaultAdapter.enabled;
                                } else {
                                    AppState.bluetoothOpen = !AppState.bluetoothOpen;
                                }
                            }
                        }
                    }

                    // Wifi
                    Item {
                        width: 16; height: 20
                        anchors.verticalCenter: parent.verticalCenter
                        Text {
                            anchors.centerIn: parent
                            text: statusSocket.wifiConnected ? "󰖩" : "󰖪"
                            font.family: Theme.font
                            font.pixelSize: 12
                            color: statusSocket.wifiConnected ? Theme.ink : Theme.outline
                            scale: wifiMouse.containsMouse ? 1.15 : 1.0
                            Behavior on scale { NumberAnimation { duration: Theme.durFast; easing.type: Easing.OutCubic } }
                        }
                        MouseArea {
                            id: wifiMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                            onClicked: (mouse) => {
                                if (mouse.button === Qt.MiddleButton)
                                    Quickshell.execDetached(["nmcli", "radio", "wifi", statusSocket.wifiConnected ? "off" : "on"]);
                                else
                                    AppState.wifiOpen = !AppState.wifiOpen;
                            }
                        }
                    }
                }
            }

            // его микшер — как развёрнутый правый остров (320 px, скругление 16), во всплывающем окне под клавишей
            PopupWindow {
                id: mixerWin
                visible: statusSocket.mixerOpen
                color: "transparent"
                implicitWidth: 320 + 6
                implicitHeight: Math.min(580, mixer.implicitHeight + 2 * Theme.spMd + 6) + 6
                anchor.item: statusSocket
                anchor.rect.x: statusSocket.width - implicitWidth + 6
                anchor.rect.y: part.above ? statusSocket.height + 14 : -implicitHeight - 14
                HyprlandFocusGrab {
                    windows: [mixerWin]
                    active: statusSocket.mixerOpen
                    onCleared: statusSocket.mixerOpen = false
                }
                Shortcut {
                    sequence: "Escape"
                    enabled: statusSocket.mixerOpen
                    onActivated: statusSocket.mixerOpen = false
                }
                Item {
                    width: parent.width - 6
                    height: parent.height - 6
                    KeycapShadow { offset: 3; radius: 16 }
                    Rectangle {
                        anchors.fill: parent
                        radius: 16
                        color: Theme.base
                        border.color: Theme.lineOuter
                        border.width: 2
                        VolumeMixer {
                            id: mixer
                            anchors.fill: parent
                            anchors.margins: Theme.spMd
                            onCloseRequested: statusSocket.mixerOpen = false
                        }
                    }
                }
            }
        }
    }

    // ── Clock ──
    Component {
        id: clockC
        Item {
            id: clockSocket
            height: 28
            width: timeRow.implicitWidth + 20
            property bool showDateTemp: false
            SystemClock { id: sysClock; precision: SystemClock.Minutes }
            readonly property var currentDate: sysClock.date
            readonly property string hoursStr: {
                if (Settings.clock24) { var h24 = currentDate.getHours(); return (h24 < 10 ? "0" : "") + h24; }
                var h = currentDate.getHours() % 12;
                return (h === 0 ? 12 : h).toString();
            }
            readonly property string minutesStr: {
                var m = currentDate.getMinutes();
                return (m < 10 ? "0" : "") + m;
            }
            readonly property string amPmStr: currentDate.getHours() >= 12 ? "PM" : "AM"

            Behavior on width {
                NumberAnimation { duration: Theme.durSlow; easing.type: Easing.OutBack; easing.overshoot: 1.2 }
            }

            Timer {
                id: dateTempTimer
                interval: 2500
                onTriggered: clockSocket.showDateTemp = false
            }

            KeycapShadow {
                target: clockCap
                offset: 3
                radius: Theme.rChip
            }

            Rectangle {
                id: clockCap
                width: parent.width
                height: parent.height
                radius: Theme.rChip
                color: clockMouse.containsMouse || AppState.clockOpen ? Theme.peach : Theme.base
                Behavior on color { ColorAnimation { duration: Theme.durFast } }
                border.color: Theme.line
                border.width: 1.5
                transform: Translate {
                    x: clockMouse.pressed ? 2 : (clockMouse.containsMouse ? -1 : 0)
                    y: clockMouse.pressed ? 2 : (clockMouse.containsMouse ? -1 : 0)
                    Behavior on x { NumberAnimation { duration: Theme.durInstant } }
                    Behavior on y { NumberAnimation { duration: Theme.durInstant } }
                }
                Row {
                    id: timeRow
                    anchors.centerIn: parent
                    spacing: Theme.spXs
                    Text {
                        id: timeText
                        text: clockSocket.showDateTemp
                            ? Qt.formatDateTime(sysClock.date, "ddd, d MMM")
                            : clockSocket.hoursStr + ":" + clockSocket.minutesStr
                        font.features: ({ "tnum": 1 })
                        font.family: Theme.fontBold
                        font.bold: true
                        font.pixelSize: 12
                        color: Theme.textOn(clockCap.color)
                    }
                    Text {
                        text: clockSocket.amPmStr
                        visible: !Settings.clock24 && !clockSocket.showDateTemp
                        font.family: Theme.fontBold
                        font.bold: true
                        font.pixelSize: Theme.fsCaption
                        color: Theme.textOn(clockCap.color)
                        opacity: 0.65
                        anchors.baseline: timeText.baseline
                    }
                }
            }

            MouseArea {
                id: clockMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: (mouse) => {
                    if (mouse.button === Qt.RightButton) {
                        clockSocket.showDateTemp = true;
                        dateTempTimer.restart();
                    } else {
                        AppState.clockOpen = !AppState.clockOpen;
                    }
                }
            }
        }
    }

    // ── Bell ──
    Component {
        id: bellC
        KeycapButton {
            width: 30; height: 28
            radius: Theme.rChip
            shadowOffset: 3
            icon: AppState.dnd ? "󰂛" : "󰂚"
            iconSize: 13
            color: Theme.rose
            onClicked: (mouse) => {
                if (mouse.button === Qt.RightButton) {
                    AppState.dnd = !AppState.dnd;
                } else {
                    AppState.hasUnreadDndNotifs = false;
                    AppState.notificationsOpen = !AppState.notificationsOpen;
                }
            }
        }
    }
}
