pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// caelestia: перевод оболочки. Строки в коде — английские, vendor.py оборачивает те, что есть в i18n/ru.json, в
// Tr.t("…"); нет перевода — остаётся английская. Язык — как у Customizer: "lang" в ~/.config/omarchy/customizer.json,
// иначе $LANG.
QtObject {
  id: root

  readonly property string envLang: String(Quickshell.env("LANG") || "en").slice(0, 2)
  // Через text(), а не onLoaded: строки, которые считаются один раз при запуске, уже должны быть переведены
  readonly property string lang: {
    const raw = langFile.text()
    try { return JSON.parse(raw).lang || envLang } catch (e) { return envLang }
  }
  readonly property var dict: {
    const raw = lang === "en" ? "" : dictFile.text()
    if (raw === "") return ({})
    try { return JSON.parse(raw) } catch (e) { console.warn("caelestia: словарь не читается:", e); return ({}) }
  }
  readonly property var strings: dict.strings || ({})
  readonly property var files: dict.files || ({})
  readonly property var plurals: dict.plurals || ({})
  readonly property var locale: lang === "ru" ? Qt.locale("ru_RU") : Qt.locale()

  property FileView langFile: FileView {
    path: Quickshell.env("HOME") + "/.config/omarchy/customizer.json"
    blockLoading: true
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
  }
  property FileView dictFile: FileView {
    path: root.lang === "en" ? "" : String(Qt.resolvedUrl("../i18n/" + root.lang + ".json")).replace("file://", "")
    blockLoading: true
    printErrors: false
  }

  // ctx — файл, в котором у строки свой перевод ("Open" сети и "Open" кнопки)
  function t(s, ctx) {
    const own = ctx ? (files[ctx] || {})[s] : undefined
    return own !== undefined ? own : strings[s] !== undefined ? strings[s] : s
  }

  // Число со словом: Tr.n(3, "device", "devices") → «3 устройства»
  function n(count, one, many) {
    const forms = plurals[one]
    if (!forms) return count + " " + (count === 1 ? one : many)
    return count + " " + form(count, forms)
  }
  function noun(count, one, many) {
    const forms = plurals[one]
    return forms ? form(count, forms) : count === 1 ? one : many
  }
  function form(count, forms) {
    const a = Math.abs(count) % 100, b = a % 10
    return a > 10 && a < 20 ? forms[2] : b === 1 ? forms[0] : b > 1 && b < 5 ? forms[1] : forms[2]
  }

  // Поиск действия и по переводу, и по английскому имени
  function has(name, q) {
    if (String(name).toLowerCase().indexOf(q) >= 0) return true
    for (const k in strings) if (strings[k] === name && k.toLowerCase().indexOf(q) >= 0) return true
    return false
  }

  // Qt.formatDate и formatDateTime всегда английские; здесь — имена дней и месяцев языка оболочки
  function date(d, format) { return lang === "en" ? Qt.formatDateTime(d, format) : locale.toString(d, format) }
  function monthYear(d) {
    const m = locale.standaloneMonthName(d.getMonth(), Locale.LongFormat)
    return m.charAt(0).toUpperCase() + m.slice(1) + " " + d.getFullYear()
  }
}
