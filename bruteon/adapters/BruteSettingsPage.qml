import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "./components"
import "./services"
import "./applets/settings"
import "./applets/tasks"

// omarchy: адаптер. Его страницы настроек (applets/SettingsPanel.qml, содержимое страниц почти дословно) для панели
// настроек Omarchy в облике Bruteon (SheetBrute.qml, Super+Alt+I) — она грузит этот файл Loader-ом и задаёт page.
// Его синглтоны общие с хостом (тот же путь ~/.local/share/omarchy-bruteon/shell).
// Отличия от него:
//   • «Горячие клавиши» нет — его binds.py переписывает строки ~/.config/hypr/hyprland.lua, а клавиши Omarchy живут
//     в своих файлах;
//   • «Не беспокоить» — у уведомлений Omarchy (omarchy-shell notifications toggleDnd / dndState); длительности его
//     всплывашек нет — уведомления показывает Omarchy;
//   • «Система»: обои / питание — его апплеты, блокировка — omarchy-system-lock, перезапуск — omarchy-restart-shell,
//     папка — ~/.config/omarchy/bruteon.
Item {
    id: root

    // 0 Appearance · 1 Time & Weather · 2 Notifications · 3 Dynamic Island · 4 System
    property int page: 0
    signal closeRequested()
    readonly property var pages: [
        { name: "Appearance", icon: "󰏘" },
        { name: "Time & Weather", icon: "󰥔" },
        { name: "Notifications", icon: "󰂚" },
        { name: "Dynamic Island", icon: "󰍹" },
        { name: "System", icon: "󰒓" }
    ]

    implicitHeight: pageCol.implicitHeight

    readonly property var islandGroups: [
        { caption: "MAIN ISLAND", items: [
            { key: "islandMusic", title: "Music", desc: "Now playing, lyrics and controls" },
            { key: "islandOsd", title: "Volume & brightness", desc: "Sliders when you change levels" },
            { key: "islandBluetooth", title: "Bluetooth", desc: "Device connect popups" },
            { key: "islandWifi", title: "Wi-Fi", desc: "Connect and disconnect popups" },
            { key: "islandTimers", title: "Timers", desc: "Pomodoro and stopwatch" },
            { key: "islandReminders", title: "Reminders", desc: "Tasks due soon and calendar days" }
        ] },
        { caption: "STATUS PILLS", items: [
            { key: "islandUpdates", title: "Updates", desc: "Available updates and install progress" },
            { key: "islandDownloads", title: "Downloads", desc: "Progress and finished popups" },
            { key: "islandBattery", title: "Battery", desc: "Low battery and charging" },
            { key: "islandPrivacy", title: "Camera & mic", desc: "Shows when they are in use" },
            { key: "islandClipboard", title: "Clipboard", desc: "A flash when you copy something" },
            { key: "islandScreenshots", title: "Screenshots", desc: "A flash when you take a screenshot" },
            { key: "islandRecording", title: "Screen recording", desc: "A timer while the screen is recorded" },
            { key: "islandLockKeys", title: "Lock keys", desc: "Caps Lock and Num Lock" },
            { key: "islandPassword", title: "Password prompts", desc: "A terminal waiting for sudo" }
        ] }
    ]

    // «Не беспокоить» Omarchy
    property bool dnd: false
    Process {
        id: dndProc
        command: ["omarchy-shell", "notifications", "dndState"]
        stdout: StdioCollector { onStreamFinished: root.dnd = text.trim() === "on" }
    }
    onPageChanged: if (page === 2) dndProc.running = true
    Component.onCompleted: dndProc.running = true

    ColumnLayout {
        id: pageCol
        width: root.width
        spacing: 0

        // Appearance
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            visible: root.page === 0

            Text {
                text: "THEME"
                font.family: Theme.fontBold; font.weight: Font.Bold; font.pixelSize: Theme.fsCaption
                color: Theme.ink; opacity: 0.5
                Layout.bottomMargin: 8
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.spMd

                Repeater {
                    model: [
                        { label: "Light", mode: 0, icon: "󰖨" },
                        { label: "Dark", mode: 1, icon: "󰖔" },
                        { label: "Auto", mode: 2, icon: "󰔟" }
                    ]
                    delegate: ThemeTile {
                        required property var modelData
                        Layout.fillWidth: true
                        Layout.preferredHeight: 104
                        label: modelData.label
                        icon: modelData.icon
                        mode: modelData.mode
                        selected: Settings.themeMode === modelData.mode
                        onPicked: Settings.themeMode = modelData.mode
                    }
                }
            }

            Item { Layout.preferredHeight: 14 }

            SettingRow {
                title: "Auto schedule"
                desc: "Dark from"
                dimmed: Settings.themeMode !== 2
                Stepper {
                    value: Settings.darkFrom; from: 0; to: 23; format: (h) => Settings.hourLabel(h); valueWidth: 60
                    onMoved: (v) => { if (Settings.themeMode === 2) Settings.darkFrom = v; }
                }
            }

            SettingRow {
                title: "Until"
                desc: "Light again at"
                dimmed: Settings.themeMode !== 2
                Stepper {
                    value: Settings.darkTo; from: 0; to: 23; format: (h) => Settings.hourLabel(h); valueWidth: 60
                    onMoved: (v) => { if (Settings.themeMode === 2) Settings.darkTo = v; }
                }
            }

            SettingRow {
                title: "Shadow depth"
                desc: "How far cards and keys drop their hard shadow"
                Stepper {
                    value: Settings.shadowDepth; from: 0; to: 2; step: 0.25; decimals: 2; suffix: "×"
                    onMoved: (v) => Settings.shadowDepth = v
                }
            }
        }

        // Time
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            visible: root.page === 1

            SettingRow {
                title: "24-hour clock"
                desc: "Bar, dashboard, calendar and lock screen"
                KeycapSwitch {
                    checked: Settings.clock24
                    onToggled: (v) => Settings.clock24 = v
                }
            }

            SettingRow {
                title: "Temperature unit"
                desc: "Weather widgets"
                Segmented {
                    model: ["°C", "°F"]
                    currentIndex: Settings.tempF ? 1 : 0
                    onPicked: (i) => Settings.tempF = (i === 1)
                }
            }
        }

        // Notifications
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            visible: root.page === 2

            SettingRow {
                title: "Do not disturb"
                desc: "Silence popups, keep them in the notification history"
                KeycapSwitch {
                    checked: root.dnd
                    onColor: Theme.rose
                    onToggled: (v) => {
                        root.dnd = v;
                        Quickshell.execDetached(["omarchy-shell", "notifications", "toggleDnd"]);
                    }
                }
            }

            SettingRow {
                title: "Visualizer"
                desc: "Audio bars in the player and on the island"
                KeycapSwitch {
                    checked: Settings.visualizer
                    onToggled: (v) => Settings.visualizer = v
                }
            }
        }

        // Island
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            visible: root.page === 3

            Repeater {
                model: root.islandGroups
                delegate: ColumnLayout {
                    id: group
                    required property var modelData
                    required property int index
                    Layout.fillWidth: true
                    spacing: 0

                    Text {
                        text: group.modelData.caption
                        font.family: Theme.fontBold; font.weight: Font.Bold; font.pixelSize: Theme.fsCaption
                        color: Theme.ink; opacity: 0.5
                        Layout.topMargin: group.index === 0 ? 0 : Theme.spLg
                        Layout.bottomMargin: 2
                    }

                    Repeater {
                        model: group.modelData.items
                        delegate: SettingRow {
                            id: srow
                            required property var modelData
                            title: modelData.title
                            desc: modelData.desc
                            KeycapSwitch {
                                checked: Settings[srow.modelData.key]
                                onToggled: (v) => Settings[srow.modelData.key] = v
                            }
                        }
                    }
                }
            }
        }

        // System
        ColumnLayout {
            Layout.fillWidth: true
            spacing: Theme.spMd
            visible: root.page === 4

            Text {
                text: "QUICK ACTIONS"
                font.family: Theme.fontBold; font.weight: Font.Bold; font.pixelSize: Theme.fsCaption
                color: Theme.ink; opacity: 0.5
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                rowSpacing: 12
                columnSpacing: 12

                Repeater {
                    model: [
                        { icon: "󰸉", text: "Wallpaper", act: "wallpaper" },
                        { icon: "󰌾", text: "Lock screen", act: "lock" },
                        { icon: "󰐥", text: "Power menu", act: "power" },
                        { icon: "󰑓", text: "Restart shell", act: "reload" },
                        { icon: "󰉋", text: "Open config folder", act: "folder" },
                        { icon: "󰃭", text: "Calendar", act: "clock" }
                    ]
                    delegate: KeycapButton {
                        required property var modelData
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        radius: Theme.rCard
                        shadowOffset: 2
                        icon: modelData.icon
                        text: modelData.text
                        iconSize: 14
                        textSize: Theme.fsBody
                        hoverColor: Theme.peach
                        onClicked: root.runAction(modelData.act)
                    }
                }
            }

            Text {
                text: "Bruteon settings are stored in ~/.config/omarchy/bruteon/settings.json."
                font.family: Theme.font; font.pixelSize: Theme.fsCaption
                color: Theme.ink; opacity: 0.5
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }
        }
    }

    function runAction(a) {
        if (a === "folder") { Quickshell.execDetached(["xdg-open", Quickshell.env("HOME") + "/.config/omarchy/bruteon"]); return; }
        root.closeRequested();
        if (a === "reload") Quickshell.execDetached(["omarchy-restart-shell"]);
        else if (a === "lock") Quickshell.execDetached(["omarchy-system-lock"]);
        else if (a === "wallpaper") AppState.wallpaperOpen = true;
        else if (a === "power") AppState.powerOpen = true;
        else if (a === "clock") AppState.clockOpen = true;
    }
}
