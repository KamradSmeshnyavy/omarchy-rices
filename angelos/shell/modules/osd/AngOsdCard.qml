import QtQuick
import "../../config"
import "../../widgets"

// omarchy: адаптер. Карточка его OSD (modules/osd/Osd.qml: PxBox u·17, значок, десять сердечек-шкала, проценты) —
// разметка его, но значения приходят свойствами: у нас громкость, яркость и микрофон знает стоковый OSD Omarchy,
// его Osd.qml (своё окно и свои слушатели) не используется. Хост — kamradsmeshnyavy.osd/AngOsd.qml.
PxBox {
    id: box

    property string kind: "volume"     // volume | mic | brightness | kbd | layout | message
    property real meter: 0             // 0…1 (громкость может быть больше 1)
    property bool muted: false
    property string label: ""          // для layout / message
    property bool shown: true
    readonly property bool compactLayout: kind === "layout" || kind === "message"

    width: row.implicitWidth + Theme.u * (compactLayout ? 10 : 14)
    height: compactLayout ? Theme.u * 15 : Theme.u * 17
    color: Theme.panel
    shadow: Config.appearance.shadows
    opacity: shown ? 1 : 0
    Behavior on opacity {
        NumberAnimation {
            duration: Motion.ms(Theme.fast)
        }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: Theme.u * 4

        PxIcon {
            anchors.verticalCenter: parent.verticalCenter
            name: box.kind === "brightness" ? "sun" : box.kind === "kbd" || box.kind === "layout" ? "keyboard" : box.kind === "mic" ? (box.muted ? "micMute" : "mic") : box.kind === "message" ? "bell" : (box.muted ? "speakerMute" : "speaker")
        }
        PxHearts {
            visible: !box.compactLayout
            anchors.verticalCenter: parent.verticalCenter
            count: 10
            pixel: Math.max(1, Theme.u - 1)
            value: box.muted ? 0 : Math.min(1, box.meter)
            fill: box.meter > 1 && box.kind === "volume" ? Theme.danger : Theme.accent
        }
        PxText {
            anchors.verticalCenter: parent.verticalCenter
            text: box.compactLayout ? box.label : box.muted ? (box.kind === "mic" ? I18n.t("выкл", "off") : I18n.t("тихо", "Quiet")) : Math.round(box.meter * 100) + "%"
            font.bold: box.compactLayout
        }
    }
}
