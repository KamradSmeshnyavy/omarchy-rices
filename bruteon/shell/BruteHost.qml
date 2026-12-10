import QtQuick
import Quickshell
import Quickshell.Io
import "./applets"
import "./services"

// omarchy: адаптер. Хост оболочки Bruteon (Darkkal44/Bruteon, GPL-3.0) внутри kamradsmeshnyavy.widgets — грузится,
// пока стиль райса bruteon, из ~/.local/share/omarchy-bruteon/shell (один путь на все плагины: его синглтоны
// AppState / Theme / Settings общие). Его апплеты — как есть (его shell.qml), флаги открытия — его AppState.
// Нет здесь: бар (модули kamradsmeshnyavy.bar), блокировка (kamradsmeshnyavy.lock), уведомления (свой сервер —
// у Omarchy он уже есть).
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

    // его апплеты (shell.qml), кроме Lockscreen и Notifications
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
