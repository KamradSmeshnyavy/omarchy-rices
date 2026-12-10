import QtQuick
import Quickshell
import Quickshell.Io
import "../../services"

// omarchy: адаптер. Его экран блокировки (applets/Lockscreen.qml + lock/LockView.qml) для kamradsmeshnyavy.lock
// (дизайн Bruteon.qml грузит этот файл): `ctl` — его контроллер почти дословно (часы, приветствие, погода, Wi-Fi,
// батарея, Caps Lock, питание с подтверждением), но без его WlSessionLock и PamContext — замок и проверка пароля
// стоковые Omarchy: submitRequested(пароль) → host, ответ — authenticating / failureMessage от host.
Item {
    id: root

    // от дизайна (DesignBase)
    property bool authenticating: false
    property string failureMessage: ""
    property int failedAttempts: 0
    property bool preview: false
    signal submitRequested(string password)
    signal typed(string text)

    function grab() { view.grab() }

    QtObject {
        id: ctl

        signal authFailedTriggered()   // LockView трясёт карточку
        property string buffer: ""
        property string failText: ""
        property bool authFailed: false
        property bool verifying: false
        property bool accepted: false
        property bool showPassword: false
        property bool surfaceReady: false
        property bool unlocking: false
        property string armed: ""
        property real wallTimestamp: Date.now()
        readonly property string userName: (Quickshell.env("USER") || "user").toLowerCase()

        // Clock
        property date now: new Date()
        readonly property string hh: {
            var h = now.getHours();
            if (!Settings.clock24) h = h % 12 || 12;
            return (h < 10 ? "0" : "") + h;
        }
        readonly property string mm: Qt.formatDateTime(now, "mm")
        readonly property string ampm: now.getHours() >= 12 ? "PM" : "AM"
        readonly property string dayName: Qt.formatDateTime(now, "dddd")
        readonly property string dateText: Qt.formatDateTime(now, "d MMMM")
        readonly property string greeting: {
            var h = now.getHours();
            if (h < 5) return "Good night";
            if (h < 12) return "Good morning";
            if (h < 17) return "Good afternoon";
            if (h < 21) return "Good evening";
            return "Good night";
        }

        // Weather
        readonly property var weather: weatherAdapter.current_condition && weatherAdapter.current_condition.length > 0 ? weatherAdapter.current_condition[0] : null
        readonly property string weatherText: weather ? Settings.temp(weather.temp_C, weather.temp_F) + " " + weather.weatherDesc[0].value.trim() : ""
        readonly property string weatherIcon: {
            var d = weather ? weather.weatherDesc[0].value.toLowerCase() : "";
            if (d.includes("thunder") || d.includes("storm")) return "󰙾";
            if (d.includes("rain") || d.includes("drizzle")) return "󰖖";
            if (d.includes("snow")) return "󰼶";
            if (d.includes("fog") || d.includes("mist")) return "󰖑";
            var night = now.getHours() >= 18 || now.getHours() < 6;
            if (d.includes("partly")) return night ? "󰼱" : "󰖕";
            if (d.includes("cloud") || d.includes("overcast")) return "󰖐";
            return night ? "󰖔" : "󰖙";
        }

        // Status
        property string wifiName: ""
        property int battery: -1
        property bool charging: false
        property bool capsOn: false
        readonly property string batteryIcon: {
            if (charging) return "󰂄";
            var icons = ["󰂎", "󰁺", "󰁻", "󰁼", "󰁽", "󰁾", "󰁿", "󰂀", "󰂁", "󰂂", "󰁹"];
            return icons[Math.max(0, Math.min(10, Math.round(battery / 10)))];
        }

        function checkCaps() { capsDelay.restart(); }

        function power(action) {
            if (action !== "suspend" && armed !== action) {
                armed = action;
                disarm.restart();
                return;
            }
            armed = "";
            if (!root.preview) Quickshell.execDetached(["systemctl", action]);
        }

        function type(text) {
            if (verifying || accepted) return;
            buffer = text;
            if (text !== "") authFailed = false;
            root.typed(text);
        }

        function submit() {
            if (verifying || accepted || buffer === "") return;
            authFailed = false;
            verifying = true;
            root.submitRequested(buffer);
        }

        function fail(reason) {
            verifying = false;
            buffer = "";
            failText = reason;
            authFailed = true;
            authFailedTriggered();
        }
    }

    // ответ проверки пароля Omarchy: проверка кончилась, а сообщение об ошибке есть — неудача
    onAuthenticatingChanged: if (!authenticating && ctl.verifying) {
        if (failureMessage !== "") ctl.fail(failureMessage);
        else ctl.accepted = true;
    }
    onFailedAttemptsChanged: if (ctl.verifying) ctl.fail(failureMessage || "Wrong password, try again")

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: ctl.now = new Date()
    }

    FileView {
        path: Quickshell.env("HOME") + "/.cache/omarchy-bruteon-weather.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        JsonAdapter {
            id: weatherAdapter
            property var current_condition: null
        }
    }

    Process {
        id: statusProc
        command: ["sh", "-c", "for b in /sys/class/power_supply/BAT*; do [ -r $b/capacity ] && { echo \"bat $(cat $b/capacity) $(cat $b/status)\"; break; }; done; echo \"net $(nmcli -t -f TYPE,NAME connection show --active 2>/dev/null | sed -n 's/^802-11-wireless://p' | head -n1)\""]
        stdout: SplitParser {
            onRead: (line) => {
                if (line.startsWith("bat ")) {
                    var p = line.split(" ");
                    ctl.battery = parseInt(p[1]);
                    ctl.charging = p[2] === "Charging";
                } else if (line.startsWith("net ")) {
                    ctl.wifiName = line.slice(4).replace(/\\:/g, ":").trim();
                }
            }
        }
    }
    Timer {
        interval: 10000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: statusProc.running = true
    }

    Process {
        id: capsProc
        command: ["sh", "-c", "cat /sys/class/leds/*::capslock/brightness 2>/dev/null"]
        stdout: StdioCollector { onStreamFinished: ctl.capsOn = /[1-9]/.test(text) }
    }
    Timer { id: capsDelay; interval: 120; onTriggered: capsProc.running = true }
    Timer { id: disarm; interval: 3000; onTriggered: ctl.armed = "" }

    Timer {
        interval: 60
        running: true
        onTriggered: { ctl.surfaceReady = true; ctl.checkCaps(); view.grab(); }
    }

    LockView {
        id: view
        anchors.fill: parent
        ctl: ctl
    }
}
