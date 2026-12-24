import QtQuick
import QtQuick.Shapes
import ".."

// caelestia: часы бара и острова в одном из стилей (bar.clock.style). "plain" рисует сам бар, здесь — остальные.
// Время приходит снаружи: своего таймера нет, перерисовка — раз в минуту.
Item {
  id: root
  property string look: "contrast"
  property bool vertical: false
  property var date: new Date()
  property bool seconds: false
  property color colour: Colours.m3tertiary
  property color onColour: Colours.m3onTertiary
  readonly property real size: Tk.body.small * 1.1
  readonly property string hh: Sys.hour(date)
  readonly property string mm: Qt.formatTime(date, "mm")
  readonly property string ss: Qt.formatTime(date, "ss")
  readonly property var pairs: seconds ? [hh, mm, ss] : [hh, mm]
  readonly property string padded: ("0" + hh).slice(-2) + mm
  implicitWidth: ld.item ? ld.item.implicitWidth : 0
  implicitHeight: ld.item ? ld.item.implicitHeight : 0
  Loader {
    id: ld
    anchors.centerIn: parent
    sourceComponent: ({ contrast: contrast, badge: badge, flip: flip, dots: dots, dotmatrix: dotmatrix, analog: analog, ring: ring, binary: binary })[root.look] || contrast
  }

  component Digits: MText { font.pointSize: root.size; animate: true; color: root.colour }

  // жирные часы, тонкие минуты
  Component {
    id: contrast
    Grid {
      columns: root.vertical ? 1 : 3
      spacing: root.vertical ? -Tk.px(3) : Tk.px(5)
      horizontalItemAlignment: Grid.AlignHCenter
      Repeater {
        model: root.pairs
        Digits {
          required property string modelData
          required property int index
          text: modelData
          weight: index ? Font.Light : Font.Black
          color: index ? Colours.m3onSurfaceVariant : root.colour
        }
      }
    }
  }
  // часы на плашке
  Component {
    id: badge
    Grid {
      columns: root.vertical ? 1 : 3
      spacing: root.vertical ? Tk.px(2) : Tk.px(6)
      horizontalItemAlignment: Grid.AlignHCenter
      verticalItemAlignment: Grid.AlignVCenter
      Rectangle {
        implicitWidth: h.implicitWidth + Tk.px(10); implicitHeight: h.implicitHeight + Tk.px(2)
        width: implicitWidth; height: implicitHeight
        radius: Math.min(height / 2, Tk.rounding.small)
        color: root.colour
        Digits { id: h; anchors.centerIn: parent; text: root.hh; weight: Font.Bold; color: root.onColour }
      }
      Digits { text: root.mm; weight: Font.Medium }
      Digits { visible: root.seconds; text: root.ss; color: Colours.m3onSurfaceVariant }
    }
  }
  // вокзальное табло
  Component {
    id: flip
    Grid {
      columns: root.vertical ? 1 : 3
      spacing: Tk.px(3)
      Repeater {
        model: root.pairs
        Rectangle {
          required property string modelData
          width: Math.max(d.implicitWidth, wide.width) + Tk.px(8); height: d.implicitHeight + Tk.px(3)
          radius: Math.min(Tk.px(4), Tk.rounding.small)
          color: Colours.m3surfaceContainerHighest
          TextMetrics { id: wide; font: d.font; text: "00" }
          Digits { id: d; anchors.centerIn: parent; text: parent.modelData; weight: Font.Bold }
          Rectangle { width: parent.width; height: 1; y: Math.round(parent.height / 2); color: Colours.m3surface; opacity: 0.6 }
        }
      }
    }
  }
  // цифры из точек 3×5
  component DotDigit: Grid {
    property string ch: "0"
    readonly property string map: ["111101101101111", "010110010010111", "111001111100111", "111001111001111", "101101111001001", "111100111001111", "111100111101111", "111001001001001", "111101111101111", "111101111001111"][Number(ch)] || ""
    columns: 3; spacing: 1
    Repeater {
      model: 15
      Rectangle {
        required property int index
        width: Tk.px(3); height: width; radius: width / 2
        color: root.colour
        opacity: parent.map[index] === "1" ? 1 : 0.1
        Behavior on opacity { Anim { type: "effects" } }
      }
    }
  }
  Component {
    id: dots
    Grid {
      columns: root.vertical ? 1 : 3
      spacing: root.vertical ? Tk.px(5) : Tk.px(9)
      Repeater {
        model: root.seconds ? [root.padded.slice(0, 2), root.mm, root.ss] : [root.padded.slice(0, 2), root.mm]
        Row {
          required property string modelData
          spacing: Tk.px(3)
          DotDigit { ch: parent.modelData[0] }
          DotDigit { ch: parent.modelData[1] }
        }
      }
    }
  }
  // часы райса DOT-MATRIX: шрифт из точек, часы яркие, минуты приглушены (двоеточие — только в строку)
  Component {
    id: dotmatrix
    Grid {
      columns: root.vertical ? 1 : 5
      spacing: root.vertical ? -Tk.px(6) : 1
      horizontalItemAlignment: Grid.AlignHCenter
      Repeater {
        model: root.vertical ? root.pairs : root.pairs.join(" : ").split(" ")
        MText {
          required property string modelData
          required property int index
          text: modelData
          animate: true
          font.family: Tk.dot; axes: ({})
          weight: Font.Bold
          font.pointSize: Tk.px(root.vertical ? 23 : 21) * 0.75
          color: Colours.m3onSurface
          opacity: index ? 0.56 : 1
        }
      }
    }
  }
  // стрелки
  Component {
    id: analog
    Rectangle {
      id: dial
      implicitWidth: Tk.px(26); implicitHeight: implicitWidth
      radius: width / 2
      color: "transparent"
      border.width: Math.max(1, Tk.px(1.5)); border.color: root.colour
      component Hand: Rectangle {
        property real turn: 0
        x: (dial.width - width) / 2; y: dial.height / 2 - height + width / 2
        radius: width / 2; antialiasing: true
        transformOrigin: Item.Bottom
        transform: Rotation { origin.x: width / 2; origin.y: height - width / 2; angle: turn }
      }
      Hand { width: Math.max(2, Tk.px(2)); height: Tk.px(8); color: root.colour; turn: (root.date.getHours() % 12 + root.date.getMinutes() / 60) * 30 }
      Hand { width: Math.max(1.5, Tk.px(1.5)); height: Tk.px(11); color: Colours.m3onSurface; turn: root.date.getMinutes() * 6 }
    }
  }
  // час в кольце, кольцо — сколько его прошло
  Component {
    id: ring
    Grid {
      columns: root.vertical ? 1 : 2
      spacing: root.vertical ? Tk.px(1) : Tk.px(6)
      horizontalItemAlignment: Grid.AlignHCenter
      verticalItemAlignment: Grid.AlignVCenter
      Item {
        id: circle
        readonly property real w: Math.max(2, Tk.px(2.5))
        width: Tk.px(28); height: width
        Shape {
          anchors.fill: parent
          preferredRendererType: Shape.CurveRenderer
          component Arc: ShapePath {
            property real sweep: 360
            strokeWidth: circle.w; fillColor: "transparent"; capStyle: ShapePath.RoundCap
            PathAngleArc { centerX: circle.width / 2; centerY: circle.width / 2; radiusX: (circle.width - circle.w) / 2; radiusY: radiusX; startAngle: -90; sweepAngle: sweep }
          }
          Arc { strokeColor: Colours.m3surfaceContainerHighest }
          Arc { strokeColor: root.colour; sweep: root.date.getMinutes() * 6 }
        }
        Digits { anchors.centerIn: parent; text: root.hh; weight: Font.Bold; font.pointSize: root.size * 0.8 }
      }
      Digits { text: root.mm }
    }
  }
  // двоичные: столбец на цифру, снизу вверх 1 2 4 8
  Component {
    id: binary
    Row {
      spacing: Tk.px(2)
      Repeater {
        model: 4
        Column {
          id: col
          required property int index
          readonly property int digit: Number(root.padded[index]) || 0
          leftPadding: index === 2 ? Tk.px(3) : 0
          spacing: Tk.px(2)
          Repeater {
            model: 4
            Rectangle {
              required property int index
              readonly property bool lit: (col.digit >> (3 - index)) & 1
              width: Tk.px(4); height: width; radius: width / 2
              // десяткам часов старшие разряды не нужны: таких цифр не бывает
              opacity: lit ? 1 : (3 - index) > [1, 3, 2, 3][col.index] ? 0 : 0.2
              color: col.index < 2 ? root.colour : Colours.m3onSurface
              Behavior on opacity { Anim { type: "effects" } }
            }
          }
        }
      }
    }
  }
}
