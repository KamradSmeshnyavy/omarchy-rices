pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// omarchy: адаптер. У автора services/Niri.qml говорит с niri по его сокету; здесь тот же интерфейс (те же
// свойства, сигналы и форма данных — workspaces {id, idx, name, output, is_active, is_focused}, windows {id,
// title, app_id, workspace_id, is_focused, is_floating, layout.pos_in_scrolling_layout}) поверх Hyprland:
// данные — hyprctl -j, обновление — по событиям сокета (Hyprland.rawEvent), действия — hyprctl dispatch.
// Чего у Hyprland нет (desk 0, родное сворачивание niri-форка, обзор niri) — выключено флагами.
Singleton {
    id: root

    readonly property bool available: true
    property var workspaces: []
    property var allWorkspaces: []
    readonly property string hiddenPrefix: "special:"
    function isHidden(ws) {
        return !!ws && (ws.id < 0 || String(ws.name || "").startsWith("special:"))
    }
    readonly property string castTitle: "angelOS · ангел для OBS"
    property int castWindowId: -1
    property int castWindowWs: -1
    readonly property string plateTitle: "angelOS · Privacy для OBS"
    property int plateWindowId: -1
    property int plateWindowWs: -1
    property var windows: []
    property var taskWindows: []
    property var casts: []
    property bool nativeMinimize: false
    property bool minimizeProbed: true
    property bool windowOpacity: false
    property bool moveWithPointer: false
    property bool deskZero: false
    function zeroDesk(output) {
        return null
    }
    signal deskZeroTaken(string output)
    function shiftDeskKeys(map, output) {
        return map
    }
    property int focusedWindowId: -1
    property int titleTick: 0
    function titleOf(w) {
        titleTick
        return w ? w.title || "" : ""
    }
    property var keyboardLayouts: []
    property int currentLayout: 0
    property bool overviewOpen: false
    property bool ready: false
    readonly property string focusedOutput: {
        const ws = allWorkspaces.find(w => w.is_focused)
        return ws ? ws.output : ""
    }
    readonly property var focusedWindow: windows.find(w => w.id === focusedWindowId) || null
    readonly property string layoutName: keyboardLayouts[currentLayout] || ""
    readonly property string layoutShort: shortLayout(layoutName)

    signal workspaceActivated(var ws, bool focused)
    signal hiddenActivated(var ws, var from)
    signal restoreRequested(int id)
    signal minimizeRequested(int id, string output, var rect, string snapshot)
    signal windowMenuRequested(int id, string output, var pos, bool green)
    signal windowSnapped(int id, string output, string zone, var area)
    signal windowDraggedNearTop(int id, string output, var pos, bool dropped)
    signal desksThrown(var hits)
    signal layoutSwitched(string name)
    signal configLoaded(bool failed)
    signal windowClosed(int id)
    signal windowOpened(int id)

    function shortLayout(name) {
        if (!name)
            return ""
        const map = {
            "English (US)": "EN",
            "Russian": "RU",
            "Ukrainian": "UA",
            "German": "DE",
            "French": "FR",
            "Japanese": "JP",
            "Belarusian": "BY",
            "Kazakh": "KZ"
        }
        if (map[name])
            return map[name]
        const m = name.match(/\(([A-Z]{2})\)/)
        return m ? m[1] : name.slice(0, 2).toUpperCase()
    }
    function workspacesOn(output) {
        return workspaces.filter(w => w.output === output)
    }
    function activeWorkspace(output) {
        return workspaces.find(w => w.output === output && w.is_active) || null
    }
    function windowsOn(wsId) {
        return windows.filter(w => w.workspace_id === wsId)
    }
    function workspaceById(id) {
        return allWorkspaces.find(w => w.id === id) || null
    }
    function sortedWindows(list) {
        return list.slice().sort((a, b) => {
            const wa = workspaceById(a.workspace_id), wb = workspaceById(b.workspace_id)
            const oa = wa ? wa.output + ":" + ("00" + wa.idx).slice(-3) : "~"
            const ob = wb ? wb.output + ":" + ("00" + wb.idx).slice(-3) : "~"
            if (oa !== ob)
                return oa < ob ? -1 : 1
            const pa = a.layout.pos_in_scrolling_layout, pb = b.layout.pos_in_scrolling_layout
            return pa[0] - pb[0] || pa[1] - pb[1] || a.id - b.id
        })
    }

    // ---- действия: имена действий niri → dispatch Hyprland (Lua-конфиг: `dispatch X` = hl.dispatch(X)) ----
    function _addr(id) {
        const w = windows.find(x => x.id === id)
        return w ? "address:" + w.address : ""
    }
    function _q(s) {
        return "'" + String(s).replace(/\\/g, "\\\\").replace(/'/g, "\\'") + "'"
    }
    function dispatch(lua) {
        Hyprland.dispatch(lua)
    }
    function _win(id) {
        const a = _addr(id)
        return a ? ", window = " + _q(a) : ""
    }
    function action(name, args) {
        args = args || {}
        const ws = args.reference ? (args.reference.Id !== undefined ? args.reference.Id : args.reference.Index) : undefined
        switch (name) {
        case "FocusWorkspace":
            return dispatch("hl.dsp.focus({ workspace = " + _q(ws) + " })")
        case "FocusWorkspaceDown":
            return dispatch("hl.dsp.focus({ workspace = 'm+1' })")
        case "FocusWorkspaceUp":
            return dispatch("hl.dsp.focus({ workspace = 'm-1' })")
        case "FocusWindow":
            return _addr(args.id) && dispatch("hl.dsp.focus({ window = " + _q(_addr(args.id)) + " })")
        case "CloseWindow":
            return _addr(args.id) && dispatch("hl.dsp.window.close({ window = " + _q(_addr(args.id)) + " })")
        case "FullscreenWindow":
            return dispatch("hl.dsp.window.fullscreen({ action = 'toggle'" + _win(args.id) + " })")
        case "MaximizeWindowToEdges":
            return dispatch("hl.dsp.window.fullscreen({ mode = 'maximized', action = 'toggle'" + _win(args.id) + " })")
        case "ToggleWindowFloating":
            return dispatch("hl.dsp.window.float({ action = 'toggle'" + _win(args.id) + " })")
        case "MoveWindowToWorkspace":
            return dispatch("hl.dsp.window.move({ workspace = " + _q(ws) + ", follow = false" + _win(args.window_id) + " })")
        case "MoveWindowToMonitor":
            return dispatch("hl.dsp.window.move({ monitor = " + _q(args.output) + _win(args.id) + " })")
        case "SwitchLayout":
            return Quickshell.execDetached(["hyprctl", "switchxkblayout", "all", args.layout === "Prev" ? "prev" : "next"])
        case "Quit":
            return Quickshell.execDetached(["omarchy-system-logout"])
        case "PowerOffMonitors":
            return Quickshell.execDetached(["hyprctl", "dispatch", "hl.dsp.dpms({ action = 'off' })"])
        case "ToggleOverview":
            return Quickshell.execDetached(["omarchy-shell", "widgets", "overview"])
        default:
            console.log("angelos/Niri: нет аналога действия " + name)
        }
    }
    function openSpareDesk(output, windowId) {
        dispatch("hl.dsp.focus({ workspace = 'emptynm' })")
    }
    function focusWorkspace(id) {
        action("FocusWorkspace", {
            "reference": {
                "Id": id
            }
        })
    }
    function focusWindow(id) {
        action("FocusWindow", {
            "id": id
        })
    }
    function closeWindow(id) {
        action("CloseWindow", {
            "id": id
        })
    }
    function fullscreenWindow(id) {
        action("FullscreenWindow", {
            "id": id
        })
    }
    function maximizeWindow(id) {
        action("MaximizeWindowToEdges", {
            "id": id
        })
    }
    function toggleFloating(id) {
        action("ToggleWindowFloating", {
            "id": id
        })
    }
    function moveWindowToWorkspace(id, wsIdx) {
        action("MoveWindowToWorkspace", {
            "window_id": id,
            "reference": {
                "Index": wsIdx
            }
        })
    }
    function moveWindowToMonitor(id, output) {
        action("MoveWindowToMonitor", {
            "id": id,
            "output": output
        })
    }
    function switchLayout(next) {
        action("SwitchLayout", {
            "layout": next === false ? "Prev" : "Next"
        })
    }
    function quit() {
        action("Quit")
    }
    function powerOffMonitors() {
        action("PowerOffMonitors")
    }
    function toggleOverview() {
        action("ToggleOverview")
    }

    // указатель: {output, x, y} в координатах монитора
    property bool pointerKnown: true
    property bool pointerSeen: true
    property var _pointerCbs: []
    function pointer(cb) {
        _pointerCbs.push(cb)
        if (!cursorProc.running)
            cursorProc.running = true
    }
    // у niri это сырой IPC; запросов, кроме PointerPosition, перенесённый код не шлёт
    function request(obj, cb, quiet) {
        if (obj === "PointerPosition")
            return pointer(p => cb && cb(p ? {
                    "PointerPosition": p
                } : null, p ? null : "no pointer"))
        if (cb)
            cb(null, "angelos/Niri: request " + JSON.stringify(obj) + " — нет на Hyprland")
    }

    // ---- данные ----
    property var _monitors: []
    function _wid(addr) {
        // адрес Hyprland 0x55d3… → целое (младшие 31 бит: свойства int у автора)
        return parseInt(String(addr).slice(-7), 16)
    }
    function _apply(mons, wss, clients, active, devices) {
        _monitors = mons
        const focusedMon = (mons.find(m => m.focused) || {}).name || ""
        const prevActive = allWorkspaces.filter(w => w.is_active).map(w => w.id)
        const list = wss.filter(w => w.id > 0).map(w => {
            const mon = mons.find(m => m.name === w.monitor)
            const isActive = !!mon && mon.activeWorkspace && mon.activeWorkspace.id === w.id
            return {
                "id": w.id,
                "idx": w.id,
                "name": w.name,
                "output": w.monitor,
                "is_active": isActive,
                "is_focused": isActive && w.monitor === focusedMon,
                "is_urgent": false,
                "active_window_id": w.lastwindow ? _wid(w.lastwindow) : null,
                "windows": w.windows
            }
        }).sort((a, b) => a.output === b.output ? a.idx - b.idx : (a.output < b.output ? -1 : 1))
        allWorkspaces = list
        workspaces = list
        const focusAddr = active && active.address ? active.address : ""
        const oldIds = windows.map(w => w.id)
        const wins = clients.filter(c => c.mapped !== false && c.workspace && c.workspace.id > 0).map(c => ({
                    "id": _wid(c.address),
                    "address": c.address,
                    "title": c.title,
                    "app_id": c.class || c.initialClass || "",
                    "pid": c.pid,
                    "workspace_id": c.workspace.id,
                    "is_focused": c.address === focusAddr,
                    "is_floating": !!c.floating,
                    "is_urgent": false,
                    "is_minimized": false,
                    "at": c.at,
                    "size": c.size,
                    "layout": {
                        "pos_in_scrolling_layout": [c.at[0], c.at[1]],
                        "tile_size": c.size,
                        "window_size": c.size
                    }
                }))
        windows = wins
        taskWindows = wins
        focusedWindowId = focusAddr ? _wid(focusAddr) : -1
        const kb = (devices.keyboards || []).find(k => k.main) || (devices.keyboards || [])[0]
        if (kb) {
            const names = String(kb.layout || "").split(",")
            const layouts = kb.active_keymap ? names.map((n, i) => i === kb.active_layout_index ? kb.active_keymap : n) : names
            if (JSON.stringify(layouts) !== JSON.stringify(keyboardLayouts))
                keyboardLayouts = layouts
            if (kb.active_layout_index !== undefined && kb.active_layout_index !== currentLayout) {
                currentLayout = kb.active_layout_index
                layoutSwitched(layoutName)
            }
        }
        for (const id of wins.map(w => w.id))
            if (ready && oldIds.indexOf(id) < 0)
                windowOpened(id)
        for (const id of oldIds)
            if (ready && !wins.some(w => w.id === id))
                windowClosed(id)
        if (ready)
            for (const ws of list)
                if (ws.is_active && prevActive.indexOf(ws.id) < 0)
                    workspaceActivated(ws, ws.is_focused)
        titleTick++
        ready = true
    }

    property bool _dirty: false
    function refresh() {
        if (snap.running) {
            _dirty = true
            return
        }
        snap.running = true
    }
    Timer {
        id: debounce
        interval: 40
        onTriggered: root.refresh()
    }
    Connections {
        target: Hyprland
        function onRawEvent(ev) {
            const n = ev.name
            if (n === "activelayout" || n.startsWith("workspace") || n.startsWith("focusedmon") || n.startsWith("openwindow") || n.startsWith("closewindow") || n.startsWith("movewindow") || n.startsWith("activewindow") || n.startsWith("windowtitle") || n.startsWith("createworkspace") || n.startsWith("destroyworkspace") || n === "changefloatingmode" || n === "fullscreen")
                debounce.restart()
        }
    }
    Process {
        id: snap
        command: ["sh", "-c", 'printf "{\\"m\\":%s,\\"w\\":%s,\\"c\\":%s,\\"a\\":%s,\\"d\\":%s}" "$(hyprctl -j monitors)" "$(hyprctl -j workspaces)" "$(hyprctl -j clients)" "$(hyprctl -j activewindow)" "$(hyprctl -j devices)"']
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const d = JSON.parse(text)
                    root._apply(d.m, d.w, d.c, d.a, d.d)
                } catch (e) {
                    console.log("angelos/Niri: hyprctl " + e)
                }
            }
        }
        onExited: if (root._dirty) {
            root._dirty = false
            debounce.restart()
        }
    }
    Process {
        id: cursorProc
        command: ["hyprctl", "-j", "cursorpos"]
        stdout: StdioCollector {
            onStreamFinished: {
                let p = null
                try {
                    const c = JSON.parse(text)
                    const m = root._monitors.find(m => c.x >= m.x && c.y >= m.y && c.x < m.x + m.width / m.scale && c.y < m.y + m.height / m.scale)
                    p = m ? {
                        "output": m.name,
                        "x": c.x - m.x,
                        "y": c.y - m.y
                    } : null
                } catch (e) {}
                const cbs = root._pointerCbs
                root._pointerCbs = []
                for (const cb of cbs)
                    cb(p)
            }
        }
    }
    Component.onCompleted: refresh()
}
