pragma Singleton
import QtQuick

// Где сейчас живёт перенесённый Bar.qml: его создаёт kamradsmeshnyavy.bar (RiceHost.qml), а панели просит
// kamradsmeshnyavy.widgets (CaeBridge.qml). Код оба грузят по одному пути, поэтому синглтон у них общий.
QtObject {
  property var bar: null
  // какую кнопку меню питания нажать, как только оно откроется («shutdown» из лаунчера)
  property string arm: ""
}
