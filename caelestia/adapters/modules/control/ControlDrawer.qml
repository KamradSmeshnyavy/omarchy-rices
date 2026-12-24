import QtQuick
import "../.."

// caelestia: панель Super+M — капля, вытекающая из бара. Столбец плиток слит с баром, раздел вытекает из столбца и
// переезжает за выбранной плиткой. Тела обеих капель рисует рамка (ScreenScope → BlobSurface, r10 и r11), здесь —
// геометрия, содержимое и клавиши. Бар бывает с любой стороны: считаем «вдоль» бара и «поперёк» от него, place()
// переводит в координаты окна.
Item {
  id: root

  required property var scope
  required property var host
  // область внутри рамки: x, y, w, h
  required property rect area
  // Islands, Skew и Solo с баром сверху: столбец — это выросший остров, стоит на его месте
  readonly property bool isle: Tk.floaty && edge === "top"
  // ширина острова до роста: плитки держатся в его границах
  property real isleFrom: colL

  readonly property bool open: scope.control
  readonly property bool vert: scope.barVert
  readonly property string edge: scope.barPos
  readonly property real span: vert ? area.height : area.width

  // выбранный раздел помнит ScreenScope: панель открывается там, где её закрыли
  readonly property int index: Math.min(scope.controlIndex, pages.tiles.length - 1)
  readonly property string page: pages.tiles[index].id
  // курсор клавиатуры внутри раздела (иначе — на столбце)
  property bool inside: false

  ControlPages { id: pages; panel: root }

  signal keysWanted()
  function takeKeys() { keysWanted() }
  function close() { scope.control = false }
  function openSettings(name) { scope.control = false; host.toggle("settings", name) }

  // ------------------------------------------------------- движение
  // Сначала из бара выходит столбец, следом из него — раздел; назад — наоборот.
  property bool colOpen: false
  property bool secOpen: false
  Timer { id: follow; interval: Tk.durations.small / 3; onTriggered: if (!root.isle) root.open ? root.secOpen = true : root.colOpen = false }
  // Столбец — это растущий остров: раздел выходит, когда остров уже почти столбец, и уходит раньше него
  onColOffChanged: if (isle && open && colOff < 0.15) secOpen = true
  onSecOffChanged: if (isle && !open && secOff > 0.95) colOpen = false
  onOpenChanged: {
    follow.restart()
    if (open) { colOpen = true; inside = false; ControlService.refreshAll(); settle.restart() }
    else { secOpen = false; nav.clear(); if (isle && secOff > 0.95) colOpen = false }
  }
  property real colOffC: colOpen ? 0 : 1
  Behavior on colOffC { enabled: !liq.active; Anim {} }
  property real secOff: secOpen ? 0 : 1
  Behavior on secOff { Anim {} }
  LiquidDrawer { id: liq; name: "popouts"; open: root.colOpen; edge: root.edge }
  readonly property real colOff: liq.active ? liq.off : colOffC
  readonly property bool colVis: colOff < 0.999
  readonly property bool secVis: colVis && secOff < 0.999
  // Пока панель открывается, размеры ставятся сразу: раздел растёт из плитки, а не едет с прошлого места
  property bool settled: false
  Timer { id: settle; interval: 80; onTriggered: root.settled = true }
  onColVisChanged: if (!colVis) settled = false

  // ------------------------------------------------------ геометрия
  readonly property int tile: Tk.px(56)
  readonly property int step: tile + Tk.px(10)
  readonly property int pad: Tk.px(14)
  readonly property real colL: pad * 2 + step * (pages.tiles.length - 1) + tile
  readonly property real colT: pad * 2 + tile
  readonly property real colA: Math.round((span - colL) / 2)
  readonly property real colC: isle ? 0 : -(colT + 5 + Tk.inset) * colOff
  // на сколько тело заходит за бар и раздел — за столбец, чтобы капли не разрывались при растяжении
  readonly property real tuck: Tk.floaty ? 0 : colT * 0.4
  readonly property real secTuck: pad

  readonly property real tileA: colA + pad + step * index + tile / 2
  // Под горизонтальным баром раздел шириной с ряд плиток: края совпадают
  readonly property real secW: vert ? Tk.px(452) : colL
  readonly property real roomH: vert ? area.height : area.height - colT - Tk.padding.large
  readonly property real secHTarget: Math.min(roomH, (loader.item ? loader.item.implicitHeight : tile) + pad * 2)
  property real secH: secHTarget
  Behavior on secH { enabled: root.settled; Anim {} }
  readonly property real secL: vert ? secH : secW
  readonly property real secT: vert ? secW : secH
  readonly property real secATarget: {
    const size = vert ? secHTarget : secW
    const a = Math.round(Math.max(0, Math.min(tileA - size / 2, span - size)))
    // Край в паре пикселей от края столбца или рамки дал бы горбик: доводим до него
    const near = Tk.smoothing * 2
    if (a > 0 && a < near) return 0
    if (span - size - a > 0 && span - size - a < near) return span - size
    if (Math.abs(a - colA) < near) return colA
    if (Math.abs(a + size - colA - colL) < near) return colA + colL - size
    return a
  }
  property real secA: secATarget
  Behavior on secA { enabled: root.settled; Anim {} }
  // Плитка едет вместе с разделом: рост и сворачивание — из неё и в неё
  readonly property real grow: 1 - secOff
  function mix(a, b) { return a + (b - a) * Math.max(0, Math.min(1, grow)) }

  function place(a, c, la, lc) {
    return edge === "left" ? [area.x + c, area.y + a, lc, la]
      : edge === "right" ? [area.x + area.width - c - lc, area.y + a, lc, la]
      : edge === "top" ? [area.x + a, (isle ? Tk.inset : area.y) + c, la, lc]
      : [area.x + a, area.y + area.height - c - lc, la, lc]
  }
  // то, что нарисует рамка
  readonly property var colBody: place(colA, colC - tuck, colL, colT + tuck)
  readonly property var secBody: place(mix(tileA - tile / 2, secA), colC + colT - secTuck, mix(tile, secL), secTuck + secT * Math.max(0, grow))
  readonly property var colRect: colVis ? liq.rect(colBody) : null
  readonly property var secRect: secVis ? secBody : null
  readonly property real colRadius: Tk.concentric(Tk.rounding.large, pad)
  readonly property real secRadius: Tk.concentric(Tk.rounding.largeIncreased, pad)
  readonly property alias colVec: colDeform.vec
  readonly property alias secVec: secDeform.vec
  BlobDeform { id: colDeform; extra: liq.neck; amount: 0.1; cx: root.colBody[0] + root.colBody[2] / 2; cy: root.colBody[1] + root.colBody[3] / 2 }
  BlobDeform { id: secDeform; amount: 0.06; cx: root.secBody[0] + root.secBody[2] / 2; cy: root.secBody[1] + root.secBody[3] / 2 }

  // где панель принимает мышь (маска окна) и где сама видна
  function cut(r) {
    const x = Math.max(area.x, r[0]), y = Math.max(isle ? 0 : area.y, r[1])
    return Qt.rect(x, y, Math.max(0, Math.min(area.x + area.width, r[0] + r[2]) - x), Math.max(0, Math.min(area.y + area.height, r[1] + r[3]) - y))
  }
  readonly property rect colMask: colVis ? cut(colBody) : Qt.rect(0, 0, 0, 0)
  readonly property rect secMask: secVis ? cut(secBody) : Qt.rect(0, 0, 0, 0)
  function contains(x, y) {
    const hit = r => x >= r.x && x <= r.x + r.width && y >= r.y && y <= r.y + r.height
    return hit(colMask) || hit(secMask)
  }

  // ----------------------------------------------------- содержимое
  // Раздел: лежит на своём конечном месте, растущая капля его открывает
  Item {
    id: secClip
    x: root.secMask.x
    y: root.secMask.y
    width: root.secMask.width
    height: root.secMask.height
    visible: root.secVis
    clip: true
    MouseArea { anchors.fill: parent; onClicked: root.takeKeys() }
    Item {
      readonly property var at: root.place(root.secA, root.colC + root.colT, root.secL, root.secT)
      x: at[0] - secClip.x
      y: at[1] - secClip.y
      width: at[2]
      height: at[3]
      opacity: Math.max(0, Math.min(1, root.grow * 1.6 - 0.6))
      transform: Matrix4x4 { matrix: secDeform.matrixAt(root.secBody[2] / 2, root.secBody[3] / 2) }
      MFlickable {
        id: flick
        anchors.fill: parent
        anchors.margins: root.pad
        contentHeight: loader.height
        interactive: contentHeight > height + 1
        clip: interactive
        Loader {
          id: loader
          active: root.colVis
          width: flick.width
          sourceComponent: pages.tiles[root.index].page
          onLoaded: item.panel = root
        }
      }
    }
  }
  Item {
    id: colClip
    x: root.colMask.x
    y: root.colMask.y
    width: root.colMask.width
    height: root.colMask.height
    visible: root.colVis
    clip: root.colOff > 0 && !root.isle
    // У острова плитки проступают, когда он почти вырос, и подрастают вместе с ним
    opacity: root.isle ? Math.max(0, Math.min(1, (0.6 - root.colOff) / 0.5)) : 1
    scale: root.isle ? Math.min(1, (root.colL + (root.isleFrom - root.colL) * root.colOff) / root.colL) : 1
    transformOrigin: Item.Top
    Item {
      readonly property var at: root.place(root.colA, root.colC, root.colL, root.colT)
      x: at[0] - colClip.x
      y: at[1] - colClip.y
      width: at[2]
      height: at[3]
      transform: Matrix4x4 { matrix: colDeform.matrixAt(root.colBody[2] / 2, root.colBody[3] / 2) }
      Repeater {
        model: pages.tiles
        ControlTile {
          required property var modelData
          required property int index
          readonly property real a: root.pad + root.step * index
          x: root.vert ? root.pad : a
          y: root.vert ? a : root.pad
          width: root.tile
          height: root.tile
          icon: pages.icon(modelData.id)
          on: pages.on(modelData.id)
          current: index === root.index
          cursor: current && !root.inside
          // первый щелчок выбирает раздел, второй — переключает
          onClicked: {
            root.takeKeys()
            if (current) pages.toggle(modelData.id)
            else root.select(index)
          }
        }
      }
    }
  }

  // -------------------------------------------------------- клавиши
  NavCursor {
    id: nav
    space: root
    active: root.open && root.inside
    roots: loader.item ? [loader.item] : []
  }
  function select(i) {
    const n = pages.tiles.length
    inside = false
    nav.clear()
    flick.contentY = 0
    scope.controlIndex = (i + n) % n
    ControlService.refresh(page)
  }
  function selectId(id) {
    const i = pages.tiles.findIndex(t => t.id === id)
    if (i >= 0) select(i)
    return i >= 0
  }
  function enter() { inside = true; if (!nav.start()) inside = false }
  function leave() { inside = false; nav.clear() }

  // h j k l — по месту на клавиатуре, чтобы работали и в русской раскладке
  readonly property var byCode: ({ 43: "h", 44: "j", 45: "k", 46: "l" })
  function key(e) {
    const plain = !(e.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))
    const l = plain ? byCode[e.nativeScanCode] || "" : ""
    const dy = e.key === Qt.Key_Down || l === "j" ? 1 : e.key === Qt.Key_Up || l === "k" ? -1 : 0
    const dx = e.key === Qt.Key_Right || l === "l" ? 1 : e.key === Qt.Key_Left || l === "h" ? -1 : 0
    const enterKey = e.key === Qt.Key_Return || e.key === Qt.Key_Enter
    e.accepted = true
    if (e.key === Qt.Key_Escape) inside ? leave() : close()
    else if (e.key >= Qt.Key_1 && e.key < Qt.Key_1 + pages.tiles.length) select(e.key - Qt.Key_1)
    else if (e.key === Qt.Key_Tab) select(index + 1)
    else if (e.key === Qt.Key_Backtab) select(index - 1)
    else if (inside) {
      if (dx || dy) {
        // влево с самого левого места — назад к столбцу
        if (!nav.move(dx, dy) && dx < 0) leave()
      } else if (enterKey || e.key === Qt.Key_Space) nav.activate()
      else e.accepted = false
    } else {
      // Столбец идёт вдоль бара; поперёк от него — в раздел
      const along = vert ? dy : dx, across = vert ? dx : dy
      if (along) select(index + along)
      else if (across) { if (across === (edge === "right" || edge === "bottom" ? -1 : 1)) enter() }
      else if (enterKey) enter()
      else if (e.key === Qt.Key_Space) pages.toggle(page)
      else e.accepted = false
    }
  }
}
