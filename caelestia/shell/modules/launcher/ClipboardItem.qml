import QtQuick
import QtQuick.Layouts
import "../.."
import "ClipKind.js" as Kind

// One clipboard history row in the launcher, after Caelestia PR #1298's
// items/ClipboardItem.qml: a plain icon, the entry on one line dimmed until
// the row is selected, its size under it, and a delete button. Image rows
// keep a thumbnail in place of the icon; the PR's pin button is left out
// (Omarchy's history has no pins). `row` is a ClipboardHistory.js
// displayRows() row.
Item {
  id: root

  property var row: null
  property bool current: false
  signal deleteRequested()

  readonly property var what: Kind.of(row)
  readonly property var swatches: what.colors || []
  readonly property bool hasThumb: !!row && row.previewImage !== ""
  readonly property string detail: {
    if (!row) return ""
    if (row.entryType === "image") return Tr.t("Image · ") + row.mime
    if (row.entryType === "file") return row.path || row.previewText
    if (what.kind === "color") return swatches.length > 1 ? Tr.t("Palette") + ": " + swatches.length : Kind.hex(swatches[0]) === row.fullText.trim().toLowerCase() ? Kind.rgb(swatches[0]) : Kind.hex(swatches[0])
    if (what.kind === "link") return what.host + "  ·  " + Tr.t("Alt+Enter opens it")
    const text = row.fullText
    const words = text.trim() ? text.trim().split(/\s+/).length : 0
    // displayRows caps the text it keeps; past that the counts are a floor.
    const more = text.length >= 8192 ? "+" : ""
    return text.length + more + " " + Tr.noun(text.length, "character", "characters") + ", " + words + more + " " + Tr.noun(words, "word", "words")
  }

  RowLayout {
    anchors.fill: parent
    spacing: Tk.spacing.medium

    // One slot width for the icon and the thumbnail, so every row's text
    // starts at the same place.
    Item {
      Layout.preferredWidth: root.height
      Layout.fillHeight: true

      MIcon {
        id: icon
        visible: !root.hasThumb && root.swatches.length === 0
        anchors.centerIn: parent
        text: root.what.icon
        size: Tk.iconSize.large
        color: root.what.kind === "link" ? Colours.m3primary : Colours.m3onSurfaceVariant
      }
      // Цвет или палитра (до четырёх — остальное видно рядом, в предпросмотре)
      Rectangle {
        visible: root.swatches.length > 0
        anchors.centerIn: parent
        width: parent.height * 0.72; height: width
        radius: Tk.rounding.small
        color: "transparent"
        border.width: 1; border.color: Colours.m3outlineVariant
        Grid {
          anchors.fill: parent
          anchors.margins: 3
          columns: root.swatches.length > 1 ? 2 : 1
          spacing: 2
          Repeater {
            model: root.swatches.slice(0, 4)
            Rectangle {
              required property var modelData
              readonly property int n: Math.min(4, root.swatches.length)
              width: n > 1 ? (parent.width - 2) / 2 : parent.width; height: n > 2 ? (parent.height - 2) / 2 : parent.height
              radius: Math.max(0, Tk.rounding.small - 3) / (n > 1 ? 2 : 1)
              color: Qt.rgba(modelData.r / 255, modelData.g / 255, modelData.b / 255, modelData.a)
            }
          }
        }
      }

      Rectangle {
        visible: root.hasThumb
        anchors.fill: parent
        radius: Tk.rounding.small
        color: Colours.layer(Colours.palette.m3surfaceContainerHigh, 2)
        clip: true

        Image {
          anchors.fill: parent
          source: root.hasThumb ? "file://" + root.row.previewImage : ""
          sourceSize.width: width * 2
          sourceSize.height: height * 2
          fillMode: Image.PreserveAspectCrop
          asynchronous: true
          smooth: true
        }
      }
    }

    ColumnLayout {
      Layout.fillWidth: true
      spacing: Tk.spacing.extraSmall

      MText {
        Layout.fillWidth: true
        text: root.row ? root.row.previewText : ""
        textFormat: Text.PlainText
        maximumLineCount: 1
        elide: Text.ElideRight
        font.pointSize: Tk.body.medium
        color: root.current ? Colours.m3onSurface : Colours.m3onSurfaceVariant
        Behavior on color { CAnim {} }
      }
      MText {
        Layout.fillWidth: true
        text: root.detail
        elide: Text.ElideMiddle
        font.pointSize: Tk.label.medium
        color: Colours.m3onSurfaceVariant
      }
    }

    IconButton {
      Layout.alignment: Qt.AlignVCenter
      type: "text"
      icon: "delete"
      padding: Tk.padding.small
      onClicked: root.deleteRequested()
    }
  }
}
