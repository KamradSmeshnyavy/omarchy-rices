pragma Singleton
import QtQuick
import Quickshell

// omarchy: адаптер. У автора services/Notifs.qml — свой NotificationServer (он перехватил бы уведомления у Omarchy),
// поэтому не переносится. Его карточка (modules/notifications/NotificationCard.qml) получает от плагина
// kamradsmeshnyavy.notifications простой объект {id, appName, summary, body, image, appIcon, urgency, actions,
// expireTimeout, hasInlineReply, hints, _close(), _open()} — здесь те же функции, что у автора, поверх него.
Singleton {
    id: root

    property var history: []
    property var popups: []
    property var replyTo: null
    property bool notifsClearing: false

    function shownSummary(n) {
        return n ? String(n.summary || "") : ""
    }
    function shownBody(n) {
        return n ? String(n.body || "") : ""
    }
    function safeMarkup(text) {
        // как у него: только b i u br em strong p, остальное — текстом
        return String(text || "").replace(/<\s*(script|style|iframe|object)\b[\s\S]*?<\/\s*\1\s*>/gi, "").replace(/<(\/?)([a-z][a-z0-9]*)(\s[^>]*|\/)?>/gi, (m, close, name) => {
            name = name.toLowerCase()
            return ["b", "i", "u", "br", "em", "strong", "p"].includes(name) ? "<" + close + name + ">" : ""
        })
    }
    function iconFor(n) {
        if (!n)
            return ""
        const s = String(n.image || n.appIcon || "")
        if (!s)
            return ""
        return s.startsWith("/") ? "file://" + s : s.indexOf("://") > 0 ? s : "image://icon/" + s
    }
    function same(a, b) {
        return a === b || (!!a && !!b && a.id !== undefined && a.id === b.id)
    }
    function canOpen(n) {
        return !!n && typeof n._open === "function"
    }
    function open(n) {
        if (n && typeof n._open === "function")
            n._open()
    }
    function openLink(link) {
        Quickshell.execDetached(["xdg-open", String(link)])
    }
    function close(n) {
        if (n && typeof n._close === "function")
            n._close()
    }
    function dismissPopup(n) {
        close(n)
    }
    function reply(n, text) {
        return false
    }
    function replyHint(n) {
        return ""
    }
    function menuFor(n) {
        return []
    }
    function isScreenshot(info) {
        return /screenshot|скриншот/i.test(String(info && info.appName || ""))
    }
    function appWindow(n) {
        return null
    }
    function openEntry(n) {
        open(n)
    }
    function popupScreen() {
        return ""
    }
    function privateOnAir(n) {
        return false
    }
    function save() {
    }
    function markRead(n) {
    }
    function removeHistory(n) {
    }
    function clearHistory() {
    }
}
