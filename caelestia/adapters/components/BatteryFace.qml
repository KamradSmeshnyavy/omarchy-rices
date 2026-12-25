import QtQuick
import QtQuick.Shapes
import ".."

// caelestia: батарея бара в одном из стилей (bar.status.batteryStyle). "plain" рисует сам бар, здесь — остальные.
// Заряд приходит снаружи. Анимация зарядки — шагами по таймеру, а не каждым кадром: бар перерисовывается редко.
Item {
  id: root
  property string look: "percent"
  property bool vertical: false
  property real level: 0          // 0…1
  property bool charging: false
  property bool full: false
  property bool low: false
  readonly property color colour: low ? Colours.m3error : Colours.m3secondary
  readonly property color onColour: low ? Colours.m3onError : Colours.m3onSecondary
  readonly property color track: Qt.alpha(Colours.m3onSurface, 0.16)
  readonly property int percent: Math.round(level * 100)
  implicitWidth: ld.item ? ld.item.implicitWidth : 0
  implicitHeight: ld.item ? ld.item.implicitHeight : 0

  property int step: 0
  Timer {
    interval: root.look === "dotmatrix" ? 160 : 800
    repeat: true
    running: root.charging && !root.full && root.visible
    onTriggered: root.step++
    onRunningChanged: if (!running) root.step = 0
  }
  // сколько делений из n горит; пока есть хоть какой-то заряд — не меньше одного
  function lit(n) { return level <= 0 ? 0 : Math.max(1, Math.round(level * n)) }
  // при зарядке мигает следующее деление
  function on(i, n) { return i < lit(n) || (charging && !full && i === lit(n) && step % 2 === 1) }

  Loader {
    id: ld
    anchors.centerIn: parent
    sourceComponent: ({ percent: percentC, pill: pillC, dotmatrix: dotmatrixC, segments: segmentsC, ring: ringC, line: lineC, terminal: terminalC, hearts: heartsC })[root.look] || percentC
  }

  component Num: MText { text: root.percent; font.pointSize: Tk.label.small; weight: Font.Medium; color: root.colour }

  // значок и число
  Component {
    id: percentC
    Grid {
      columns: root.vertical ? 1 : 2
      spacing: root.vertical ? 0 : Tk.px(3)
      horizontalItemAlignment: Grid.AlignHCenter
      verticalItemAlignment: Grid.AlignVCenter
      MIcon { text: Sys.batteryIcon(root.level, root.charging); color: root.colour; fill: 1; animate: true }
      Num {}
    }
  }

  // корпус с числом внутри: заливка до уровня, над ней число другого цвета
  Component {
    id: pillC
    Item {
      implicitWidth: Tk.px(30) + Tk.px(3); implicitHeight: Tk.px(17)
      component Inside: Row {
        property color ink
        anchors.centerIn: parent
        Num { anchors.verticalCenter: parent.verticalCenter; color: parent.ink; weight: Font.Bold; font.pointSize: Tk.label.small * (root.percent > 99 ? 0.8 : 0.92) }
        MIcon { visible: root.charging && !root.full; anchors.verticalCenter: parent.verticalCenter; text: "bolt"; fill: 1; size: Tk.label.small * 0.85; color: parent.ink }
      }
      Rectangle {
        id: body
        width: Tk.px(30); height: parent.height
        radius: Math.min(height / 2, Tk.px(6))
        color: root.track
        Inside { ink: Colours.m3onSurface }
      }
      Item {
        width: body.width * root.level; height: parent.height
        clip: true
        Behavior on width { Anim {} }
        Rectangle {
          width: body.width; height: body.height; radius: body.radius
          color: root.colour
          Inside { ink: root.onColour }
        }
      }
      Rectangle {
        x: body.width + 1; anchors.verticalCenter: parent.verticalCenter
        width: Tk.px(2); height: Tk.px(6); radius: 1
        color: root.level > 0.99 ? root.colour : root.track
      }
    }
  }

  // райс DOT-MATRIX: десять светодиодов и число; при зарядке огонёк бежит от заряда до конца
  Component {
    id: dotmatrixC
    Grid {
      id: dm
      readonly property int count: 10
      readonly property int litN: Math.round(root.level * count)
      readonly property int scan: root.charging && !root.full && litN < count ? litN + root.step % (count - litN) : -1
      readonly property color ink: root.low ? Colours.m3error : Colours.m3onSurface
      columns: root.vertical ? 1 : 2
      spacing: Tk.px(root.vertical ? 4 : 6)
      horizontalItemAlignment: Grid.AlignHCenter
      verticalItemAlignment: Grid.AlignVCenter
      Grid {
        columns: root.vertical ? 1 : dm.count
        spacing: Tk.px(3)
        Repeater {
          model: dm.count
          Rectangle {
            required property int index
            readonly property int n: root.vertical ? dm.count - 1 - index : index
            width: Tk.px(7); height: width; radius: width / 2
            color: n < dm.litN || n === dm.scan ? dm.ink : Qt.alpha(dm.ink, 0.16)
            Behavior on color { ColorAnimation { duration: 140 } }
          }
        }
      }
      MText { text: root.percent; font.family: Tk.mono; axes: ({}); font.pointSize: Tk.label.small; weight: Font.Medium; color: root.low ? dm.ink : Qt.alpha(dm.ink, 0.8) }
    }
  }

  // корпус с делениями, как на карманной приставке
  Component {
    id: segmentsC
    Item {
      id: seg
      readonly property int count: 4
      readonly property real w: Tk.px(27)
      readonly property real h: Tk.px(15)
      implicitWidth: root.vertical ? h : w + Tk.px(2); implicitHeight: root.vertical ? w + Tk.px(2) : h
      Rectangle {
        y: root.vertical ? Tk.px(2) : 0
        width: root.vertical ? seg.h : seg.w; height: root.vertical ? seg.w : seg.h
        radius: Math.min(Tk.px(4), Tk.rounding.small)
        color: "transparent"
        border.width: Math.max(1, Tk.px(1.5)); border.color: root.colour
        Grid {
          anchors.centerIn: parent
          columns: root.vertical ? 1 : seg.count
          spacing: Tk.px(1.5)
          Repeater {
            model: seg.count
            Rectangle {
              required property int index
              readonly property real a: (seg.w - Tk.px(3) * 2 - Tk.px(1.5) * (seg.count - 1)) / seg.count
              readonly property real b: seg.h - Tk.px(3) * 2
              width: root.vertical ? b : a; height: root.vertical ? a : b
              radius: 1
              color: root.on(root.vertical ? seg.count - 1 - index : index, seg.count) ? root.colour : "transparent"
              Behavior on color { CAnim {} }
            }
          }
        }
      }
      Rectangle {
        x: root.vertical ? (parent.width - width) / 2 : seg.w; y: root.vertical ? 0 : (parent.height - height) / 2
        width: Tk.px(root.vertical ? 6 : 2); height: Tk.px(root.vertical ? 2 : 6)
        color: root.colour
      }
    }
  }

  // число в кольце
  Component {
    id: ringC
    Item {
      id: circle
      readonly property real w: Math.max(2, Tk.px(2.5))
      implicitWidth: Tk.px(28); implicitHeight: implicitWidth
      Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        component Arc: ShapePath {
          property real sweep: 360
          strokeWidth: circle.w; fillColor: "transparent"; capStyle: ShapePath.RoundCap
          PathAngleArc { centerX: circle.width / 2; centerY: circle.width / 2; radiusX: (circle.width - circle.w) / 2; radiusY: radiusX; startAngle: -90; sweepAngle: sweep }
        }
        Arc { strokeColor: root.track }
        Arc { strokeColor: root.colour; sweep: 360 * root.level }
      }
      Num { visible: !bolt.visible; anchors.centerIn: parent; weight: Font.Bold; font.pointSize: Tk.label.small * (root.percent > 99 ? 0.72 : 0.88) }
      MIcon { id: bolt; visible: root.charging && !root.full && root.step % 4 === 3; anchors.centerIn: parent; text: "bolt"; fill: 1; size: Tk.label.small; color: root.colour }
    }
  }

  // тонкая шкала
  Component {
    id: lineC
    Rectangle {
      id: line
      readonly property real len: Tk.px(40)
      readonly property real thick: Tk.px(5)
      implicitWidth: root.vertical ? thick : len; implicitHeight: root.vertical ? len : thick
      radius: thick / 2
      color: root.track
      Rectangle {
        readonly property real part: Math.max(line.thick, line.len * root.level)
        anchors.bottom: parent.bottom
        width: root.vertical ? line.thick : part; height: root.vertical ? part : line.thick
        radius: line.radius
        color: root.colour
        opacity: root.step % 2 ? 0.55 : 1
        Behavior on opacity { Anim { type: "effects" } }
      }
    }
  }

  // текстом, как в терминале
  Component {
    id: terminalC
    Grid {
      id: term
      readonly property int count: root.vertical ? 4 : 8
      columns: root.vertical ? 1 : 2
      spacing: root.vertical ? 0 : Tk.px(5)
      horizontalItemAlignment: Grid.AlignHCenter
      component Mono: MText { font.family: Tk.mono; axes: ({}); font.pointSize: Tk.label.small * (root.vertical ? 0.8 : 0.95); weight: Font.Bold; color: root.colour }
      Mono { text: { let s = ""; for (let i = 0; i < term.count; i++) s += root.on(i, term.count) ? "#" : "-"; return "[" + s + "]" } }
      Mono { text: root.percent + "%"; color: root.low ? root.colour : Colours.m3onSurfaceVariant }
    }
  }

  // три пиксельных сердца по половинкам
  Component {
    id: heartsC
    Grid {
      columns: root.vertical ? 1 : 3
      spacing: Tk.px(4)
      Repeater {
        model: 3
        Item {
          id: heart
          required property int index
          readonly property int n: root.vertical ? 2 - index : index
          readonly property real u: Math.max(1, Tk.px(2))
          // строки сердца 7×6: [x, ширина] левой и правой половин
          readonly property var halves: [[[1, 2], [0, 4], [0, 4], [1, 3], [2, 2], [3, 1]], [[4, 2], [4, 3], [4, 3], [4, 2], [4, 1]]]
          implicitWidth: u * 7; implicitHeight: u * 6
          width: implicitWidth; height: implicitHeight
          Repeater {
            model: 11
            Rectangle {
              required property int index
              readonly property int side: index < 6 ? 0 : 1
              readonly property int row: side ? index - 6 : index
              readonly property var run: heart.halves[side][row]
              x: run[0] * heart.u; y: row * heart.u
              width: run[1] * heart.u; height: heart.u
              antialiasing: false
              color: root.on(heart.n * 2 + side, 6) ? root.colour : root.track
            }
          }
        }
      }
    }
  }
}
