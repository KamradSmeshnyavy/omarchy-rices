import QtQuick
import Quickshell
import Quickshell.Widgets
import "../.."

// caelestia: лаунчер варианта Skew — ряд полос вместо списка: выбранная широкая, с большим значком и названием, остальные
// узкие. Наклон общий у всего лаунчера (его даёт ScreenScope), поэтому полосы здесь прямые, а значки и подписи наклонены
// обратно и стоят ровно.
Item {
  id: root
  required property var rows
  property int current: 0
  signal picked(var row)
  signal stepped(int delta)

  readonly property real thin: Tk.px(74)
  readonly property real wide: Tk.px(210)
  readonly property real gap: Tk.px(8)
  readonly property real step: thin + gap
  readonly property real full: rows.length * step - gap + wide - thin
  // Выбранная — посередине, но пустого места по краям не бывает; короткий ряд стоит по центру
  property real scroll: full <= width ? (full - width) / 2 : Math.max(0, Math.min(full - width, current * step + wide / 2 - width / 2))
  Behavior on scroll { Anim { type: "fastSpatial" } }

  implicitWidth: wide + step * 8
  implicitHeight: Tk.px(330)

  component Upright: Matrix4x4 {
    property real half
    matrix: Qt.matrix4x4(1, Tk.shear, 0, -Tk.shear * half, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)
  }

  WheelHandler {
    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
    property real acc: 0
    onWheel: e => {
      acc += e.angleDelta.y !== 0 ? e.angleDelta.y : e.angleDelta.x
      if (Math.abs(acc) >= 120) { root.stepped(acc > 0 ? -1 : 1); acc = 0 }
    }
  }

  Repeater {
    model: ScriptModel { values: root.rows }
    Item {
      id: slice
      required property var modelData
      required property int index
      readonly property bool here: index === root.current
      readonly property var app: modelData && modelData.command !== undefined && modelData.icon !== undefined && modelData.id !== undefined ? modelData : null
      readonly property bool inside: x > -1 && x + width < root.width + 1
      readonly property string label: modelData ? modelData.name || "" : ""
      x: index * root.step + (index > root.current ? root.wide - root.thin : 0) - root.scroll
      Behavior on x { enabled: slice.near; Anim { type: "fastSpatial" } }
      width: here ? root.wide : root.thin
      Behavior on width { enabled: slice.near; Anim { type: "fastSpatial" } }
      readonly property bool near: Math.abs(index - root.current) < 14
      height: root.height
      opacity: inside ? 1 : 0
      visible: opacity > 0
      Behavior on opacity { Anim { type: "effects" } }

      Elevation { anchors.fill: parent; radius: 0; level: Config.o.appearance.shadow ? 2 : 0 }
      Rectangle {
        anchors.fill: parent
        color: slice.here ? Colours.m3primaryContainer : Colours.m3surface
        border.width: 2
        border.color: slice.here ? Colours.m3primary : Colours.m3surfaceContainerHighest
        Behavior on color { CAnim {} }
        Behavior on border.color { CAnim {} }
        StateLayer { onClicked: root.picked(slice.modelData) }
      }
      Item {
        id: glyph
        property real side: slice.here ? Tk.px(84) : Tk.px(38)
        width: side; height: side
        Behavior on side { Anim { type: "fastSpatial" } }
        anchors.horizontalCenter: parent.horizontalCenter
        y: slice.height * (slice.here ? 0.36 : 0.5) - height / 2
        Behavior on y { Anim { type: "fastSpatial" } }
        transform: Upright { half: glyph.height / 2 }
        IconImage {
          id: pic
          anchors.fill: parent
          visible: !!slice.app
          asynchronous: true
          implicitSize: Tk.px(84)
          source: slice.app && slice.visible ? IconFiles.source(slice.app.icon, "image-missing") : ""
        }
        // Файла значка нет — первая буква названия
        MText {
          anchors.centerIn: parent
          visible: !!slice.app && (pic.status === Image.Error || pic.status === Image.Null)
          text: slice.label.charAt(0).toUpperCase()
          font.pixelSize: glyph.side * 0.8
          weight: Font.Bold
          color: slice.here ? Colours.m3onPrimaryContainer : Colours.m3onSurface
        }
        MIcon {
          anchors.centerIn: parent
          visible: !slice.app
          text: slice.app || !slice.modelData ? "" : slice.modelData.icon || ""
          size: glyph.side * 0.8
          color: slice.here ? Colours.m3onPrimaryContainer : Colours.m3onSurface
        }
      }
      Column {
        id: words
        anchors.horizontalCenter: parent.horizontalCenter
        // Подпись ниже середины, а полоса там уходит влево — нижний край не задевает
        y: slice.height * 0.62
        width: root.wide - Tk.padding.large * 2
        spacing: Tk.spacing.extraSmall
        opacity: slice.here ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { Anim { type: "effects" } }
        transform: Upright { half: words.height / 2 }
        MText {
          width: parent.width
          horizontalAlignment: Text.AlignHCenter
          wrapMode: Text.Wrap
          maximumLineCount: 2
          elide: Text.ElideRight
          text: slice.label
          font.pointSize: Tk.title.small
          weight: Font.Bold
          color: Colours.m3onPrimaryContainer
        }
        MText {
          width: parent.width
          horizontalAlignment: Text.AlignHCenter
          wrapMode: Text.Wrap
          maximumLineCount: 2
          elide: Text.ElideRight
          text: slice.app ? slice.app.genericName || slice.app.comment || "" : slice.modelData ? slice.modelData.comment || "" : ""
          visible: text !== "" && text !== slice.label
          font.pointSize: Tk.label.medium
          color: Qt.alpha(Colours.m3onPrimaryContainer, 0.75)
        }
      }
    }
  }
}
