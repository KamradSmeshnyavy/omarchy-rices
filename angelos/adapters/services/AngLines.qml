pragma Singleton
import QtQuick
import Quickshell
import "../config"
import "AngelLines.js" as L

// omarchy: адаптер. Его пулы реплик (services/AngelLines.js) с репликами пары маскотов поверх (AngOverride.lines из
// темы: pairs/lines.py). Angel.qml обращается сюда вместо Lines.angel / demon / angelChatter / demonChatter (правка
// rewrite в vendor.json); у его ангела и демоницы — его же текст без изменений.
Singleton {
    readonly property var own: AngOverride.lines || ({})
    readonly property var angel: own.angel ? Object.assign({}, L.angel, own.angel) : L.angel
    readonly property var demon: own.demon ? Object.assign({}, L.demon, own.demon) : L.demon
    readonly property var angelChatter: own.angelChatter || L.angelChatter
    readonly property var demonChatter: own.demonChatter || L.demonChatter
}
