import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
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
    slate: Tr.t("Straight corners, a dense bar at the top"),
    matrix: Tr.t("One line around the frame and the panels, scales and the clock made of dots"),
    islands: Tr.t("Three islands float over the wallpaper, the middle one grows into panels"),
    solo: Tr.t("One island is the whole shell: it opens into a bar and into any panel"),
    skew: Tr.t("Everything at one angle, the launcher is a row of slices"),
    duo: Tr.t("A thin line at the top and a dock at the bottom")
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
    readonly property bool lined: variant === "matrix"
    readonly property bool floaty: ["islands", "solo", "skew"].indexOf(variant) >= 0
    readonly property color body: lined ? Qt.tint(Colours.m3surface, "#8c000000") : variant === "glass" ? Qt.alpha(Colours.m3surface, 0.55) : Colours.m3surface
    readonly property bool side: barAt === "left" || barAt === "right"
    readonly property real bar: variant === "slate" || variant === "duo" ? 7 : 9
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
        visible: l + r + t + b > 0 && !sk.floaty
        color: "transparent"
        radius: sk.round > 0 ? sk.round + over : 0
        border.width: over
        border.color: sk.body
      }
    }
    // Значки бара
    Grid {
      visible: sk.barShown && !sk.floaty && sk.variant !== "notch"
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
    // Islands: три куска, под средним — его панель; Skew: то же под наклоном
    Item {
      visible: sk.variant === "islands" || sk.variant === "skew"
      anchors.fill: parent
      Repeater {
        model: [[0.04, 0.22], [0.37, 0.26], [0.74, 0.22]]
        Rectangle {
          required property var modelData
          required property int index
          readonly property bool mid: index === 1
          x: sk.width * modelData[0]; y: 4
          width: sk.width * modelData[1]; height: mid ? 32 : 10
          radius: sk.variant === "skew" ? 0 : 5
          color: sk.body
          transform: Matrix4x4 { matrix: Qt.matrix4x4(1, sk.variant === "skew" ? -0.25 : 0, 0, sk.variant === "skew" ? 4 : 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
          Rectangle { x: 5; y: parent.mid ? 13 : 3.5; width: parent.mid ? parent.width - 10 : 3; height: parent.mid ? 13 : 3; radius: sk.variant === "skew" ? 0 : 2; color: parent.mid ? Colours.m3primaryContainer : Colours.m3primary }
          Rectangle { visible: parent.mid; x: (parent.width - 14) / 2; y: 5; width: 14; height: 2.5; color: Colours.m3primary }
          Rectangle { visible: !parent.mid; x: 11; y: 3.5; width: parent.width - 16; height: 3; radius: sk.variant === "skew" ? 0 : 1.5; color: Colours.m3onSurfaceVariant }
        }
      }
    }
    // Solo: один остров
    Rectangle {
      visible: sk.variant === "solo"
      anchors.horizontalCenter: parent.horizontalCenter
      y: 4; width: parent.width * 0.34; height: 12; radius: 6
      color: sk.body
      Rectangle { anchors.centerIn: parent; width: 14; height: 2.5; radius: 1; color: Colours.m3primary }
    }
    // Duo: док внизу, средний значок увеличен
    Rectangle {
      visible: sk.variant === "duo"
      anchors.horizontalCenter: parent.horizontalCenter
      anchors.bottom: parent.bottom
      width: 58; height: 12; topLeftRadius: 5; topRightRadius: 5
      color: sk.body
      Row {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 3
        spacing: 3
        Repeater { model: [6, 8, 11, 8, 6]; Rectangle { required property var modelData; anchors.bottom: parent.bottom; width: modelData; height: modelData; radius: 2; color: modelData === 11 ? Colours.m3primary : Colours.m3onSurfaceVariant } }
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
      visible: ["classic", "glass", "slate", "matrix", "duo"].indexOf(sk.variant) >= 0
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
    // Matrix: одна линия вокруг рамки и панели
    Shape {
      id: outline
      function at(side) { return (sk.barAt === side && sk.barShown ? sk.bar : sk.edge) + 0.5 }
      readonly property real l: at("left")
      readonly property real r: sk.width - at("right")
      readonly property real t: at("top")
      readonly property real b: sk.height - at("bottom")
      readonly property real q: Math.max(1, Math.min(6, sk.round))
      readonly property real u: sk.width * 0.29
      readonly property real v: sk.width * 0.71
      readonly property real d: t + 22
      visible: sk.lined
      anchors.fill: parent
      preferredRendererType: Shape.CurveRenderer
      ShapePath {
        strokeColor: Colours.cOn
        strokeWidth: 1.2
        fillColor: "transparent"
        PathSvg {
          path: {
            const o = outline, q = o.q, arc = (s, x, y) => `A${q} ${q} 0 0 ${s} ${x} ${y}`
            return `M${o.l + q} ${o.t}H${o.u - q}${arc(1, o.u, o.t + q)}V${o.d - q}${arc(0, o.u + q, o.d)}H${o.v - q}${arc(0, o.v, o.d - q)}`
              + `V${o.t + q}${arc(1, o.v + q, o.t)}H${o.r - q}${arc(1, o.r, o.t + q)}V${o.b - q}${arc(1, o.r - q, o.b)}H${o.l + q}`
              + `${arc(1, o.l, o.b - q)}V${o.t + q}${arc(1, o.l + q, o.t)}Z`
          }
        }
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
