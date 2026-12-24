import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import "../../.."
import "../../../core/Variants.js" as Variants

// caelestia: выбор варианта — миниатюра экрана на каждый. У текущего миниатюра повторяет его настройки: где бар,
// какая рамка и скругление.
ConnectedRect {
  id: root
  property var settings
  property var row
  readonly property string current: ControlService.variant
  readonly property var notes: ({
    classic: Tr.t("A frame around the screen, panels flow out of it"),
    glass: Tr.t("The same frame of frosted glass, panels are drops"),
    notch: Tr.t("No frame: an island at the top, a dock at the bottom"),
    zen: Tr.t("Only the desktop: a large clock and the song line"),
    slate: Tr.t("Straight corners, a dense bar at the top")
  })
  implicitHeight: col.implicitHeight + Tk.padding.largeIncreased * 2

  // Экран в миниатюре
  component Sketch: ClippingRectangle {
    id: sk
    property string variant
    property string barAt
    property bool barShown: true
    property real edge: 3
    property real round: 7
    readonly property color body: variant === "glass" ? Qt.alpha(Colours.m3surface, 0.55) : Colours.m3surface
    readonly property bool side: barAt === "left" || barAt === "right"
    readonly property real bar: variant === "slate" ? 7 : 9
    color: Colours.m3secondaryContainer
    Image {
      anchors.fill: parent
      source: Wallpapers.currentWall && !Wallpapers.isVideo(Wallpapers.currentWall) ? "file://" + Wallpapers.currentWall : ""
      sourceSize.width: 360
      fillMode: Image.PreserveAspectCrop
      asynchronous: true
    }
    // Рамка с баром: толстая обводка со скруглением изнутри
    Item {
      anchors.fill: parent
      clip: true
      Rectangle {
        readonly property real l: sk.barAt === "left" && sk.barShown && sk.variant !== "notch" ? sk.bar : sk.edge
        readonly property real r: sk.barAt === "right" && sk.barShown && sk.variant !== "notch" ? sk.bar : sk.edge
        readonly property real t: sk.barAt === "top" && sk.barShown ? sk.bar : sk.edge
        readonly property real b: sk.barAt === "bottom" && sk.barShown && sk.variant !== "notch" ? sk.bar : sk.edge
        readonly property real over: 40
        x: l - over; y: t - over
        width: parent.width - l - r + over * 2
        height: parent.height - t - b + over * 2
        visible: l + r + t + b > 0
        color: "transparent"
        radius: sk.round > 0 ? sk.round + over : 0
        border.width: over
        border.color: sk.body
      }
    }
    // Значки бара
    Grid {
      visible: sk.barShown && sk.variant !== "notch"
      columns: sk.side ? 1 : 5
      spacing: 3
      x: sk.side ? (sk.barAt === "left" ? (sk.bar - 3) / 2 : sk.width - (sk.bar + 3) / 2) : 9
      y: sk.side ? 9 : (sk.barAt === "top" ? (sk.bar - 3) / 2 : sk.height - (sk.bar + 3) / 2)
      Repeater {
        model: 5
        Rectangle { required property int index; width: 3; height: 3; radius: sk.round > 0 ? 1.5 : 0; color: index === 1 ? Colours.m3primary : Colours.m3onSurfaceVariant }
      }
    }
    // Notch: остров и док
    Rectangle {
      visible: sk.variant === "notch"
      anchors.horizontalCenter: parent.horizontalCenter
      y: -5; width: parent.width * 0.3; height: 14; radius: 5
      color: sk.body
      Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: 8; width: 14; height: 2.5; radius: 1; color: Colours.m3primary }
    }
    Rectangle {
      visible: sk.variant === "notch" && sk.barShown
      readonly property real len: 46
      width: sk.side ? 11 : len; height: sk.side ? len : 11
      radius: sk.side ? 0 : 5
      x: sk.barAt === "left" ? 0 : sk.barAt === "right" ? sk.width - width : (sk.width - width) / 2
      y: sk.side ? (sk.height - height) / 2 : sk.height - height + 2
      color: sk.body
      Grid {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: sk.side ? 0 : -1
        columns: sk.side ? 1 : 5
        spacing: 3
        Repeater { model: 5; Rectangle { required property int index; width: 5; height: 5; radius: 1.5; color: index === 2 ? Colours.m3primary : Colours.m3onSurfaceVariant } }
      }
    }
    // Zen: часы и волна звука
    MText {
      visible: sk.variant === "zen"
      anchors.horizontalCenter: parent.horizontalCenter
      y: parent.height * 0.14
      text: Sys.time(new Date()).slice(0, 5)
      font.family: Tk.clock
      axes: ({})
      font.pixelSize: parent.height * 0.36
      weight: Font.Black
      color: Colours.m3primary
    }
    Row {
      visible: sk.variant === "zen"
      anchors.horizontalCenter: parent.horizontalCenter
      anchors.bottom: parent.bottom
      spacing: 2
      Repeater {
        model: [5, 9, 6, 12, 8, 14, 7, 11, 5, 9, 4]
        Rectangle { required property var modelData; anchors.bottom: parent.bottom; width: 4; height: modelData; topLeftRadius: 2; topRightRadius: 2; color: Qt.alpha(Colours.m3primary, 0.6) }
      }
    }
    // Панель, вытекающая сверху
    Rectangle {
      visible: sk.variant === "classic" || sk.variant === "glass" || sk.variant === "slate"
      anchors.horizontalCenter: parent.horizontalCenter
      y: sk.barAt === "top" ? sk.bar : 0
      width: parent.width * 0.42; height: 24
      bottomLeftRadius: sk.round; bottomRightRadius: sk.round
      color: sk.body
      Row {
        anchors.centerIn: parent
        spacing: 3
        Repeater { model: 3; Rectangle { required property int index; width: index === 1 ? 20 : 11; height: 12; radius: sk.round > 0 ? 3 : 0; color: index === 1 ? Colours.m3primaryContainer : Colours.m3surfaceContainerHighest } }
      }
    }
  }

  ColumnLayout {
    id: col
    anchors.fill: parent
    anchors.margins: Tk.padding.largeIncreased
    spacing: Tk.spacing.medium
    GridLayout {
      Layout.fillWidth: true
      columns: 3
      columnSpacing: Tk.spacing.medium
      rowSpacing: Tk.spacing.medium
      Repeater {
        model: Variants.list
        Item {
          id: tile
          required property var modelData
          readonly property bool on: modelData.id === root.current
          property string navKey: "variant-" + modelData.id
          Layout.fillWidth: true
          Layout.preferredWidth: 1
          Layout.alignment: Qt.AlignTop
          implicitHeight: shot.height + name.implicitHeight + Tk.spacing.extraSmall
          Rectangle {
            id: shot
            width: parent.width
            height: Math.round(width * 0.6)
            radius: tile.on ? Tk.rounding.large : Tk.rounding.small
            color: tile.on ? Colours.m3primary : "transparent"
            Behavior on radius { Anim { type: "fastSpatial" } }
            Sketch {
              readonly property var b: Config.o.border
              anchors.fill: parent
              anchors.margins: tile.on ? 3 : 0
              radius: Math.max(0, shot.radius - anchors.margins)
              variant: tile.modelData.id
              barAt: tile.on ? Config.o.bar.position : tile.modelData.bar
              barShown: tile.on ? Config.o.bar.persistent : tile.modelData.id !== "zen"
              edge: tile.on ? Math.min(6, Config.o.border.thickness * 0.3) : tile.modelData.id === "slate" ? 1 : tile.modelData.frame ? 3 : 0
              round: tile.on ? Math.min(12, Config.o.border.rounding * 0.28) : tile.modelData.id === "slate" ? 0 : 7
            }
            StateLayer { onClicked: ControlService.setVariant(tile.modelData.id) }
          }
          MText {
            id: name
            anchors.top: shot.bottom
            anchors.topMargin: Tk.spacing.extraSmall
            anchors.horizontalCenter: parent.horizontalCenter
            text: tile.modelData.name
            color: tile.on ? Colours.m3primary : Colours.m3onSurface
            weight: tile.on ? Font.DemiBold : Font.Normal
          }
        }
      }
    }
    MText {
      Layout.fillWidth: true
      text: root.notes[root.current] || ""
      color: Colours.m3subtext
      wrapMode: Text.Wrap
    }
  }
}
