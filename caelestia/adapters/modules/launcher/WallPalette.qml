import QtQuick
import Quickshell.Widgets
import "../.."

// caelestia: палитра, которую поставят выбранные обои, — полоска под каруселью. Только когда цвета берутся из обоев:
// у обычной темы они от картинки не зависят. Считает omarchy-rice-dynamic palette (services/WallLibrary.qml).
Item {
  id: root
  property bool active: false
  property string wall
  readonly property var got: WallLibrary.palettes[wall] || []
  // пока палитра новых обоев считается, прошлая гаснет на месте, а не исчезает рывком
  property var shown: []
  onGotChanged: if (got.length) shown = got

  implicitWidth: Tk.px(210)
  implicitHeight: active ? Tk.px(8) + Tk.spacing.small : 0
  opacity: active && got.length ? 1 : 0
  Behavior on opacity { Anim { type: "effects" } }

  // Счёт идёт от выбранной карточки. Перелистнули на ту, что ещё не сосчитана, — очередь начинается с неё
  readonly property string source: WallLibrary.tab + WallLibrary.values.length + ControlService.dynSettings
  onSourceChanged: ask.restart()
  onWallChanged: if (wall && !WallLibrary.palettes[wall]) ask.restart()
  onActiveChanged: if (active) ask.restart(); else WallLibrary.stopPalettes()
  Component.onDestruction: if (active) WallLibrary.stopPalettes()
  Timer { id: ask; interval: 100; onTriggered: if (root.active && root.wall) WallLibrary.wantPalettes(root.wall) }

  ClippingRectangle {
    id: strip
    anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
    height: Tk.px(8)
    radius: Tk.pill(height)
    color: "transparent"
    Row {
      Repeater {
        model: root.shown.length
        Rectangle {
          required property int index
          width: root.width / Math.max(1, root.shown.length)
          height: Tk.px(8)
          color: root.shown[index] || "transparent"
          Behavior on color { CAnim {} }
        }
      }
    }
  }
  // фон темы (первый цвет) почти сливается с лаунчером — тонкий контур держит форму полоски
  Rectangle { anchors.fill: strip; radius: strip.radius; color: "transparent"; border.width: 1; border.color: Qt.alpha(Colours.m3outlineVariant, 0.6) }
}
