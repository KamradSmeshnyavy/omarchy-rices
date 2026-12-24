import QtQuick
import QtQuick.Controls
import Quickshell.Widgets
import "../.."
import "ClipKind.js" as Kind

// The clipboard preview panel: its own drawer beside the launcher while it
// shows ">clipboard " rows, as Caelestia PR #1298's ClipboardPreview (its
// background is ScreenScope's r8; this draws only the content). Unlike the
// PR it shows every entry, not only images: the whole text of the selected
// entry as Omarchy's clipboard panel does, or its image. `row` is a
// ClipboardHistory.js displayRows() row.
Item {
  id: root

  property var row: null

  readonly property var swatches: Kind.of(row).colors || []
  readonly property real swatchH: swatches.length ? swatchBox.height + Tk.spacing.medium : 0
  onSwatchHChanged: refit()
  readonly property bool isImage: !!row && row.previewImage !== ""

  // The panel is sized to what it shows; ScreenScope reads `fit`, the
  // content size. An image takes its own aspect ratio, as the PR's
  // targetHeight does (there the height only, 200-600px): fitted inside
  // maxW x maxH, and small ones raised to minSide on their longer side;
  // while the next image loads the last fit stays, so the panel doesn't
  // jump. Text is textW wide and only as tall as it needs, up to maxH, past
  // which it is cut off (and scrolls).
  property real maxW: 0
  property real maxH: 0
  property real textW: 0
  // The panel's bottom inset is trimmed by the frame border (as every
  // drawer's frame side is); text gets it back so it sits as far from the
  // bottom as from the top.
  readonly property real textBottom: Tk.padding.medium + Tk.padding.large - Math.max(0, Tk.padding.large - Tk.border)
  readonly property real minSide: Tk.px(240)
  readonly property bool imageReady: isImage && image.status === Image.Ready && image.sourceSize.width > 0
  property size fit: Qt.size(0, 0)
  function refit() {
    if (!row) return
    if (!isImage) {
      if (textW > 0 && maxH > 0) fit = Qt.size(textW, Math.min(maxH, Math.ceil(body.implicitHeight + swatchH) + Tk.padding.medium + textBottom))
      return
    }
    if (!imageReady || maxW <= 0 || maxH <= 0) return
    const iw = image.sourceSize.width, ih = image.sourceSize.height
    const s = Math.min(maxW / iw, maxH / ih, Math.max(1, minSide / Math.max(iw, ih)))
    fit = Qt.size(Math.round(iw * s), Math.round(ih * s))
  }
  onImageReadyChanged: refit()
  onIsImageChanged: refit()
  onMaxWChanged: refit()
  onMaxHChanged: refit()
  onTextWChanged: refit()

  onRowChanged: { text.contentY = 0; refit() }

  // Just the entry: its whole text, or its image, straight on the panel's
  // own surface. Its kind and the keys are left out; the rows say the first.
  Item {
    anchors.fill: parent
    visible: !!root.row
    clip: true

    ClippingRectangle {
      visible: root.isImage
      anchors.fill: parent
      radius: Tk.rounding.medium
      color: "transparent"

      Image {
        id: image
        anchors.fill: parent
        source: root.isImage ? "file://" + root.row.previewImage : ""
        fillMode: Image.PreserveAspectFit
        asynchronous: true
        smooth: true
        mipmap: true
      }
    }

    FadeFlickable {
      id: text
      visible: !root.isImage
      anchors.fill: parent
      anchors.margins: Tk.padding.medium
      anchors.bottomMargin: root.textBottom
      fadeSize: Tk.px(20)
      contentWidth: width
      contentHeight: body.implicitHeight + root.swatchH
      clip: true
      ScrollBar.vertical: MScrollBar { flickable: text }

      Grid {
        id: swatchBox
        visible: root.swatches.length > 0
        width: text.width
        columns: Math.min(4, root.swatches.length)
        spacing: Tk.spacing.small
        Repeater {
          model: root.swatches
          Rectangle {
            required property var modelData
            width: (swatchBox.width - swatchBox.spacing * (swatchBox.columns - 1)) / Math.max(1, swatchBox.columns); height: root.swatches.length > 1 ? Tk.px(52) : Tk.px(120)
            radius: Tk.rounding.medium
            color: Qt.rgba(modelData.r / 255, modelData.g / 255, modelData.b / 255, modelData.a)
            border.width: 1; border.color: Colours.m3outlineVariant
          }
        }
      }
      MText {
        id: body
        y: root.swatchH
        onImplicitHeightChanged: root.refit()
        width: text.width
        text: root.swatches.length === 1 ? [Kind.hex(root.swatches[0]), Kind.rgb(root.swatches[0]), Kind.hsl(root.swatches[0])].join("\n")
          : root.swatches.length ? root.swatches.map(c => Kind.hex(c)).join("  ") : root.row && !root.isImage ? root.row.fullText : ""
        textFormat: Text.PlainText
        wrapMode: Text.WrapAnywhere
        font.family: Tk.mono
        font.pointSize: Tk.body.small
        color: Colours.m3onSurface
      }
    }
  }
}
