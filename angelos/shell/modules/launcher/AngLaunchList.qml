import QtQuick
import "../../config"
import "../../services"
import "../../widgets"

// omarchy: адаптер. Лаунчер Omarchy (kamradsmeshnyavy.menu, скин angelos) в виде его «Пуска» (modules/bar/
// StartMenuBody.qml): окно PxBox с жёсткой тенью, шапка — его AngelLogo, строка поиска «type to search ♡», пункты —
// его PxMenuItem со значками. Модель, выбор и запуск — у лаунчера Omarchy (AngView.qml); сюда приходят строки
// {label, kind, appIcon, icon} и номер выбранной, назад уходят сигналы.
PxBox {
    id: root

    property var rows: []
    property int current: 0
    property string query: ""
    property string title: ""
    property var iconFor: null            // appIcon → url (iconResolver лаунчера)
    signal picked(int index)
    signal hovered(int index)

    readonly property int rowH: Theme.u * 12
    readonly property int visibleRows: 14
    width: Theme.u * 160
    height: head.height + search.height + Math.min(rows.length, visibleRows) * rowH + Theme.u * 10
    color: Theme.menuSurface
    shadow: true

    Column {
        anchors.fill: parent
        anchors.margins: Theme.u * 2

        Item {
            id: head
            width: parent.width
            height: Theme.u * 18
            Rectangle {
                anchors.fill: parent
                color: Theme.menuHeader
            }
            AngelLogo {
                anchors.centerIn: parent
            }
        }

        Item {
            id: search
            width: parent.width
            height: Theme.u * 12
            PxText {
                anchors.left: parent.left
                anchors.leftMargin: Theme.u * 4
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - Theme.u * 8
                elide: Text.ElideRight
                text: root.query !== "" ? "> " + root.query + "▌" : (root.title && root.title !== "Apps" && root.title !== "Go" ? root.title : I18n.t("печатай — поиск ♡", "type to search ♡"))
                dim: root.query === ""
            }
            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: Math.max(1, Theme.u / 2)
                color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.15)
            }
        }

        ListView {
            id: list
            width: parent.width
            height: Math.min(root.rows.length, root.visibleRows) * root.rowH
            clip: true
            interactive: false
            model: root.rows
            currentIndex: root.current
            highlightFollowsCurrentItem: true
            highlightMoveDuration: 0
            delegate: PxMenuItem {
                required property var modelData
                required property int index
                width: list.width
                height: root.rowH
                text: modelData.label || ""
                icon: modelData.appIcon && root.iconFor ? "" : (modelData.kind === "menu" ? "folder" : "heart")
                hint: modelData.kind === "menu" ? "▸" : ""
                highlighted: root.current === index
                hoverLights: false
                onTriggered: root.picked(index)
                HoverHandler {
                    onHoveredChanged: if (hovered)
                        root.hovered(index)
                }
                Image {
                    visible: !!(modelData.appIcon && root.iconFor)
                    anchors.left: parent.left
                    anchors.leftMargin: Theme.u * 3
                    anchors.verticalCenter: parent.verticalCenter
                    width: Theme.u * 8
                    height: width
                    sourceSize: Qt.size(width, height)
                    source: visible ? root.iconFor(modelData.appIcon) : ""
                }
            }
        }
    }
}
