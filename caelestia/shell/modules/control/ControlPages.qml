import QtQuick
import Quickshell
import Quickshell.Services.UPower
import "../.."

// caelestia: семь разделов панели Super+M. Свои — только раскладка и то, чего нет у оболочки (ControlService);
// сети, Bluetooth, звук, яркость, ночной свет и «не засыпать» — её же сервисы.
QtObject {
  id: root
  property var panel

  // Плитки столбца: состояние видно, не открывая раздел. toggle — второй щелчок или Пробел.
  readonly property var tiles: [
    { id: "wifi", page: wifi }, { id: "bluetooth", page: bluetooth },
    { id: "vpn", page: vpn }, { id: "audio", page: audio },
    { id: "display", page: display }, { id: "power", page: power },
    { id: "look", page: look }
  ]
  readonly property var dev: UPower.displayDevice
  readonly property bool laptop: !!dev && dev.isLaptopBattery
  readonly property bool charging: !!dev && [UPowerDeviceState.Charging, UPowerDeviceState.FullyCharged, UPowerDeviceState.PendingCharge].includes(dev.state)

  function icon(id) {
    switch (id) {
    case "wifi": return !NetService.wifiEnabled ? "wifi_off" : NetService.connectedNetwork ? Sys.networkIcon(NetService.strength(NetService.connectedNetwork)) : "wifi"
    case "bluetooth": return !BtService.enabled ? "bluetooth_disabled" : BtService.devices.some(d => d && d.connected) ? "bluetooth_connected" : "bluetooth"
    case "vpn": return ControlService.vpnUp ? "vpn_lock" : "vpn_key"
    case "audio": return AudioService.volumeIcon(AudioService.volume, AudioService.muted)
    case "display": return NightLight.on ? "nightlight" : "brightness_6"
    case "power": return IdleService.enabled ? "coffee" : laptop ? Sys.batteryIcon(dev.percentage, charging) : "power"
    case "look": return "palette"
    }
    return ""
  }
  function on(id) {
    switch (id) {
    case "wifi": return NetService.wifiEnabled
    case "bluetooth": return BtService.enabled
    case "vpn": return ControlService.vpnUp
    case "audio": return !AudioService.muted
    case "display": return NightLight.on
    case "power": return IdleService.enabled
    }
    return false
  }
  function toggle(id) {
    switch (id) {
    case "wifi": NetService.setWifiEnabled(!NetService.wifiEnabled); break
    case "bluetooth": BtService.setEnabled(!BtService.enabled); break
    case "vpn": if (ControlService.ts.present) ControlService.setTailscale(!ControlService.ts.up); break
    case "audio": AudioService.setMuted(!AudioService.muted); break
    case "display": NightLight.set(!NightLight.on); break
    case "power": IdleService.toggle(); break
    case "look": ControlService.setTheme(ControlService.themePair); break
    }
  }

  // ------------------------------------------------------------- Wi-Fi
  property Component wifi: Component {
    ControlPage {
      id: pg
      onHoldRequested: on => { NetService.holdScan(on); if (!on) NetService.passwordSsid = "" }

      PopoutHeader {
        width: parent.width
        icon: root.icon("wifi")
        title: Tr.t("Wireless")
        subtitle: !NetService.wifiEnabled ? Tr.t("Off") : NetService.connectedNetwork ? Tr.n(NetService.networks.length, "network", "networks") : Tr.t("Not connected")
        active: NetService.wifiEnabled
        hasToggle: true
        checked: NetService.wifiEnabled
        onToggled: c => NetService.setWifiEnabled(c)
      }
      ControlRow {
        visible: Sys.ethernet
        icon: "cable"
        title: Tr.t("Ethernet")
        subtitle: Tr.t("Connected")
        active: true
        pressable: false
      }
      Column {
        visible: NetService.wifiEnabled
        width: parent.width
        spacing: Tk.spacing.extraSmall / 2
        Repeater {
          id: nets
          model: ScriptModel { values: NetService.sorted(6) }
          Column {
            id: ap
            required property var modelData
            required property int index
            readonly property bool asking: NetService.passwordSsid === modelData.name && !NetService.isEnterprise(modelData.security)
            width: parent.width
            spacing: Tk.spacing.extraSmall / 2
            ControlRow {
              first: ap.index === 0
              last: ap.index === nets.count - 1 && !ap.asking
              active: ap.modelData.connected
              loading: NetService.busy && NetService.actionSsid === ap.modelData.name
              warning: NetService.failureSsid === ap.modelData.name && NetService.failureReason !== ""
              icon: Sys.networkIcon(NetService.strength(ap.modelData))
              title: ap.modelData.name
              subtitle: loading ? Tr.t("Connecting...") : warning ? NetService.failureReason : ap.modelData.connected ? Tr.t("Connected")
                : ap.modelData.known ? Tr.t("Saved", "ControlPages") : NetService.isOpen(ap.modelData.security) ? Tr.t("Open", "ControlPages") : Tr.t("Secured")
              // Подключённую сеть случайным нажатием не рвём: для этого — кнопка справа
              pressable: !ap.modelData.connected
              onClicked: {
                if (NetService.isEnterprise(ap.modelData.security) && !ap.modelData.known) root.panel.openSettings("network")
                else NetService.activate(ap.modelData)
              }
              IconButton {
                visible: ap.modelData.connected
                icon: "link_off"
                type: "text"
                onClicked: NetService.disconnect(ap.modelData)
              }
            }
            Loader {
              active: ap.asking
              visible: active
              height: item ? item.implicitHeight + Tk.spacing.small * 2 : 0
              width: parent.width
              sourceComponent: OutlinedField {
                id: pass
                // подпись поля поднимается на рамку — оставляем ей место под строкой
                transform: Translate { y: Tk.spacing.small }
                placeholderText: Tr.t("Password")
                verticalPadding: Tk.padding.medium
                field.echoMode: TextInput.Password
                Component.onCompleted: field.forceActiveFocus()
                Component.onDestruction: if (root.panel) root.panel.takeKeys()
                onAccepted: { NetService.connectWithPsk(ap.modelData, text); root.panel.takeKeys() }
                Keys.onEscapePressed: NetService.passwordSsid = ""
              }
            }
          }
        }
      }
      ControlHead { visible: ControlService.dns.uuid !== ""; text: "DNS" + (ControlService.dnsPreset === "" ? " · " + ControlService.dns.servers.slice(0, 2).join(", ") : "") }
      ControlSegments {
        visible: ControlService.dns.uuid !== ""
        disabled: ControlService.busy === "dns"
        model: ControlService.dnsPresets.map(p => ({ id: p.id, name: p.id === "auto" ? Tr.t("Auto") : p.name, icon: "" }))
        current: ControlService.dnsPreset
        onPicked: id => ControlService.setDns(id)
      }
      Buttons { page: "network"; action: Tr.t("Rescan"); actionIcon: "wifi_find"; onActed: Sys.run("nmcli device wifi rescan") }
    }
  }

  // --------------------------------------------------------- Bluetooth
  property Component bluetooth: Component {
    ControlPage {
      id: bt
      property bool search: false
      function look(on) { if (on !== search) { search = on; BtService.holdDiscovery(on) } }
      onHoldRequested: on => { if (!on) look(false) }
      readonly property var shown: {
        const rank = d => d.connected ? 0 : 1
        const mine = [...BtService.saved].sort((a, b) => rank(a) - rank(b) || BtService.label(a).localeCompare(BtService.label(b)))
        return mine.concat(search ? BtService.discovered : []).slice(0, 7)
      }

      PopoutHeader {
        readonly property int conn: BtService.devices.filter(d => d && d.connected).length
        width: parent.width
        icon: root.icon("bluetooth")
        title: "Bluetooth"
        subtitle: !BtService.enabled ? Tr.t("Off") : conn > 0 ? Tr.t("Connected: ") + conn : Tr.t("No connected devices")
        active: BtService.enabled
        hasToggle: true
        checked: BtService.enabled
        onToggled: c => BtService.setEnabled(c)
      }
      Column {
        visible: BtService.enabled
        width: parent.width
        spacing: Tk.spacing.extraSmall / 2
        Repeater {
          id: devs
          model: ScriptModel { values: bt.shown }
          ControlRow {
            required property var modelData
            required property int index
            readonly property string pending: BtService.pendingOf(modelData)
            first: index === 0
            last: index === devs.count - 1
            active: modelData.connected
            loading: pending !== ""
            warning: modelData.connected && modelData.batteryAvailable && modelData.battery < 0.2
            icon: Sys.bluetoothIcon(modelData.icon)
            title: BtService.label(modelData)
            navKey: modelData.address
            subtitle: pending === "disconnecting" ? Tr.t("Disconnecting...") : pending !== "" ? Tr.t("Connecting...")
              : modelData.connected ? (modelData.batteryAvailable ? Math.round(modelData.battery * 100) + Tr.t("% battery") : Tr.t("Connected"))
              : BtService.remembered(modelData) ? Tr.t("Saved", "ControlPages") : Tr.t("Not paired")
            onClicked: BtService.toggle(modelData)
          }
        }
      }
      Buttons {
        page: "bluetooth"
        action: bt.search ? Tr.t("Stop search") : Tr.t("Discover")
        actionIcon: "bluetooth_searching"
        off: !BtService.enabled
        onActed: bt.look(!bt.search)
      }
    }
  }

  // --------------------------------------------------------------- VPN
  property Component vpn: Component {
    ControlPage {
      Title { text: "VPN" }
      ControlRow {
        visible: ControlService.ts.present
        icon: "vpn_lock"
        title: "Tailscale"
        subtitle: ControlService.busy === "tailscale" ? Tr.t("Please wait...") : ControlService.ts.login ? Tr.t("Sign in needed: tailscale up")
          : ControlService.failed === "tailscale" ? Tr.t("Didn't work: check it in a terminal") : ControlService.ts.up ? Tr.t("On") : Tr.t("Off")
        warning: ControlService.failed === "tailscale" || ControlService.ts.login
        loading: ControlService.busy === "tailscale"
        toggle: true
        checked: ControlService.ts.up
        onClicked: ControlService.setTailscale(!ControlService.ts.up)
      }
      ControlHead { visible: exits.visible; text: Tr.t("Exit node") }
      Column {
        id: exits
        visible: ControlService.ts.up && ControlService.ts.nodes.length > 0
        width: parent.width
        spacing: Tk.spacing.extraSmall / 2
        ControlRow {
          title: Tr.t("None")
          last: false
          active: ControlService.ts.exit === ""
          mark: active
          onClicked: ControlService.setExit("")
        }
        Repeater {
          model: ScriptModel { values: ControlService.ts.nodes; objectProp: "ip" }
          ControlRow {
            required property var modelData
            required property int index
            first: false
            last: index === ControlService.ts.nodes.length - 1
            title: modelData.name
            subtitle: modelData.online ? modelData.place : Tr.t("Not on the network")
            active: ControlService.ts.exit === modelData.ip
            mark: active
            pressable: modelData.online || active
            onClicked: ControlService.setExit(modelData.ip)
          }
        }
      }
      ControlRow {
        id: v2row
        visible: ControlService.v2.present
        icon: "public"
        title: "v2rayN"
        subtitle: ControlService.v2.up ? (ControlService.v2.name || Tr.t("On")) : Tr.t("Off")
        active: ControlService.v2.up
        onClicked: { root.panel.close(); Quickshell.execDetached(["gtk-launch", "v2rayN-bin"]) }
        MIcon { text: "open_in_new"; size: Tk.iconSize.small; color: v2row.active ? Colours.m3onSecondaryContainer : Colours.m3onSurfaceVariant }
      }
      ControlRow {
        visible: !ControlService.ts.present && !ControlService.v2.present
        icon: "vpn_key_off"
        title: Tr.t("No VPN found")
        subtitle: Tr.t("Tailscale and v2rayN show up here")
        pressable: false
      }
    }
  }

  // -------------------------------------------------------------- звук
  property Component audio: Component {
    ControlPage {
      onHoldRequested: on => AudioService.users += on ? 1 : -1
      Title { text: Tr.t("Sound") }
      ControlSlider {
        title: Tr.t("Volume")
        icon: AudioService.volumeIcon(AudioService.volume, AudioService.muted)
        button: true
        off: AudioService.muted
        value: AudioService.volume
        onMoved: v => AudioService.setVolume(v)
        onPressedIcon: AudioService.setMuted(!AudioService.muted)
      }
      ControlSlider {
        visible: !!AudioService.source
        title: Tr.t("Microphone")
        icon: AudioService.micIcon(AudioService.sourceVolume, AudioService.sourceMuted)
        button: true
        off: AudioService.sourceMuted
        value: AudioService.sourceVolume
        onMoved: v => AudioService.setSourceVolume(v)
        onPressedIcon: AudioService.setSourceMuted(!AudioService.sourceMuted)
      }
      ControlHead { text: Tr.t("Output device") }
      Devices { list: AudioService.sinks; now: AudioService.sink; icon: "speaker"; onPicked: n => AudioService.setAudioSink(n) }
      ControlHead { visible: AudioService.sources.length > 1; text: Tr.t("Input device") }
      Devices { visible: AudioService.sources.length > 1; list: AudioService.sources; now: AudioService.source; icon: "mic"; onPicked: n => AudioService.setAudioSource(n) }
      Buttons { page: "audio" }
    }
  }
  component Title: MText {
    width: parent ? parent.width : implicitWidth
    leftPadding: Tk.padding.extraSmall
    bottomPadding: Tk.padding.extraSmall
    font.pointSize: Tk.title.medium
    weight: Font.Medium
    elide: Text.ElideRight
  }
  component Devices: Column {
    id: dv
    property var list: []
    property var now
    property string icon
    signal picked(var node)
    width: parent ? parent.width : 0
    spacing: Tk.spacing.extraSmall / 2
    Repeater {
      model: dv.list
      ControlRow {
        required property var modelData
        required property int index
        first: index === 0
        last: index === dv.list.length - 1
        icon: dv.icon
        title: AudioService.deviceName(modelData)
        active: dv.now === modelData
        mark: active
        onClicked: dv.picked(modelData)
      }
    }
  }

  // ------------------------------------------------------------- экран
  property Component display: Component {
    ControlPage {
      onHoldRequested: on => on ? DisplayService.hold() : DisplayService.release()
      Title { text: Tr.t("Display", "ControlPages") }
      Repeater {
        model: Quickshell.screens.map(s => s.name).filter(n => DisplayService.brightness[n] !== undefined)
        ControlSlider {
          required property string modelData
          title: Quickshell.screens.length > 1 ? Tr.t("Brightness") + " · " + modelData : Tr.t("Brightness")
          icon: "brightness_6"
          value: (DisplayService.brightness[modelData] || 0) / 100
          // Ниже одного процента экран гаснет совсем
          onMoved: v => DisplayService.setBrightness(modelData, Math.max(1, Math.round(v * 100)))
        }
      }
      ControlRow {
        icon: "nightlight"
        title: Tr.t("Night light")
        subtitle: NightLight.on ? NightLight.cfg.nightTemp + " K" : Tr.t("Off")
        toggle: true
        checked: NightLight.on
        onClicked: NightLight.set(!NightLight.on)
      }
      ControlSlider {
        visible: NightLight.on
        title: Tr.t("Warmth")
        icon: "thermostat"
        // правее — теплее: 6000 K … 2500 K
        value: (6000 - NightLight.cfg.nightTemp) / 3500
        valueText: Math.round((6000 - pos * 3500) / 100) * 100 + " K"
        onMoved: v => NightLight.setTemperature(Math.round((6000 - v * 3500) / 100) * 100)
      }
      ControlRow {
        visible: ControlService.readingHere
        icon: "menu_book"
        title: Tr.t("Reading mode")
        subtitle: Tr.t("Paper page instead of the desktop")
        toggle: true
        checked: ControlService.reading
        onClicked: ControlService.setReading(!ControlService.reading)
      }
      ControlSegments {
        visible: ControlService.readingHere && ControlService.reading
        model: [{ id: "light", name: Tr.t("Light paper") }, { id: "dark", name: Tr.t("Dark paper") }, { id: "auto", name: Tr.t("As the theme") }]
        current: SheetStore.get("reading.tone") || ""
        onPicked: id => SheetStore.set("reading.tone", id)
        Component.onCompleted: SheetStore.need(["reading.tone"])
      }
      Buttons { page: "display" }
    }
  }

  // ----------------------------------------------------------- питание
  property Component power: Component {
    ControlPage {
      id: pw
      function fmt(s) {
        const h = Math.floor(s / 3600), m = Math.floor(s / 60) % 60
        return (h ? Tr.n(h, "hour", "hours") + " " : "") + Tr.n(m, "min", "mins")
      }
      function modeName(m) {
        return m === "performance" ? Tr.t("Performance", "ControlPages") : m === "low-power" ? Tr.t("Power saver") : m === "balanced" ? Tr.t("Balanced") : m
      }
      Title { text: Tr.t("Power", "ControlPages") }
      Rectangle {
        visible: root.laptop
        width: parent.width
        implicitHeight: Tk.px(88)
        radius: Tk.rounding.extraLarge
        color: Colours.m3surfaceContainer
        clip: true
        // Заряд — заливка карточки, как в попауте батареи
        Rectangle {
          property real level: 0
          Component.onCompleted: level = Qt.binding(() => root.dev ? root.dev.percentage : 0)
          width: parent.width * level
          height: parent.height
          topLeftRadius: parent.radius
          bottomLeftRadius: parent.radius
          topRightRadius: Tk.rounding.small
          bottomRightRadius: Tk.rounding.small
          color: root.dev && root.dev.percentage < 0.2 && !root.charging ? Colours.m3errorContainer : Colours.m3secondaryContainer
          Behavior on level { Anim { type: "slowSpatial" } }
          Behavior on color { CAnim {} }
        }
        MText {
          id: perc
          anchors.left: parent.left
          anchors.leftMargin: Tk.padding.large
          anchors.verticalCenter: parent.verticalCenter
          text: Math.round((root.dev ? root.dev.percentage : 0) * 100) + "%"
          font.pointSize: Tk.headline.medium
          font.features: ({ "tnum": 1 })
          weight: Font.Medium
        }
        MText {
          anchors.left: perc.right
          anchors.right: parent.right
          anchors.margins: Tk.padding.large
          anchors.verticalCenter: parent.verticalCenter
          horizontalAlignment: Text.AlignRight
          elide: Text.ElideRight
          text: {
            const d = root.dev
            if (!d) return ""
            if (d.state === UPowerDeviceState.FullyCharged) return Tr.t("Fully charged")
            const left = root.charging ? d.timeToFull : d.timeToEmpty
            const head = root.charging ? Tr.t("Charging") : Tr.t("On battery")
            return left > 0 ? head + " · " + pw.fmt(left) : head
          }
          color: Colours.m3onSurface
        }
      }
      ControlHead { visible: ControlService.power.profiles; text: Tr.t("Power mode") }
      ControlSegments {
        visible: ControlService.power.profiles
        model: [{ id: "0", name: Tr.t("Saver"), icon: "energy_savings_leaf" }, { id: "1", name: Tr.t("Balanced"), icon: "balance" }]
          .concat(PowerProfiles.hasPerformanceProfile ? [{ id: "2", name: Tr.t("Faster"), icon: "rocket_launch" }] : [])
        current: PowerProfiles.profile === PowerProfile.PowerSaver ? "0" : PowerProfiles.profile === PowerProfile.Performance ? "2" : "1"
        onPicked: id => PowerProfiles.profile = id === "0" ? PowerProfile.PowerSaver : id === "2" ? PowerProfile.Performance : PowerProfile.Balanced
      }
      // Без службы профилей (ею бывает и tlp-pd) режим меняет только root — показываем, какой он сейчас
      ControlRow {
        visible: !ControlService.power.profiles && ControlService.power.mode !== ""
        icon: "speed"
        title: pw.modeName(ControlService.power.mode)
        subtitle: ControlService.power.tlp ? Tr.t("Power mode is managed by TLP") : Tr.t("Power mode is set by the system")
        pressable: false
      }
      ControlRow {
        icon: "coffee"
        title: Tr.t("Keep awake")
        subtitle: IdleService.enabled ? Tr.t("The screen won't turn off by itself") : Tr.t("Off")
        toggle: true
        checked: IdleService.enabled
        onClicked: IdleService.toggle()
      }
      ControlRow {
        icon: "power_settings_new"
        title: Tr.t("Session menu")
        subtitle: Tr.t("Lock, sleep, shut down")
        onClicked: { root.panel.close(); root.panel.host.openSession() }
      }
    }
  }

  // --------------------------------------------------------------- вид
  property Component look: Component {
    ControlPage {
      id: lk
      property string hoverName: ""
      // пока раздел открыт, следим, какие обои стоят
      onHoldRequested: on => { if (on) Wallpapers.holdCurrent(); else Wallpapers.releaseCurrent() }
      Title { text: Tr.t("Look", "ControlPages") }
      ControlSegments {
        disabled: ControlService.themePair === "" && !ControlService.dynamic || ControlService.busy === "dynamic"
        model: [{ id: "dark", name: Tr.t("Dark"), icon: "dark_mode" }, { id: "light", name: Tr.t("Light"), icon: "light_mode" }]
        current: ControlService.themeNow ? ControlService.themeNow.mode : Colours.light ? "light" : "dark"
        onPicked: id => { if (id !== current) ControlService.setMode(id) }
      }
      ControlRow {
        icon: "colorize"
        title: Tr.t("Colours from the wallpaper")
        subtitle: ControlService.failed === "dynamic" ? Tr.t("Didn't work: check it in a terminal") : Tr.t("Follow the picture or a frame of the video")
        warning: ControlService.failed === "dynamic"
        loading: ControlService.busy === "dynamic"
        toggle: true
        checked: ControlService.dynamic
        onClicked: ControlService.setDynamic(!ControlService.dynamic)
      }
      ControlSegments {
        visible: ControlService.dynamic
        disabled: ControlService.busy === "dynamic"
        model: [{ id: "wallpaper", name: Tr.t("Auto") }, { id: "soft", name: Tr.t("Soft", "ControlPages") }, { id: "vivid", name: Tr.t("Vivid") }, { id: "pure", name: Tr.t("Exact") }, { id: "mono", name: Tr.t("One tone") }, { id: "pywal", name: "Pywal" }]
        current: ControlService.dynScheme
        onPicked: id => ControlService.setDynScheme(id)
      }
      ControlSegments {
        visible: ControlService.dynamic
        disabled: ControlService.busy === "dynamic"
        model: [{ id: "bright", name: Tr.t("Main colour first") }, { id: "second", name: Tr.t("Second colour first") }]
        current: ControlService.dynLead
        onPicked: id => ControlService.setDynLead(id)
      }
      ControlSegments {
        visible: ControlService.dynamic
        disabled: ControlService.busy === "dynamic"
        model: [{ id: "dark", name: Tr.t("Neutral panels") }, { id: "colour", name: Tr.t("Panels in wallpaper colour") }]
        current: ControlService.dynPanels
        onPicked: id => ControlService.setDynPanels(id)
      }
      ControlHead { visible: ControlService.dynamic; text: Tr.t("Colours in code") }
      ControlSegments {
        visible: ControlService.dynamic
        disabled: ControlService.busy === "dynamic"
        model: [{ id: "classic", name: Tr.t("Original") }, { id: "accent", name: Tr.t("Accent") }, { id: "calm", name: Tr.t("Calm") }]
        current: ControlService.dynCode
        onPicked: id => ControlService.setDynCode(id)
      }
      ControlHead { text: Tr.t("Shell colours") }
      ControlSegments {
        model: [{ id: "one", name: Tr.t("One colour") }, { id: "theme", name: Tr.t("Theme colours") }, { id: "roles", name: Tr.t("By role") }]
        current: Config.get("shellColours")
        onPicked: id => Config.set("shellColours", id)
      }
      ControlHead { text: Tr.t("Variant", "ControlPages") }
      ControlSegments {
        model: [{ id: "classic", name: Tr.t("Classic", "ControlPages") }, { id: "glass", name: Tr.t("Glass", "ControlPages") }, { id: "notch", name: "Notch" }, { id: "zen", name: "Zen" }, { id: "slate", name: "Slate" }]
        current: ControlService.variant
        onPicked: id => ControlService.setVariant(id)
      }
      ControlHead {
        text: Tr.t("Theme") + " · " + (lk.hoverName || (ControlService.dynamic ? Tr.t("from the wallpaper") : ControlService.themeNow ? ControlService.themeNow.name : ControlService.theme))
      }
      Grid {
        id: grid
        readonly property int cell: Math.floor((width - columnSpacing * (columns - 1)) / columns)
        width: parent.width
        columns: 8
        columnSpacing: Tk.spacing.small
        rowSpacing: Tk.spacing.small
        Repeater {
          model: ScriptModel { values: ControlService.themes; objectProp: "id" }
          Rectangle {
            id: sw
            required property var modelData
            readonly property bool now: modelData.id === ControlService.theme
            property string navKey: modelData.id
            width: grid.cell
            height: grid.cell
            radius: now ? Tk.rounding.medium : Tk.pill(height)
            color: modelData.bg
            border.width: now ? 3 : 1
            border.color: now ? Colours.m3primary : Colours.m3outlineVariant
            Behavior on radius { Anim { type: "fastSpatial" } }
            // три главных цвета темы
            Rectangle { x: parent.width * 0.22; y: parent.height * 0.24; width: parent.width * 0.36; height: width; radius: width / 2; color: sw.modelData.a }
            Rectangle { x: parent.width * 0.52; y: parent.height * 0.32; width: parent.width * 0.26; height: width; radius: width / 2; color: sw.modelData.b }
            Rectangle { x: parent.width * 0.4; y: parent.height * 0.54; width: parent.width * 0.26; height: width; radius: width / 2; color: sw.modelData.c }
            StateLayer {
              id: ss
              readonly property bool hot: containsMouse || focused
              onHotChanged: { if (hot) lk.hoverName = sw.modelData.name; else if (lk.hoverName === sw.modelData.name) lk.hoverName = "" }
              onClicked: ControlService.setTheme(sw.modelData.id)
            }
          }
        }
      }
      ControlSlider {
        title: Tr.t("Panel size")
        icon: "format_size"
        // 0,6 … 1,4; меняется, когда отпустили: панель растёт вместе с ним
        live: false
        keyStep: 0.0625
        value: (Tk.uiScale - 0.6) / 0.8
        valueText: Math.round((0.6 + pos * 0.8) * 100) + "%"
        onMoved: v => { Config.set("appearance.scale.source", "custom"); Config.set("appearance.scale.ui", Math.round((0.6 + v * 0.8) * 20) / 20) }
      }
      // Живые обои: пауза и звук — только пока они стоят
      ControlHead { visible: WallLibrary.playing; text: Tr.t("Live wallpaper") }
      Column {
        visible: WallLibrary.playing
        width: parent.width
        spacing: Tk.spacing.extraSmall / 2
        Component.onCompleted: WallLibrary.refresh()
        ControlRow {
          last: false
          icon: WallLibrary.paused ? "pause" : "play_arrow"
          title: Tr.t("Motion")
          subtitle: WallLibrary.paused ? Tr.t("Paused") : Tr.t("Stops by itself under windows and in full screen")
          toggle: true
          checked: !WallLibrary.paused
          onClicked: WallLibrary.setPaused(!WallLibrary.paused)
        }
        ControlRow {
          first: false
          icon: WallLibrary.sound ? "volume_up" : "volume_off"
          title: Tr.t("Sound")
          subtitle: !WallLibrary.sound ? Tr.t("Off") : Tr.t("Quiet while something else plays")
          toggle: true
          checked: WallLibrary.sound
          onClicked: WallLibrary.setSound(!WallLibrary.sound)
        }
      }
      ControlSlider {
        visible: WallLibrary.playing && WallLibrary.sound
        title: Tr.t("Wallpaper volume")
        icon: "volume_up"
        live: false
        value: WallLibrary.volume
        valueText: Math.round(pos * 100) + "%"
        onMoved: v => WallLibrary.setVolume(v)
      }
      Buttons { page: "style"; action: Tr.t("Wallpaper"); actionIcon: "wallpaper"; onActed: { root.panel.close(); root.panel.host.openWallpapers() } }
    }
  }

  // Ряд внизу раздела: своё действие и страница настроек
  component Buttons: ButtonRow {
    id: br
    property string page
    property string action
    property string actionIcon
    property bool off
    signal acted()
    width: parent ? parent.width : 0
    height: implicitHeight
    spacing: Tk.spacing.small
    IconTextButton {
      visible: br.action !== ""
      fillWidth: true
      type: "tonal"
      shapeMorph: true
      disabled: br.off
      icon: br.actionIcon
      text: br.action
      onClicked: br.acted()
    }
    IconTextButton {
      fillWidth: true
      type: "tonal"
      shapeMorph: true
      icon: "settings"
      text: Tr.t("Settings")
      onClicked: root.panel.openSettings(br.page)
    }
  }
}
