import QtQuick
import "../.."

// caelestia: раздел панели Super+M — столбец строк, которые появляются одна за другой. Сервисы, которым нужен
// «пока открыто» (поиск сетей, список звука), раздел держит через hold() — от создания до уничтожения.
Column {
  id: root
  // ControlDrawer: закрыть панель, открыть настройки, вернуть клавиши
  property var panel
  signal holdRequested(bool on)
  Component.onCompleted: holdRequested(true)
  Component.onDestruction: holdRequested(false)

  spacing: Tk.spacing.small

  populate: Transition {
    id: rise
    SequentialAnimation {
      PropertyAction { property: "opacity"; value: 0 }
      PauseAnimation { duration: rise.ViewTransition.index * Tk.durations.small / 8 }
      Anim { property: "opacity"; from: 0; to: 1; type: "effects" }
    }
  }
  // Сдвиг обрывает появление (строка добавилась, пока раздел открывается) — поэтому и доводит прозрачность
  move: Transition {
    Anim { property: "y" }
    Anim { property: "opacity"; to: 1; type: "effects" }
  }
}
