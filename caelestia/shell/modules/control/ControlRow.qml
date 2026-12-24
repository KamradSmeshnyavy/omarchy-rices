import QtQuick
import QtQuick.Layouts
import "../.."

// caelestia: строка панели Super+M. В списке строки слиты (мелкие углы между ними, крупные по краям), как в попаутах
// Caelestia; выбранная — secondaryContainer. toggle — справа переключатель, и вся строка — он. Нажимается вся строка.
Rectangle {
  id: root
  property string icon
  property string title
  property string subtitle
  property bool active
  property bool loading
  property bool warning
  property bool first: true
  property bool last: true
  // галочка у выбранного варианта
  property bool mark
  property bool toggle
  property bool checked
  property bool pressable: true
  property string navKey: title
  default property alias trailing: trailingRow.data
  signal clicked()

  readonly property real big: Tk.rounding.largeIncreased
  readonly property real tight: Tk.rounding.extraSmall
  width: parent ? parent.width : implicitWidth
  implicitHeight: Math.max(Tk.px(52), layout.implicitHeight + Tk.padding.small * 2)
  color: active ? Colours.m3secondaryContainer : Colours.m3surfaceContainer
  topLeftRadius: first || active ? big : tight
  topRightRadius: first || active ? big : tight
  bottomLeftRadius: last || active ? big : tight
  bottomRightRadius: last || active ? big : tight
  Behavior on color { CAnim {} }
  Behavior on topLeftRadius { Anim { type: "effects" } }
  Behavior on topRightRadius { Anim { type: "effects" } }
  Behavior on bottomLeftRadius { Anim { type: "effects" } }
  Behavior on bottomRightRadius { Anim { type: "effects" } }

  StateLayer {
    id: state
    disabled: !root.pressable
    color: root.active ? Colours.m3onSecondaryContainer : Colours.m3onSurface
    onClicked: root.clicked()
  }

  RowLayout {
    id: layout
    anchors.fill: parent
    anchors.leftMargin: Tk.padding.medium
    anchors.rightMargin: Tk.padding.medium
    spacing: Tk.spacing.medium

    Rectangle {
      visible: root.icon !== ""
      implicitWidth: Tk.px(36)
      implicitHeight: implicitWidth
      radius: root.active || (root.toggle && root.checked) ? Tk.rounding.medium : Tk.pill(height)
      color: root.active ? Colours.m3primary : root.toggle && root.checked ? Colours.cOnSoft : Colours.m3surfaceContainerHighest
      Behavior on radius { Anim { type: "fastSpatial" } }
      Behavior on color { CAnim {} }
      MIcon {
        anchors.centerIn: parent
        animate: true
        text: root.icon
        size: Tk.iconSize.small
        color: root.active ? Colours.m3onPrimary : root.toggle && root.checked ? Colours.cOnSoftText : Colours.m3onSurfaceVariant
        fill: root.active || (root.toggle && root.checked) ? 1 : 0
        Behavior on fill { Anim { type: "effects" } }
      }
      Loader {
        anchors.fill: parent
        active: root.loading
        sourceComponent: LoadingIndicator {
          implicitSize: parent.height
          colour: root.active ? Colours.m3onPrimary : Colours.m3primary
        }
      }
    }

    ColumnLayout {
      Layout.fillWidth: true
      spacing: 0
      MText {
        Layout.fillWidth: true
        text: root.title
        color: root.active ? Colours.m3onSecondaryContainer : Colours.m3onSurface
        font.pointSize: Tk.body.medium
        elide: Text.ElideRight
      }
      MText {
        Layout.fillWidth: true
        visible: text !== ""
        animate: true
        text: root.subtitle
        color: root.warning ? Colours.m3error : root.active ? Qt.alpha(Colours.m3onSecondaryContainer, 0.8) : Colours.m3onSurfaceVariant
        font.pointSize: Tk.body.small
        elide: Text.ElideRight
      }
    }

    RowLayout {
      id: trailingRow
      spacing: Tk.spacing.extraSmall
    }
    MIcon {
      visible: root.mark
      text: "check"
      size: Tk.iconSize.small
      color: root.active ? Colours.m3onSecondaryContainer : Colours.m3primary
    }
    MSwitch {
      visible: root.toggle
      inRow: true
      checked: root.checked
      pressOverride: state.pressed
      hoverOverride: state.containsMouse
      onToggled: root.clicked()
    }
  }
}
