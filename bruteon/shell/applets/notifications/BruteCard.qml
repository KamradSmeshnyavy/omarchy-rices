import QtQuick
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Widgets
import "../../components"
import "../../services"

// omarchy: адаптер. Его карточка уведомления (applets/Notifications.qml, делегат всплывашки) почти дословно — для
// kamradsmeshnyavy.notifications (NotificationCard.qml, bruteon: true). Его сервер уведомлений не поднимаем (у Omarchy
// он свой): карточке отдаётся объект `notification` (appName, summary, body, image, appIcon, urgency, _close, _open),
// время жизни ведёт Omarchy — полоска внизу тает за его «Popup duration» только для вида, сама ничего не закрывает.
Item {
    id: root

    property var notification: ({})
    readonly property var modelData: notification || ({})

    implicitWidth: 360
    width: 360
    implicitHeight: Math.max(84, contentLayout.implicitHeight + 28)
    height: implicitHeight
    property real progressValue: 1.0

    function iconSource(name) {
        var v = String(name || "");
        if (v === "") return "";
        if (v.indexOf("file://") === 0 || v.indexOf("image://") === 0) return v;
        if (v.charAt(0) === "/") return "file://" + v;
        return Quickshell.iconPath(v, true);
    }

    KeycapShadow {
        target: notifCard
        offset: 4
        radius: notifCard.radius
        z: -1
    }

    Rectangle {
        id: notifCard
        anchors.fill: parent
        radius: Theme.rCard
        clip: true
        color: Theme.base
        border.color: Theme.line
        border.width: root.modelData.urgency === 2 ? 2.5 : 1.5

        property bool isHovered: cardMouseArea.containsMouse
        property bool isPressed: cardMouseArea.pressed

        transform: Translate {
            x: notifCard.isPressed ? 3 : (notifCard.isHovered ? -2 : 0)
            y: notifCard.isPressed ? 3 : (notifCard.isHovered ? -2 : 0)
            Behavior on x { NumberAnimation { duration: Theme.durInstant; easing.type: Easing.OutCubic } }
            Behavior on y { NumberAnimation { duration: Theme.durInstant; easing.type: Easing.OutCubic } }
        }

        RowLayout {
            id: contentLayout
            anchors { top: parent.top; left: parent.left; right: parent.right; margins: 12 }
            spacing: Theme.spMd

            // Icon
            Rectangle {
                Layout.preferredWidth: 38
                Layout.preferredHeight: 38
                Layout.alignment: Qt.AlignTop
                radius: Theme.rCard
                color: Theme.container
                border.color: Theme.line
                border.width: 1.2

                Image {
                    id: appImg
                    anchors.fill: parent
                    anchors.margins: 2
                    source: root.iconSource(root.modelData.image)
                    fillMode: Image.PreserveAspectFit
                    visible: Theme.software
                }
                Rectangle { id: appImgMask; anchors.fill: appImg; radius: Theme.rCard; visible: false }
                OpacityMask {
                    anchors.fill: appImg
                    source: appImg
                    maskSource: appImgMask
                    visible: !Theme.software && (root.modelData.image || "") !== ""
                    z: 1
                }
                IconImage {
                    anchors.fill: parent
                    anchors.margins: Theme.spSm
                    source: root.iconSource(root.modelData.appIcon)
                    visible: (root.modelData.image || "") === "" && source != ""
                    z: 2
                }
                Text {
                    anchors.centerIn: parent
                    text: "󰂚"
                    font.family: Theme.font
                    font.pixelSize: 22
                    color: Theme.ink
                    visible: (root.modelData.image || "") === "" && root.iconSource(root.modelData.appIcon) === ""
                    z: 2
                }
            }

            // Body
            ColumnLayout {
                Layout.fillWidth: true
                spacing: Theme.spXs

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        Layout.fillWidth: true
                        text: (root.modelData.appName || "System").toUpperCase()
                        font.family: Theme.fontMedium; font.weight: Font.Medium
                        font.pixelSize: Theme.fsCaption
                        font.letterSpacing: 0.5
                        color: Theme.ink
                        opacity: Theme.muted
                        elide: Text.ElideRight
                    }
                    KeycapButton {
                        Layout.preferredWidth: 18
                        Layout.preferredHeight: 18
                        width: 18; height: 18
                        radius: 4
                        icon: ""
                        iconSize: 9
                        color: Theme.base
                        hoverColor: Theme.rose
                        onClicked: if (typeof root.modelData._close === "function") root.modelData._close()
                    }
                }

                Text {
                    Layout.fillWidth: true
                    text: root.modelData.summary || ""
                    font.family: Theme.fontBold; font.weight: Font.Bold
                    font.pixelSize: Theme.fsTitle
                    color: Theme.ink
                    wrapMode: Text.Wrap
                    textFormat: Text.PlainText
                }

                Text {
                    Layout.fillWidth: true
                    visible: text !== ""
                    text: root.modelData.body || ""
                    maximumLineCount: 4
                    elide: Text.ElideRight
                    font.family: Theme.font
                    font.pixelSize: Theme.fsSmall
                    color: Theme.ink
                    opacity: 0.7
                    wrapMode: Text.Wrap
                    textFormat: Text.PlainText
                }
            }
        }

        MouseArea {
            id: cardMouseArea
            anchors.fill: parent
            z: -1
            hoverEnabled: true
            onClicked: if (typeof root.modelData._open === "function") root.modelData._open()
        }

        Item {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            height: 3
            width: parent.width * root.progressValue
            clip: true
            visible: root.modelData.urgency !== 2
            Rectangle {
                width: notifCard.width
                height: notifCard.radius * 2
                radius: notifCard.radius
                color: Theme.ink
                opacity: 0.6
                anchors.bottom: parent.bottom
                anchors.left: parent.left
            }
        }

        NumberAnimation {
            target: root
            property: "progressValue"
            from: 1.0
            to: 0.0
            duration: Settings.notifTimeout * 1000
            running: root.modelData.urgency !== 2
            paused: cardMouseArea.containsMouse
        }
    }
}
