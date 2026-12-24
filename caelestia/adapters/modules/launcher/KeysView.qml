import QtQuick
import QtQuick.Controls
import "../.."

// caelestia: шпаргалка клавиш («>keys») — разделы карточками в несколько колонок, поиск — строкой лаунчера. Для Launcher.qml
// выглядит как карусель обоев: count, currentItem, activate(), increment / decrementCurrentIndex().
Item {
  id: root
  property string search: ""
  property real screenWidth: 0
  property real maxHeight: Tk.px(700)
  signal picked()

  readonly property int colW: Tk.px(440)
  readonly property int columns: Math.max(1, Math.min(3, Math.floor((screenWidth * 0.9 - Tk.barWidth * 2) / (colW + Tk.spacing.medium))))
  implicitWidth: columns * (colW + Tk.spacing.medium) - Tk.spacing.medium
  implicitHeight: Math.min(maxHeight, Tk.px(720), Math.max(Tk.px(120), grid.implicitHeight))

  // Слова запроса нужны все; раздел без подходящих строк исчезает, совпавший по названию остаётся целиком
  readonly property var shown: {
    const words = search.trim().toLowerCase().split(/\s+/).filter(w => w)
    const out = []
    for (const s of KeysService.sections) {
      const title = s.title.toLowerCase()
      const rows = s.rows.filter(r => words.every(w => title.indexOf(w) >= 0 || r.find.indexOf(w) >= 0))
      if (rows.length) out.push({ id: s.id, icon: s.icon, title: s.title, rows: rows })
    }
    return out
  }
  // Карточку — в самую короткую колонку: порядок разделов читается сверху вниз, низ выходит ровным
  readonly property var cols: {
    const out = [], h = []
    for (let i = 0; i < columns; i++) { out.push([]); h.push(0) }
    for (const s of shown) {
      const c = h.indexOf(Math.min.apply(null, h))
      out[c].push(s)
      h[c] += s.rows.length + 2
    }
    return out
  }
  readonly property int count: shown.length
  readonly property var currentItem: count > 0 ? ({ modelData: null }) : null
  function activate() { picked() }
  function scroll(by) { flick.contentY = Math.max(0, Math.min(Math.max(0, flick.contentHeight - flick.height), flick.contentY + by)) }
  function incrementCurrentIndex() { scroll(Tk.px(90)) }
  function decrementCurrentIndex() { scroll(-Tk.px(90)) }
  function page(d) { scroll(d * flick.height * 0.85) }
  onSearchChanged: flick.contentY = 0
  Component.onCompleted: KeysService.reload()

  FadeFlickable {
    id: flick
    anchors.fill: parent
    fadeSize: Tk.px(28)
    contentWidth: width
    contentHeight: grid.implicitHeight
    clip: true
    ScrollBar.vertical: MScrollBar { flickable: flick }
    Behavior on contentY { enabled: !flick.moving; Anim { type: "effects" } }

    Row {
      id: grid
      spacing: Tk.spacing.medium
      Repeater {
        model: root.cols
        Column {
          required property var modelData
          width: root.colW
          spacing: Tk.spacing.medium
          Repeater {
            model: parent.modelData
            Section { required property var modelData; width: root.colW; section: modelData }
          }
        }
      }
    }
  }

  component Section: Rectangle {
    id: card
    property var section
    implicitHeight: body.implicitHeight + Tk.padding.large * 2
    radius: Tk.rounding.large
    color: Colours.m3surfaceContainer
    Column {
      id: body
      x: Tk.padding.large
      y: Tk.padding.large
      width: parent.width - Tk.padding.large * 2
      spacing: Tk.spacing.small
      Row {
        spacing: Tk.spacing.small
        bottomPadding: Tk.spacing.extraSmall
        MIcon { anchors.verticalCenter: parent.verticalCenter; text: card.section.icon; size: Tk.iconSize.medium; fill: 1; color: Colours.cHead }
        MText { anchors.verticalCenter: parent.verticalCenter; text: card.section.title; font.pointSize: Tk.body.medium; weight: Font.DemiBold; color: Colours.cHead }
      }
      Repeater {
        model: card.section.rows
        Item {
          id: line
          required property var modelData
          width: body.width
          height: Math.max(name.implicitHeight, combos.implicitHeight)
          MText {
            id: name
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - combos.width - Tk.spacing.medium
            text: line.modelData.label
            wrapMode: Text.WordWrap
            maximumLineCount: 2
            elide: Text.ElideRight
            font.pointSize: Tk.body.small
          }
          Column {
            id: combos
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: Tk.spacing.extraSmall
            Repeater {
              model: line.modelData.combos.slice(0, 3)
              Row {
                id: combo
                required property var modelData
                anchors.right: parent.right
                spacing: Tk.spacing.extraSmall / 2
                Repeater { model: combo.modelData.mods; Cap { required property string modelData; text: modelData; mod: true } }
                Repeater { model: combo.modelData.keys; Cap { required property string modelData; text: modelData } }
              }
            }
          }
        }
      }
    }
  }

  // Клавиша: модификаторы спокойные, сама клавиша — вторым цветом темы
  component Cap: Rectangle {
    property alias text: label.text
    property bool mod: false
    implicitHeight: label.implicitHeight + Tk.padding.extraSmall
    implicitWidth: Math.max(implicitHeight, label.implicitWidth + Tk.padding.small * 1.4)
    radius: Tk.rounding.extraSmall
    color: mod ? Colours.layer(Colours.palette.m3surfaceContainerHighest, 2) : Colours.m3secondaryContainer
    MText {
      id: label
      anchors.centerIn: parent
      font.pointSize: Tk.label.medium
      weight: Font.Medium
      color: parent.mod ? Colours.m3onSurfaceVariant : Colours.m3onSecondaryContainer
    }
  }
}
