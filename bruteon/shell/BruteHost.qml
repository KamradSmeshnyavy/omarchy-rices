import QtQuick
import Quickshell
import Quickshell.Io
import "./applets"
import "./bar"
import "./services"

// omarchy: адаптер. Хост оболочки Bruteon (Darkkal44/Bruteon, GPL-3.0) внутри kamradsmeshnyavy.widgets — грузится,
// пока стиль райса bruteon, из ~/.local/share/omarchy-bruteon/shell (один путь на все плагины: его синглтоны
// AppState / Theme / Settings общие). Его апплеты — как есть (его shell.qml), флаги открытия — его AppState.
// Его бар — целиком (bar/Bar.qml: острова, «динамический остров» и микшер разворачиваются вниз из окна бара);
// kamradsmeshnyavy.bar при райсе bruteon сам уходит за край. Нет здесь: блокировка (kamradsmeshnyavy.lock),
// уведомления (свой сервер — у Omarchy он уже есть).
//
// IPC bruteon: toggle | open | close <имя> — dashboard settings wifi bluetooth power tasks clipboard search
// wallpaper clock nowplaying switcher notifications
Scope {
    id: host

    readonly property var flags: ({
        "dashboard": "dashboardOpen", "settings": "settingsOpen", "wifi": "wifiOpen", "bluetooth": "bluetoothOpen",
        "power": "powerOpen", "tasks": "tasksOpen", "clipboard": "clipboardOpen", "search": "searchOpen",
        "wallpaper": "wallpaperOpen", "clock": "clockOpen", "nowplaying": "nowPlayingOpen", "switcher": "switcherOpen",
        "notifications": "notificationsOpen"
    })

    function toggle(name) {
        var f = flags[name];
        if (!f) return false;
        // его shell.qml: повторное нажатие переключателя окон — следующее окно
        if (name === "switcher" && AppState.switcherOpen) { switcherApplet.cycleNext(); return true; }
        AppState[f] = !AppState[f];
        return true;
    }
    function open(name) { var f = flags[name]; if (f) AppState[f] = true; return !!f; }
    function close(name) { var f = flags[name]; if (f) AppState[f] = false; return !!f; }

    IpcHandler {
        target: "bruteon"
        function toggle(name: string): void { host.toggle(name) }
        function open(name: string): void { host.open(name) }
        function close(name: string): void { host.close(name) }
        function state(): string {
            var o = {};
            for (var k in host.flags) o[k] = AppState[host.flags[k]];
            return JSON.stringify({ dark: Theme.dark, themeMode: Settings.themeMode, open: o });
        }
    }

    // режим — из темы Omarchy (bruteon.json); его «Светлая / Тёмная» в настройках следует за ней, «Авто» не трогаем
    Connections {
        target: Theme
        function onDarkChanged() {
            if (Settings.themeMode !== 2 && (Settings.themeMode === 1) !== Theme.dark)
                Settings.themeMode = Theme.dark ? 1 : 0;
        }
    }

    // уведомления — Omarchy: его колокольчик показывает её историю, его «Не беспокоить» (AppState.dnd) — её режим
    property bool dndSynced: false
    Process {
        id: dndProbe
        command: ["omarchy-shell", "notifications", "dndState"]
        stdout: StdioCollector {
            onStreamFinished: { host.dndSynced = false; AppState.dnd = text.trim() === "on"; host.dndSynced = true; }
        }
    }
    // после чтения его state.json (там свой dnd) — иначе тот перебьёт режим Omarchy
    Timer { interval: 1500; running: true; onTriggered: dndProbe.running = true }
    Connections {
        target: AppState
        function onDndChanged() {
            if (host.dndSynced)
                Quickshell.execDetached(["omarchy-shell", "notifications", "setDnd", AppState.dnd ? "on" : "off"]);
        }
        function onNotificationsOpenChanged() {
            if (!AppState.notificationsOpen) return;
            AppState.notificationsOpen = false;
            Quickshell.execDetached(["omarchy-shell", "notifications", "showHistory"]);
        }
    }

    // его бар и апплеты (shell.qml), кроме Lockscreen и Notifications
    Bar {}
    Bluetooth {}
    Wifi {}
    Powermenu {}
    Tasks {}
    Search {}
    Clipboard {}
    WallpaperSwitcher {}
    Dashboard {}
    ExpandedClock {}
    WindowSwitcher { id: switcherApplet }
    NowPlaying {}
    SettingsPanel {}
}
