pragma Singleton
import QtQuick
import Quickshell

// omarchy: адаптер. Акцент темы Omarchy поверх его «вкуса» (overdose): omarchy-rice-accent перекрашивает тему райса,
// AngHost кладёт её акцент сюда, а Theme.qml (правка rewrite в vendor.json) берёт его вместо flavor.accent.
// Пусто — его собственный акцент.
Singleton {
    property string accent: ""
}
