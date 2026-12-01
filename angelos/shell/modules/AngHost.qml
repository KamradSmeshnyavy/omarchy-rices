import QtQuick
import Quickshell
import Quickshell.Io
import "../config"
import "../services"
import "y2k"
import "bar"
import "desktop"
import "sidebar"

// omarchy: адаптер-хост. У автора shell.qml — корень Quickshell и сам создаёт AngelHelper {}, HeavenRays {}…;
// у нас это один объект, который плагин kamradsmeshnyavy.widgets подгружает Loader'ом, пока активен райс angelos.
// IPC: omarchy-shell не нужен — `quickshell -p /usr/share/omarchy/shell ipc call angelos helper "status"`
// (обёртка — omarchy-angelos). helper() — его функция из modules/Ipc.qml дословно.
Scope {
    id: host

    // omarchy: реалм → тема Omarchy (обои, цвета терминалов и приложений): angelos-hell-<круг> / дневная тема.
    // Задержка — чтобы сначала отыграла его перебивка (CircleTransition, ScreenQuake).
    readonly property string realmKey: (Angel.demon ? "hell " + (Story.circle || "limbo") : "heaven")
    onRealmKeyChanged: realmSync.restart()
    Timer {
        id: realmSync
        interval: 2200
        onTriggered: if (!AngOverride.noHell)
            Quickshell.execDetached(["sh", "-c", 'exec omarchy-angelos sync "$@"', "sh"].concat(host.realmKey.split(" ")))
    }

    // omarchy: Super+M у райса — его «Пуск» (kamradsmeshnyavy.widgets зовёт toggleStart). Его окна настроек нет в
    // порте: всё, что открывает его Settings (Shell.settingsOpen), уходит в панель настроек Omarchy (Super+Alt+I).
    function toggleSidebar() {
        if (Sidebar.enabled)
            Sidebar.toggle()
    }
    function toggleStart() {
        Shell.toggleStart(Shell.focusedScreen ? Shell.focusedScreen.name : "")
    }
    // omarchy: его «Пуск» и меню зовут части его оболочки, которых в порте нет (его лаунчер, окно настроек, свой
    // экран блокировки, меню сеанса) — здесь они уходят в Omarchy.
    function run(cmd) {
        Quickshell.execDetached(["sh", "-c", cmd])
    }
    Connections {
        target: Shell
        // его окно настроек → страница обоев — пикер обоев, обновление — omarchy-update, остальное — панель настроек
        function onSettingsOpenChanged() {
            if (!Shell.settingsOpen)
                return
            const page = String(Shell.settingsPage || "")
            Shell.settingsOpen = false
            if (page.indexOf("wallpaper") === 0)
                host.run("omarchy-theme-bg-switcher")
            else if (page.indexOf("update") === 0)
                host.run("omarchy-launch-floating-terminal-with-presentation omarchy-update")
            else
                host.run("omarchy-shell widgets openPrefsPage home")
        }
        // «Программы…» — лаунчер Omarchy (скин angelos — тот же «Пуск»)
        function onLauncherOpenChanged() {
            if (!Shell.launcherOpen)
                return
            Shell.launcherOpen = false
            host.run("omarchy-apps")
        }
        // «Заблокировать» — экран блокировки Omarchy (дизайн angelos — его же NgoLock)
        function onLockedChanged() {
            if (!Shell.locked)
                return
            Shell.locked = false
            host.run("omarchy-system-lock")
        }
        // выход / перезагрузка / выключение: у него диалог подтверждения — у нас меню выключения
        function onSessionConfirmChanged() {
            if (!Shell.sessionConfirm)
                return
            Shell.sessionConfirm = ""
            host.run("omarchy-shell widgets openPower")
        }
        function onSessionOpenChanged() {
            if (!Shell.sessionOpen)
                return
            Shell.sessionOpen = false
            host.run("omarchy-shell widgets openPower")
        }
    }
    // «Светлая / Тёмная тема» в его «Пуске» меняет Config.appearance.mode — у нас это смена темы Omarchy
    // (angelos-angel ↔ angelos-overdose); обратно режим ставит FileView ниже, по angelos.json новой темы
    property string themeMode: ""
    Connections {
        target: Config.appearance
        function onModeChanged() {
            if (!Config.ready || !host.themeMode || Config.appearance.mode === host.themeMode || Angel.demon)
                return
            host.run("omarchy-angelos daynight " + (Config.appearance.mode === "light" ? "light" : "dark"))
        }
    }

    // omarchy: день / ночь его оболочки — по теме Omarchy (angelos.json темы райса: mode light | dark);
    // днём — его «бумага» (dayLook scheme), как в тёмной теме — его ночь
    // omarchy-theme-set заменяет папку текущей темы целиком — слежка за файлом теряется; поколение темы — надёжный знак
    FileView {
        path: Quickshell.env("HOME") + "/.local/state/omarchy/current/theme.generation"
        watchChanges: true
        printErrors: false
        onFileChanged: {
            reload()
            themeTokens.reload()
        }
    }
    FileView {
        id: themeTokens
        path: Quickshell.env("HOME") + "/.local/state/omarchy/current/theme/angelos.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                host.tokens = JSON.parse(text())
            } catch (e) {
                host.tokens = null
            }
            host.applyTokens()
        }
    }
    // токены темы Omarchy (angelos.json) → его оболочка. Применяются, когда есть и токены, и его настройки
    // (Config.ready приходит позже чтения файла при старте — тогда применение повторяется по onReadyChanged)
    property var tokens: null
    Connections {
        target: Config
        function onReadyChanged() {
            host.applyTokens()
        }
    }
    // поверх Story: демоница могла прийти из сохранения уже после применения
    Connections {
        target: Angel
        function onDemonChanged() {
            if (AngOverride.noHell && Angel.demon)
                Qt.callLater(Angel.leaveNow)
        }
    }
    function applyTokens() {
        const t = host.tokens
        if (!t || !t.mode)
            return
        // пара маскотов: её персонаж, её реплики, без рая и ада (только у его ангела) — это до Config.ready тоже
        const pl = t.pairLook || null
        AngOverride.accent = t.realm !== "hell" && t.palette && t.palette.accent ? t.palette.accent : ""
        AngOverride.lightRig = pl ? pl.lightRig : ""
        AngOverride.darkRig = pl ? pl.darkRig || "" : ""
        AngOverride.hellLook = pl ? pl.hellLook || null : null
        AngOverride.lines = pl && pl.lines ? pl.lines : null
        AngOverride.noHell = !!(pl && pl.noHell)
        if (!Config.ready)
            return
        // сначала — режим темы: иначе смена режима ниже выглядела бы как его «Светлая / Тёмная тема»
        host.themeMode = t.mode
        // тема пары, а правит демоница: ангела назад тихо, без шоу и без смены темы
        if (AngOverride.noHell && Angel.demon)
            Angel.leaveNow()
        if (Config.appearance.mode !== t.mode)
            Config.appearance.mode = t.mode
        if (Config.appearance.dayLook !== "scheme")
            Config.appearance.dayLook = "scheme"
    }

    AngelHelper {}
    HeavenRays {}
    ScreenQuake {}
    HellFxOverlay {}
    CircleTransition {}
    // его загрузка «Вставьте диск 1…» — раз за вход ($XDG_RUNTIME_DIR/angelos-booted), Y2K → boot у него в настройках
    BootScreen {}
    StartOverlay {}
    // его живые обои — под .exe-окнами (объявлены раньше AngDesk: окна одного слоя ложатся по порядку)
    AngLive {}
    AngDesk {}
    // его sidebar.exe (вид panel: переключатели, музыка и звук, система) — Super+M у райса
    SidebarHost {}

    IpcHandler {
        target: "angelos"

        function helper(line: string): string {
            const cmd = String(line).trim().split(/\s+/)[0];
            const arg = String(line).trim().slice(cmd.length).trim();
            const debug = true; // omarchy: отладочные команды открыты (у автора — только ANGELOS_DEV / владелец)
            if (cmd === "angel")
                return Angel.ownerAngel() ? "ok" : !Owner.enabled ? "owner only" : Angel.demon ? "not now" : "she is an angel already";
            if (cmd === "summon")
                return Angel.summon();
            if (cmd === "happiness")
                return Happiness.invite() ? "ok" : "Angel is busy or unavailable";
            // heaven ↔ hell at once, once the angel has come back three times (or for the owner)
            if (cmd === "portal")
                return Angel.portal() ? "ok" : Angel.transition ? "busy" : "closed: " + Angel.returns + "/" + Angel.returnsNeeded + " returns";
            if (cmd === "tip")
                Angel.tip();
            else if (cmd === "joke")
                Angel.joke();
            else if (cmd === "hint")
                Angel.hint();
            else if (cmd === "ask")
                Angel.answer(arg);
            else if (cmd === "plea")
                Angel.plea();
            // the demon of a circle: a word, a gift her sin loves, staying (Story → closeness)
            else if (cmd === "talk" || cmd === "gift" || cmd === "stay")
                Angel.demonDo(cmd);
            else if (cmd === "menu")
                Angel.openMenu(arg || "main");
            else if (debug && cmd === "prank")
                return Angel.prank() ? "ok" : "not now";
            else if (debug && cmd === "ascend")
                Angel.getOut("stars");
            // the angel goes to hell only by being thrown down (AngelHelper); dev: pretend
            else if (debug && cmd === "hell")
                Angel.toHell();
            else if (debug && cmd === "throw")
                Angel.released(true, -40, 30);
            // dev: a real drag on her by dx, dy pixels over ms (TestEvent): "drag 0 90 300"
            else if (Shell.dev && cmd === "drag") {
                const a = arg.split(/\s+/).map(Number);
                Angel.devDrag(a[0] || 0, a[1] || 0, a[2] || 300);
            }
            // dev: the pointer swung to and fro over her head N times, no button (TestEvent): "pet 8"
            else if (Shell.dev && cmd === "pet")
                Angel.devPet(Number(arg) || 6);
            else if (debug && cmd === "fx")
                Angel.effect();
            else if (debug && cmd === "hellwall")
                return Angel.newHell() ? "ok" : "not now (angel, off, or your own picture)";
            // the widgets burn over to the other side and back: "realm [hell|heaven]"
            else if (debug && cmd === "realm")
                return "burning to " + DesktopWidgets.burnPreview(arg);
            else if (cmd !== "status")
                return "summon | happiness | portal | tip | joke | hint | ask <text> | plea | talk | gift | stay | menu [main|ask] | status" + (Owner.enabled ? " | angel" : "");
            return JSON.stringify({
                "character": Story.player.character,
                "shown": Angel.shown,
                "screen": Angel.screenName,
                "transition": Angel.transition,
                "realm": Theme.realm + (DesktopWidgets.burning ? " → " + DesktopWidgets.burnTo : ""),
                "cursor": Cursors.active,
                "circle": Story.circle,
                "returns": Angel.returns + "/" + Angel.returnsNeeded + (Angel.portalOpen ? " (portal open)" : ""),
                "pranks": (Story.player.pranks || []).map(p => p.id + (p.undone ? " (undone)" : "")),
                "text": Angel.talking ? Angel.text : ""
            });
        }

        // отладка: почему ангела не видно (Angel.shown у автора)
        function debug(): string {
            return JSON.stringify({
                "ready": Config.ready,
                "helper": Config.y2k.helper,
                "storyEnabled": Story.enabled,
                "limbo": Story.limbo,
                "now": Angel.now,
                "hiddenUntil": Angel.hiddenUntil,
                "awayUntil": Angel.awayUntil,
                "screen": Angel.screen ? Angel.screen.name : null,
                "shown": Angel.shown,
                "mode": Config.appearance.mode,
                "realm": Theme.realm
            })
        }
        // проверка кнопок его «Пуска» без мыши: то же, что делают его пункты (StartMenuBody.entries)
        function poke(what: string): string {
            switch (what) {
            case "apps": Shell.launcherOpen = true; break
            case "terminal": Shell.terminal(); break
            case "files": Shell.exec([Config.system.fileManager || "xdg-open", Config.home]); break
            case "wallpaper": Shell.openSettings("wallpaper"); break
            case "settings": Shell.openSettings(); break
            case "plugins": Shell.openSettings("plugins"); break
            case "updates": Shell.openSettings("updates"); break
            case "theme": Config.appearance.mode = Theme.night ? "light" : "dark"; break
            case "logout": Shell.sessionAction("logout"); break
            default: return "apps|terminal|files|wallpaper|settings|plugins|updates|theme|logout"
            }
            return "ok"
        }
        function sidebar(): void {
            host.toggleSidebar()
        }
        function start(): void {
            host.toggleStart()
        }
        function realm(): string {
            return Theme.realm
        }
    }
}
