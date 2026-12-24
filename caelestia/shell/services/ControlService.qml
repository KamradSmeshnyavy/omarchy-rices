pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import ".."
import "../core/Variants.js" as Variants

// caelestia: то, чего нет у сервисов оболочки, для панели Super+M (modules/control): DNS, VPN, темы райса, режим
// чтения, кто управляет питанием. Опрос — только пока открыт раздел (refresh), данные — scripts/control.py.
QtObject {
  id: root

  readonly property string script: String(Qt.resolvedUrl("../scripts/control.py")).replace("file://", "")

  property var dns: ({ uuid: "", dev: "", servers: [] })
  property var vpn: ({ tailscale: { present: false, up: false, login: false, exit: "", nodes: [] }, v2rayn: { present: false, up: false, name: "" } })
  property var themes: []
  property var power: ({ profiles: false, tlp: false, mode: "" })
  property bool reading: false
  property bool readingHere: false
  // действие, которое ещё идёт: "dns", "tailscale", "exit", "theme"
  property string busy: ""
  property string failed: ""

  readonly property var ts: vpn.tailscale
  readonly property var v2: vpn.v2rayn
  readonly property bool vpnUp: ts.up || v2.up

  function refresh(what) {
    if (what === "wifi") dnsRead.running = true
    else if (what === "vpn") vpnRead.running = true
    else if (what === "display") readingRead.running = true
    else if (what === "power") powerRead.running = true
    else if (what === "look") themesRead.running = true
  }
  // Значки столбца показывают состояние всех разделов сразу
  function refreshAll() { for (const w of ["wifi", "vpn", "display", "power", "look"]) refresh(w) }

  component Read: Process {
    id: rd
    required property string what
    signal got(var data)
    command: [root.script, what]
    stdout: StdioCollector {
      onStreamFinished: { try { rd.got(JSON.parse(text)) } catch (e) {} }
    }
  }
  property Read dnsRead: Read { what: "dns"; onGot: d => root.dns = d }
  property Read vpnRead: Read { what: "vpn"; onGot: d => root.vpn = d }
  property Read themesRead: Read { what: "themes"; onGot: d => root.themes = d }
  property Read powerRead: Read { what: "power"; onGot: d => root.power = d }

  function act(kind, args, after) {
    if (busy !== "") return false
    busy = kind
    failed = ""
    action.after = after || ""
    action.command = [script].concat(args)
    action.running = true
    return true
  }
  property Process action: Process {
    property string after
    stdout: StdioCollector { id: actionOut }
    onExited: {
      let ok = false
      try { ok = JSON.parse(actionOut.text).ok } catch (e) {}
      root.failed = ok ? "" : root.busy
      root.busy = ""
      if (after !== "") root.refresh(after)
    }
  }

  // ---------------------------------------------------------------- DNS
  readonly property var dnsPresets: [
    { id: "auto", name: Tr.t("Auto"), servers: [] },
    { id: "cloudflare", name: "1.1.1.1", servers: ["1.1.1.1", "1.0.0.1", "2606:4700:4700::1111", "2606:4700:4700::1001"] },
    { id: "adguard", name: "AdGuard", servers: ["94.140.14.14", "94.140.15.15", "2a10:50c0::ad1:ff", "2a10:50c0::ad2:ff"] }
  ]
  // "" — свои адреса, которых нет среди готовых
  readonly property string dnsPreset: {
    const now = dns.servers
    const hit = dnsPresets.find(p => p.servers.length ? now.indexOf(p.servers[0]) === 0 : now.length === 0)
    return hit ? hit.id : ""
  }
  function setDns(id) {
    const p = dnsPresets.find(x => x.id === id)
    if (!p || !dns.uuid || id === dnsPreset) return
    act("dns", ["dns-set", dns.uuid, dns.dev].concat(p.servers), "wifi")
  }

  // ---------------------------------------------------------------- VPN
  function setTailscale(on) { act("tailscale", ["tailscale", on ? "up" : "down"], "vpn") }
  function setExit(ip) { act("exit", ip ? ["exit", ip] : ["exit"], "vpn") }

  // --------------------------------------------------------------- темы
  readonly property string theme: themeName.text().trim()
  readonly property var themeNow: themes.find(t => t.id === theme) || null
  readonly property string themePair: themeNow ? themeNow.pair : ""
  property FileView themeName: FileView {
    path: Quickshell.env("HOME") + "/.local/state/omarchy/current/theme.name"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
  }
  function setTheme(id) { if (id && id !== theme) Wallpapers.setTheme(id) }

  // --------------------------------------------------------- цвета из обоев
  // Тема dynamic-caelestia: omarchy-rice-dynamic + build.py райса. Следит за обоями сама (плагин обоев), здесь —
  // включить, выбрать схему и светлую / тёмную. themeBefore — куда вернуться.
  readonly property bool dynamic: theme === "dynamic-caelestia"
  property string dynScheme: "wallpaper"
  property string dynSettings       // всё, от чего зависят цвета, — чтобы пересчитать палитры в карусели
  property string dynLead: "bright"     // главный цвет: самый заметный на обоях | second — следующий
  property string dynPanels: "dark"     // фон панелей: почти чёрный | colour — цвет самих обоев
  property string dynCode: "classic"    // цвета в коде: как у автора | accent — по важности | calm — сдержанно
  property FileView dynFile: FileView {
    path: Quickshell.env("HOME") + "/.config/omarchy/dynamic.json"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: {
      try {
        const d = JSON.parse(text()).caelestia || {}
        root.dynScheme = d.scheme || "wallpaper"
        root.dynLead = d.lead || "bright"
        root.dynPanels = d.panels || "dark"
        root.dynCode = d.code || "classic"
        root.dynSettings = JSON.stringify(d)
      } catch (e) {}
    }
  }
  property Process dynRun: Process {
    onExited: code => { root.failed = code === 0 ? "" : "dynamic"; if (root.busy === "dynamic") root.busy = "" }
  }
  function dynCall(args) {
    if (dynRun.running) return
    busy = "dynamic"
    dynRun.command = ["omarchy-rice-dynamic"].concat(args)
    dynRun.running = true
  }
  function setDynamic(on) {
    if (on === dynamic) return
    if (!on) {
      // меняются только цвета, обои остаются
      Quickshell.execDetached(["env", "OMARCHY_THEME_SKIP_BACKGROUND=1", "omarchy-theme-set", Config.o.look.themeBefore || (Colours.light ? "caelestia-light" : "caelestia-dark")])
      return
    }
    Config.set("look.themeBefore", theme)
    dynCall(["build", "caelestia"].concat(Wallpapers.currentWall ? [Wallpapers.currentWall] : []))
  }
  function setDynScheme(id) { if (id !== dynScheme) { dynScheme = id; dynCall(["set", "caelestia", "--scheme", id]) } }
  function setDynLead(id) { if (id !== dynLead) { dynLead = id; dynCall(["set", "caelestia", "--lead", id]) } }
  function setDynPanels(id) { if (id !== dynPanels) { dynPanels = id; dynCall(["set", "caelestia", "--panels", id]) } }
  function setDynCode(id) { if (id !== dynCode) { dynCode = id; dynCall(["set", "caelestia", "--code", id]) } }
  function setMode(id) {
    if (dynamic) dynCall(["set", "caelestia", "--mode", id])
    else if (themeNow && themeNow.mode !== id) setTheme(themePair)
  }

  // ------------------------------------------------------------ вариант
  // Пресет варианта применяет Customizer: и оболочка, и отступы окон; тема, обои и шрифты остаются.
  readonly property string variant: Config.o.look.variant
  readonly property string customizer: Quickshell.env("HOME") + "/.config/omarchy/plugins/kamradsmeshnyavy.customizer/backend/run.py"
  // Что поменяли в варианте, запоминает он же: вернулись к варианту — вернулись и правки.
  function setVariant(id) { if (id !== variant) applyVariant("variant", id) }
  function resetVariant() { applyVariant("variant-reset", variant) }
  function applyVariant(how, id) { Quickshell.execDetached(["/usr/bin/python3", "-I", customizer, "apply", how, Variants.byId(id).preset]) }

  // Окна вплотную к бару и друг к другу (Classic, Glass, Matrix): отступы и углы Hyprland ставит Customizer
  // Значение передаём сами: файл настроек сохраняется позже, и в нём ещё прежнее. При запуске тоже — вдруг разошлись.
  readonly property string flush: !Config.loaded ? "" : Config.o.look.flush && ["classic", "glass", "matrix"].indexOf(Config.o.look.variant) >= 0 ? "on" : "off"
  onFlushChanged: flushLater.restart()
  Component.onCompleted: flushLater.restart()
  property Timer flushLater: Timer {
    interval: 80
    onTriggered: if (root.flush) Quickshell.execDetached(["/usr/bin/python3", "-I", root.customizer, "apply", "variant-windows", root.flush])
  }

  // ------------------------------------------------------- режим чтения
  readonly property string readingScript: Quickshell.env("HOME") + "/.config/omarchy/plugins/kamradsmeshnyavy.customizer/scripts/reading-mode.sh"
  property Process readingRead: Process {
    command: [root.readingScript, "status"]
    stdout: StdioCollector { onStreamFinished: { const s = text.trim(); root.readingHere = s !== ""; root.reading = s === "on" } }
  }
  function setReading(on) {
    reading = on
    Quickshell.execDetached([readingScript, on ? "on" : "off"])
  }
}
