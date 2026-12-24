import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import "../.."

// caelestia: полка — файлы, которые нужно перенести потом. Кладут перетаскиванием на панель или к краю экрана (ScreenScope
// откроет её сам), забирают так же; значок в заголовке тянет сразу все.
GlassCard {
  id: root
  readonly property var rows: ShelfService.rows
  readonly property int cols: 4
  readonly property real tileW: (width - Tk.padding.large * 2 - Tk.spacing.small * (cols - 1)) / cols
  readonly property real tileH: tileW * 0.72 + Tk.px(26)
  implicitHeight: col.implicitHeight + Tk.padding.extraLargeIncreased
  radius: Tk.rounding.large
  fill: ShelfService.over ? Colours.m3secondaryContainer : Colours.m3surfaceContainer
  Behavior on implicitHeight { Anim {} }

  // Перетаскивание наружу: list — пути, view — что нарисовать под курсором
  component Pull: DragHandler {
    property var list: []
    property Item view
    target: null
    acceptedButtons: Qt.LeftButton
    onActiveChanged: {
      if (!active || list.length === 0) return
      view.grabToImage(shot => {
        view.Drag.imageSource = shot.url
        view.Drag.mimeData = { "text/uri-list": ShelfService.uris(list) }
        view.Drag.active = true
      })
    }
  }

  ColumnLayout {
    id: col
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.top: parent.top
    anchors.margins: Tk.padding.large
    spacing: Tk.spacing.medium

    RowLayout {
      Layout.fillWidth: true
      spacing: Tk.spacing.medium
      Rectangle {
        id: all
        implicitWidth: implicitHeight
        implicitHeight: icon.implicitHeight + Tk.padding.large
        radius: Tk.rounding.full
        color: root.rows.length ? Colours.cOn : Colours.m3secondaryContainer
        Behavior on color { CAnim {} }
        Drag.dragType: Drag.Automatic
        Drag.supportedActions: Qt.CopyAction | Qt.LinkAction
        Drag.onDragStarted: ShelfService.dragging = true
        Drag.onDragFinished: { ShelfService.dragging = false; Drag.active = false }
        Pull { list: ShelfService.paths; view: all }
        HoverHandler { cursorShape: root.rows.length ? Qt.OpenHandCursor : Qt.ArrowCursor }
        MIcon {
          id: icon
          anchors.centerIn: parent
          text: "inventory_2"
          size: Tk.iconSize.large
          color: root.rows.length ? Colours.cOnText : Colours.m3onSecondaryContainer
        }
      }
      ColumnLayout {
        Layout.fillWidth: true
        spacing: 0
        MText { Layout.fillWidth: true; text: Tr.t("Shelf"); font.pointSize: Tk.body.medium; elide: Text.ElideRight }
        MText {
          Layout.fillWidth: true
          text: ShelfService.over && !ShelfService.dragging ? Tr.t("Let go to put it here")
            : root.rows.length > 1 ? Tr.t("Drag the icon to take all") : root.rows.length ? Tr.t("Drag it where you need") : Tr.t("Drop files here")
          color: Colours.m3onSurfaceVariant
          font.pointSize: Tk.body.small
          elide: Text.ElideRight
        }
      }
      IconButton { visible: root.rows.length > 0; type: "text"; icon: "content_copy"; padding: Tk.padding.small; onClicked: ShelfService.copyAll() }
      IconButton { visible: root.rows.length > 0; type: "text"; icon: "clear_all"; padding: Tk.padding.small; onClicked: ShelfService.clear() }
    }

    FadeFlickable {
      visible: root.rows.length > 0
      Layout.fillWidth: true
      Layout.preferredHeight: Math.min(grid.implicitHeight, root.tileH * 2 + Tk.spacing.small)
      contentWidth: width
      contentHeight: grid.implicitHeight
      interactive: contentHeight > height + 1
      fadeSize: Tk.px(16)
      clip: true
      Grid {
        id: grid
        columns: root.cols
        spacing: Tk.spacing.small
        Repeater {
          model: root.rows
          Item {
            id: tile
            required property var modelData
            width: root.tileW
            height: root.tileH
            opacity: Drag.active ? 0.4 : 1
            Drag.dragType: Drag.Automatic
            Drag.supportedActions: Qt.CopyAction | Qt.LinkAction
            Drag.onDragStarted: ShelfService.dragging = true
            Drag.onDragFinished: { ShelfService.dragging = false; Drag.active = false }
            Pull { id: pull; list: [tile.modelData.path]; view: tile }
            HoverHandler { id: hover }
            TapHandler { onTapped: FileService.open(tile.modelData) }
            ClippingRectangle {
              id: pic
              width: parent.width
              height: root.tileW * 0.72
              radius: Tk.rounding.medium
              color: Colours.layer(Colours.palette.m3surfaceContainerHighest, 2)
              MIcon {
                visible: thumb.status !== Image.Ready
                anchors.centerIn: parent
                text: tile.modelData.icon
                fill: tile.modelData.dir ? 1 : 0
                size: Tk.iconSize.extraLarge
                color: Colours.m3onSurfaceVariant
              }
              Image {
                id: thumb
                anchors.fill: parent
                source: tile.modelData.thumb ? "file://" + tile.modelData.thumb.split("/").map(encodeURIComponent).join("/") : ""
                sourceSize.width: 200
                sourceSize.height: 200
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
              }
              Rectangle {
                visible: hover.hovered && !pull.active && !tile.Drag.active
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.margins: Tk.padding.extraSmall / 2
                width: cross.implicitWidth + Tk.padding.extraSmall
                height: width
                radius: Tk.pill(height)
                color: Colours.palette.m3inverseSurface
                MIcon { id: cross; anchors.centerIn: parent; text: "close"; size: Tk.iconSize.small; color: Colours.palette.m3inverseOnSurface }
                TapHandler { gesturePolicy: TapHandler.ReleaseWithinBounds; onTapped: ShelfService.remove(tile.modelData.path) }
              }
            }
            MText {
              anchors.bottom: parent.bottom
              width: parent.width
              text: tile.modelData.name
              textFormat: Text.PlainText
              horizontalAlignment: Text.AlignHCenter
              elide: Text.ElideMiddle
              font.pointSize: Tk.label.medium
              color: Colours.m3onSurfaceVariant
            }
          }
        }
      }
    }
  }
}
