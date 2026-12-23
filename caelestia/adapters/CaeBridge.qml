import QtQuick

// Мост для kamradsmeshnyavy.widgets и .image-picker: клавиши Omarchy (дашборд, плеер, питание, обзор, буфер, настройки) у райса
// Caelestia открывают его же панели. true — забрал; false — бар ещё не поднялся, пусть откроется обычная панель.
Item {
  function call(name) {
    const bar = CaeBus.bar
    if (!bar) return false
    switch (name) {
    case "dashboard": bar.toggle("dashboard"); return true
    case "nowplaying": bar.toggle("dashboard", "media"); return true
    case "power": bar.openSession(); return true
    case "overview": bar.toggle("overview"); return true
    case "clipboard": bar.toggle("launcher", "clipboard"); return true
    case "settings": bar.toggle("control"); return true
    case "sidebar": bar.toggle("sidebar"); return true
    case "prefs": bar.toggle("settings"); return true
    // карусели лаунчера — из kamradsmeshnyavy.image-picker (вид caelestia)
    case "wallpapers": bar.toggle("launcher", "wallpaper"); return true
    case "themes": bar.toggle("launcher", "theme"); return true
    case "wifi": return bar.summonBarWidget("omarchy.network")
    case "bluetooth": return bar.summonBarWidget("omarchy.bluetooth")
    }
    return false
  }
  function open(name) { return call(name) }
  function toggle(name) { return call(name) }
}
