pragma Singleton
import QtQuick
import Quickshell

// omarchy: адаптер. То, что Omarchy (тема райса, angelos.json) кладёт поверх его кода; AngHost заполняет из темы.
//   accent   — акцент темы (omarchy-rice-accent перекрашивает её) вместо flavor.accent в Theme.qml
//   lightRig / darkRig — папки спрайтов маскота пары (kitsune ↔ onryo, …) вместо angel / demon в SpriteRig.qml;
//              пусто — его ангел и демоница
//   hellLook — тьма пары в формате его story/circles.json поверх круга в HellLook.qml (палитра, камень бара, подписи)
Singleton {
    property string accent: ""
    property string lightRig: ""
    property string darkRig: ""
    property var hellLook: null
    //   lines    — реплики пары поверх его пулов (pairs/lines.py: angel / demon / angelChatter / demonChatter)
    property var lines: null
    //   noHell   — без рая и ада (пары маскотов: Андроид, Кицунэ…): бросок даёт «фух», toHell / портал не работают
    property bool noHell: false
}
