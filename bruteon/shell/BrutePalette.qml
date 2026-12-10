import QtQuick
import "./services"

// omarchy: адаптер. Его Theme (services/Theme.qml) для плагинов Omarchy — SheetBrute (Super+Alt+I), MenuBrute (Super+M):
// они грузят этот файл Loader-ом из ~/.local/share/omarchy-bruteon/shell и берут цвета его светлого / тёмного режима
// как есть (уголь, обводка, тень, пастели). Item — Loader не грузит невизуальные объекты.
Item {
    readonly property bool dark: Theme.isDark
    readonly property color panel: Theme.panel
    readonly property color base: Theme.base
    readonly property color container: Theme.container
    readonly property color well: Theme.well
    readonly property color ink: Theme.ink
    readonly property color line: Theme.line
    readonly property color lineOuter: Theme.lineOuter
    readonly property color shadow: Theme.shadow
    readonly property color peach: Theme.peach
    readonly property color rose: Theme.rose
    readonly property color mint: Theme.mint
    readonly property color lavender: Theme.lavender
    readonly property color yellow: Theme.yellow
    readonly property real shadowScale: Theme.shadowScale
    readonly property string font: Theme.font
    readonly property string fontBold: Theme.fontBold
    readonly property int rChip: Theme.rChip
    readonly property int rCard: Theme.rCard
    readonly property int rPanel: Theme.rPanel
    function textOn(c) { return Theme.textOn(c) }
    function mix(a, b, k) { return Theme.mix(a, b, k) }
}
