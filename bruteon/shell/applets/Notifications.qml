import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.Notifications
import Quickshell.Widgets
import Qt5Compat.GraphicalEffects
import "../components"
import "../services"
import "./notifications"

Scope {  // omarchy: в плагине — Scope (корень оболочки — Omarchy)
    id: root

    property bool isReady: false
    property var activeNotificationQueue: []
    property var groups: ({})
    property int groupTick: 0
    property int nextUid: 0

    function clearHistoryImage(uid) {
        for (var i = 0; i < historyModel.count; i++) {
            if (historyModel.get(i).uid === uid) {
                historyModel.setProperty(i, "image", "");
                return;
            }
        }
    }

    function iconSource(name) {
        if (!name) return "";
        if (name.indexOf("/") === 0) return "file://" + name;
        if (name.indexOf("://") !== -1) return name;
        return Quickshell.iconPath(name, true);
    }

    // State
    Connections {
        target: AppState
        function onNotificationsOpenChanged() {
            if (AppState.notificationsOpen) {
                root.isReady = true;
                AppState.hasUnreadDndNotifs = false;
            } else if (root.isReady) {
                root.closeSidebar();
            }
        }
    }

    function closeSidebar() {
        if (!root.isReady) return;
        root.isReady = false;
        AppState.notificationsOpen = false;
    }

    // Motion
    SidebarMotion {
        id: motion
        open: root.isReady
        direction: 1
    }

    Component.onCompleted: {
        if (AppState.notificationsOpen) {
            root.isReady = true;
            AppState.hasUnreadDndNotifs = false;
        }
    }

    ListModel {
        id: historyModel
    }

    // History
    FileView {
        id: historyFile
        path: ""  // omarchy: история — Omarchy (omHistory)
        onAdapterUpdated: historyFile.writeAdapter()

        onLoaded: {
            if (historyAdapter.notifications && historyAdapter.notifications.length > 0) {
                historyModel.clear();
                for (var i = 0; i < historyAdapter.notifications.length; i++) {
                    var n = Object.assign({}, historyAdapter.notifications[i]);
                    n.uid = -1;
                    if (String(n.image || "").indexOf("image://qsimage") === 0) n.image = "";
                    historyModel.append(n);
                }
            }
        }

        onLoadFailed: {
            historyAdapter.notifications = [];
        }

        JsonAdapter {
            id: historyAdapter
            property var notifications: []
        }
    }

    Timer {
        id: saveHistoryTimer
        interval: 300
        running: false
        repeat: false
        onTriggered: {
            root.syncHistoryToFile();
        }
    }

    function syncHistoryToFile() {
        var arr = [];
        for (var i = 0; i < historyModel.count; i++) {
            var item = historyModel.get(i);
            arr.push({
                "appName": item.appName || "",
                "summary": item.summary || "",
                "body": item.body || "",
                "icon": item.icon || "",
                "image": String(item.image || "").indexOf("image://qsimage") === 0 ? "" : (item.image || ""),
                "urgency": item.urgency !== undefined ? item.urgency : 1,
                "time": item.time || ""
            });
        }
        historyAdapter.notifications = arr;
        historyFile.writeAdapter();
    }

    function clearHistory() {
        Quickshell.execDetached(["omarchy-shell", "notifications", "clear"]);  // omarchy: и историю Omarchy
        historyModel.clear();
        historyAdapter.notifications = [];
        AppState.hasUnreadDndNotifs = false;
        historyFile.writeAdapter();
    }

    // omarchy: свой сервер уведомлений не поднимаем — он у Omarchy; его всплывашки рисует kamradsmeshnyavy.notifications
    // его карточкой (BruteCard.qml), а боковая панель показывает историю Omarchy (~/.local/state/omarchy/notifications/history)
    Process {
        id: omHistory
        command: ["sh", "-c", "for f in \"$HOME\"/.local/state/omarchy/notifications/history/*.json; do [ -f \"$f\" ] && cat \"$f\" && echo; done"]
        stdout: StdioCollector {
            onStreamFinished: {
                var rows = text.split("\n").filter(function(l) { return l.trim() !== ""; }).map(function(l) {
                    try { return JSON.parse(l); } catch (e) { return null; }
                }).filter(function(x) { return x; });
                rows.sort(function(a, b) { return (b.timestamp || 0) - (a.timestamp || 0); });
                historyModel.clear();
                rows.slice(0, 50).forEach(function(n) {
                    historyModel.append({ "appName": n.app || "System", "summary": n.summary || "", "body": n.body || "",
                        "icon": n.appIcon || "", "image": n.image || "", "uid": -1, "urgency": n.urgency !== undefined ? n.urgency : 1,
                        "time": Qt.formatDateTime(new Date(n.timestamp || 0), Settings.timeFmt(false)) });
                });
            }
        }
    }
    Connections {
        target: AppState
        function onNotificationsOpenChanged() { if (AppState.notificationsOpen) omHistory.running = true; }
    }

    Shortcut {
        sequence: "Escape"
        enabled: root.isReady
        onActivated: {
            root.closeSidebar();
        }
    }

    PanelWindow {
        id: sidebarWindow
        focusable: AppState.notificationsOpen && root.isReady
        visible: true
        implicitWidth: 460

        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: (AppState.notificationsOpen && root.isReady) ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
        exclusionMode: ExclusionMode.Ignore

        anchors {
            top: true
            bottom: true
            right: true
        }

        color: "transparent"

        Region {
            id: emptyMask
        }

        mask: motion.shown ? shownMask : emptyMask

        Region {
            id: shownMask
            y: 54
            width: sidebarWindow.width
            height: Math.max(0, sidebarWindow.height - 54)
        }

        // Outside click
        HyprlandFocusGrab {
            windows: AppState.barWindow ? [ sidebarWindow, AppState.barWindow ] : [ sidebarWindow ]
            active: root.isReady
            onCleared: root.closeSidebar()
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.isReady
            onClicked: root.closeSidebar()

            Rectangle {
                anchors.fill: parent
                color: "transparent"
                opacity: 0.0
                visible: false

                Behavior on opacity {
                    NumberAnimation { duration: Theme.durSlow; easing.type: Easing.OutCubic }
                }
            }
        }

        Item {
            id: contentArea
            anchors.top: parent.top
            anchors.topMargin: 54
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right

            Item {
                id: sidebar
                width: 320

                readonly property real maxHeight: contentArea.height - 24
                readonly property int fitRows: Math.max(1, Math.floor((maxHeight - 80) / historyList.rowH))
                readonly property real wantHeight: historyModel.count > 0 ? 80 + Math.min(historyModel.count, fitRows) * historyList.rowH : 290
                height: Math.round(Math.max(290, Math.min(maxHeight, wantHeight)))
                Behavior on height { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.OutCubic } }
                anchors.right: parent.right
                anchors.rightMargin: Theme.spXl
                anchors.top: parent.top
                anchors.topMargin: Theme.spMd

                MouseArea {
                    anchors.fill: parent
                    onClicked: (mouse) => { mouse.accepted = true; }
                }

                Item {
                    id: notifCenterWidget
                    anchors.fill: parent

                    // Motion
                    visible: motion.drawn
                    opacity: motion.opacityValue
                    scale: motion.scaleValue
                    transformOrigin: Item.Right
                    transform: Translate { x: motion.offsetValue }

                    KeycapShadow {
                        target: sidebarBody
                        offset: 4
                        radius: sidebarBody.radius
                        z: -1
                    }

                    // Sidebar body
                    Rectangle {
                        id: sidebarBody
                        anchors.fill: parent
                        radius: Theme.rCard
                        border.color: Theme.lineOuter
                        border.width: 2.0
                        color: Theme.panel
                        clip: true
                        focus: true

                        Keys.onPressed: (event) => {
                            if (event.key === Qt.Key_Escape) {
                                root.closeSidebar();
                                event.accepted = true;
                            }
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: Theme.spLg
                            spacing: Theme.spMd

                            // Header
                            RowLayout {
                                id: widgetHeader
                                Layout.fillWidth: true
                                spacing: Theme.spSm

                                Item {
                                    width: 22
                                    height: 22
                                    Layout.alignment: Qt.AlignVCenter

                                    KeycapShadow {
                                        offset: 1.2
                                        radius: Theme.rChip
                                    }

                                    Rectangle {
                                        id: fill7
                                        anchors.fill: parent
                                        radius: Theme.rChip
                                        color: Theme.rose
                                        border.color: Theme.line
                                        border.width: 1.2

                                        Text {
                                            anchors.centerIn: parent
                                            text: ""
                                            font.family: Theme.font
                                            font.pixelSize: 11
                                            color: Theme.textOn(fill7.color)
                                        }
                                    }
                                }

                                Text {
                                    text: "Notifications"
                                    font.family: Theme.fontBold; font.weight: Font.Bold
                                    font.pixelSize: Theme.fsTitle
                                    color: Theme.ink
                                }

                                Item {
                                    visible: historyModel.count > 0
                                    width: countText.implicitWidth + 12
                                    height: 18
                                    Layout.alignment: Qt.AlignVCenter

                                    KeycapShadow {
                                        offset: 1.2
                                        radius: Theme.rChip
                                    }

                                    Rectangle {
                                        id: fill8
                                        anchors.fill: parent
                                        radius: Theme.rChip
                                        color: Theme.rose
                                        border.color: Theme.line
                                        border.width: 1.2

                                        Text {
                                            id: countText
                                            anchors.centerIn: parent
                                            text: historyModel.count.toString()
                                            font.family: Theme.fontBold; font.weight: Font.Bold
                                            font.pixelSize: Theme.fsCaption
                                            color: Theme.textOn(fill8.color)
                                        }
                                    }
                                }

                                Item { Layout.fillWidth: true }

                                KeycapButton {
                                    id: clearBtn
                                    width: 64
                                    height: 22
                                    radius: Theme.rChip
                                    shadowOffset: 1.5
                                    icon: "󰆴"
                                    text: "Clear"
                                    iconSize: 10
                                    textSize: Theme.fsCaption
                                    color: Theme.base
                                    hoverColor: Theme.rose
                                    visible: historyModel.count > 0
                                    onClicked: {
                                        if (historyModel.count > 0) {
                                            root.clearHistory();
                                        }
                                    }
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                height: 1.5
                                color: Theme.line
                                opacity: Theme.isDark ? 0.9 : 0.2
                            }

                            // History
                            HistoryList {
                                id: historyList
                                panel: root
                                historyModel: historyModel
                                saveHistoryTimer: saveHistoryTimer
                            }

                            EmptyState {
                                id: emptyStateContainer
                                panel: root
                                historyModel: historyModel
                            }
                        }

                    }
                }
            }
        }
    }
}
