import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../../components"
import "../../services"

// omarchy: адаптер. Расширенные настройки сети из виджета Omarchy (plugins/panels/network) в его Wi-Fi, его же
// деталями (KeycapButton, Segmented): QR для подключения (omarchy.wifiqr), тест скорости (omarchy.speedtest),
// диапазон Wi-Fi (omarchy-network-band: авто / 2.4 / 5 / 6 ГГц) и DNS (omarchy-dns: DHCP / Cloudflare / Google /
// свой — в терминале). Под переключателем Wi-Fi; данные обновляются при каждом открытии.
ColumnLayout {
    id: extras
    Layout.fillWidth: true
    spacing: Theme.spSm

    required property var panel
    readonly property var net: panel.activeNetwork
    readonly property bool online: panel.wifiEnabled && !!net

    // диапазон
    property string bandCurrent: ""
    property string bandSelected: "auto"
    property var bandAvailable: []
    property string pendingBand: ""
    // DNS
    property string dns: ""
    property string pendingDns: ""

    function refresh() {
        bandProc.running = true;
        dnsProc.running = true;
    }
    Connections {
        target: AppState
        function onWifiOpenChanged() { if (AppState.wifiOpen) extras.refresh(); }
    }
    Component.onCompleted: refresh()

    function summon(id, payload) {
        panel.closeApplet();
        Quickshell.execDetached(["omarchy-shell", "shell", "summon", id, JSON.stringify(payload || {})]);
    }

    Process {
        id: bandProc
        command: ["omarchy-network-band"]
        stdout: StdioCollector {
            onStreamFinished: {
                var cur = "", sel = "auto", av = [];
                text.split("\n").forEach(function(l) {
                    var p = l.split("\t");
                    if (p[0] === "band") cur = (p[1] || "").trim();
                    else if (p[0] === "selected") sel = (p[1] || "auto").trim();
                    else if (p[0] === "available") av = (p[1] || "").trim().split(/[ ,]+/).filter(function(x) { return x; });
                });
                extras.bandCurrent = cur;
                extras.bandSelected = sel;
                extras.bandAvailable = av;
            }
        }
    }
    Process {
        id: bandSet
        onExited: { extras.pendingBand = ""; extras.refresh(); }
    }
    Process {
        id: dnsProc
        command: ["omarchy-dns"]
        stdout: StdioCollector { onStreamFinished: extras.dns = text.trim() || "DHCP" }
    }
    Process {
        id: dnsSet
        onExited: (code) => { if (code === 0) extras.dns = extras.pendingDns; extras.pendingDns = ""; }
    }

    // QR и тест скорости
    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spSm
        KeycapButton {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            height: 32
            radius: Theme.rCard
            shadowOffset: 2
            icon: "󰐲"
            text: "Share QR"
            iconSize: 13
            textSize: Theme.fsBody
            color: Theme.base
            hoverColor: Theme.lavender
            opacity: extras.online ? 1 : 0.45
            onClicked: if (extras.online) extras.summon("omarchy.wifiqr", { ssid: extras.net.ssid })
        }
        KeycapButton {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            height: 32
            radius: Theme.rCard
            shadowOffset: 2
            icon: "󰓅"
            text: "Speed test"
            iconSize: 13
            textSize: Theme.fsBody
            color: Theme.base
            hoverColor: Theme.yellow
            opacity: extras.online ? 1 : 0.45
            onClicked: if (extras.online) extras.summon("omarchy.speedtest", { connection: extras.net.ssid })
        }
    }

    // диапазон
    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spMd
        visible: extras.online && (extras.bandAvailable.length > 1 || extras.bandSelected !== "auto")
        Text {
            text: "BAND" + (extras.bandCurrent ? " · " + extras.bandCurrent + " GHz" : "")
            font.family: Theme.fontBold; font.weight: Font.Bold; font.pixelSize: Theme.fsCaption
            color: Theme.ink; opacity: 0.55
            Layout.preferredWidth: 92
        }
        Segmented {
            Layout.fillWidth: true
            accent: Theme.peach
            value: extras.pendingBand || extras.bandSelected
            options: [{ label: "Auto", value: "auto" }].concat(extras.bandAvailable.map(function(b) { return { label: b + " GHz", value: b }; }))
            onPicked: (v) => {
                if (bandSet.running || v === extras.bandSelected) return;
                extras.pendingBand = v;
                bandSet.command = ["omarchy-network-band", v];
                bandSet.running = true;
            }
        }
    }

    // DNS
    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spMd
        Text {
            text: "DNS"
            font.family: Theme.fontBold; font.weight: Font.Bold; font.pixelSize: Theme.fsCaption
            color: Theme.ink; opacity: 0.55
            Layout.preferredWidth: 92
        }
        Segmented {
            Layout.fillWidth: true
            accent: Theme.mint
            value: extras.pendingDns || extras.dns
            options: [{ label: "DHCP", value: "DHCP" }, { label: "Cloudflare", value: "Cloudflare" },
                      { label: "Google", value: "Google" }, { label: "Custom", value: "Custom" }]
            onPicked: (v) => {
                if (dnsSet.running) return;
                if (v === "Custom") {
                    extras.panel.closeApplet();
                    Quickshell.execDetached(["omarchy-launch-floating-terminal-with-presentation", "omarchy-dns Custom"]);
                    return;
                }
                extras.pendingDns = v;
                dnsSet.command = ["omarchy-dns", v];
                dnsSet.running = true;
            }
        }
    }
}
