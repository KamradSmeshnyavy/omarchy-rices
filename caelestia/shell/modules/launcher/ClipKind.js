.pragma library
// caelestia: что лежит в записи буфера — цвет, ссылка, почта, путь или просто текст. Только разбор строки: в сеть не ходим.

function clamp(v, a, b) { return Math.max(a, Math.min(b, v)) }
function make(r, g, b, a) { return { r: clamp(Math.round(r), 0, 255), g: clamp(Math.round(g), 0, 255), b: clamp(Math.round(b), 0, 255), a: a === undefined || isNaN(a) ? 1 : clamp(a, 0, 1) } }

function fromHsl(h, s, l, a) {
  h = ((h % 360) + 360) % 360 / 60
  const c = (1 - Math.abs(2 * l - 1)) * s, x = c * (1 - Math.abs(h % 2 - 1)), m = l - c / 2
  const p = h < 1 ? [c, x, 0] : h < 2 ? [x, c, 0] : h < 3 ? [0, c, x] : h < 4 ? [0, x, c] : h < 5 ? [x, 0, c] : [c, 0, x]
  return make((p[0] + m) * 255, (p[1] + m) * 255, (p[2] + m) * 255, a)
}
function fromHex(h) {
  if (h.length < 6) h = h.split("").map(c => c + c).join("")
  const n = i => parseInt(h.substr(i, 2), 16)
  return make(n(0), n(2), n(4), h.length === 8 ? n(6) / 255 : 1)
}
// "50%" → доля, "128" → число из max
function part(s, max) { return s.endsWith("%") ? parseFloat(s) / 100 * max : parseFloat(s) }

function color(s) {
  s = s.trim().replace(/;$/, "").toLowerCase()
  let m = s.match(/^#([0-9a-f]{3,4}|[0-9a-f]{6}|[0-9a-f]{8})$/) || s.match(/^0x([0-9a-f]{6})$/) || s.match(/^rgba?\(([0-9a-f]{6}|[0-9a-f]{8})\)$/)
  if (m) return fromHex(m[1])
  m = s.match(/^(rgb|hsl)a?\(\s*([\d.]+%?)(?:deg)?[\s,]+([\d.]+%?)[\s,]+([\d.]+%?)(?:\s*[,\/]\s*([\d.]+%?))?\s*\)$/)
  if (!m) return null
  const a = m[5] === undefined ? 1 : part(m[5], 1)
  if (m[1] === "rgb") return make(part(m[2], 255), part(m[3], 255), part(m[4], 255), a)
  return fromHsl(parseFloat(m[2]), parseFloat(m[3]) / 100, parseFloat(m[4]) / 100, a)
}
// Один цвет или палитра: в записи одни цвета, и больше ничего
function colors(text) {
  if (text.length > 600) return []
  const one = color(text)
  if (one) return [one]
  const parts = text.trim().split(/[\n;]+|,(?![^(]*\))|\s+(?![^(]*\))/).filter(p => p.trim())
  const out = parts.map(color)
  return out.length > 1 && out.every(c => c) ? out : []
}

function hex(c) {
  const h = v => ("0" + v.toString(16)).slice(-2)
  return "#" + h(c.r) + h(c.g) + h(c.b) + (c.a < 1 ? h(Math.round(c.a * 255)) : "")
}
function rgb(c) { return c.a < 1 ? "rgba(" + c.r + ", " + c.g + ", " + c.b + ", " + +c.a.toFixed(2) + ")" : "rgb(" + c.r + ", " + c.g + ", " + c.b + ")" }
function hsl(c) {
  const r = c.r / 255, g = c.g / 255, b = c.b / 255, mx = Math.max(r, g, b), mn = Math.min(r, g, b), d = mx - mn, l = (mx + mn) / 2
  const s = d ? d / (1 - Math.abs(2 * l - 1)) : 0
  const h = !d ? 0 : mx === r ? ((g - b) / d + 6) % 6 : mx === g ? (b - r) / d + 2 : (r - g) / d + 4
  const p = Math.round(h * 60) % 360 + ", " + Math.round(s * 100) + "%, " + Math.round(l * 100) + "%"
  return c.a < 1 ? "hsla(" + p + ", " + +c.a.toFixed(2) + ")" : "hsl(" + p + ")"
}

var HOSTS = [
  [/(^|\.)(github|gitlab|codeberg|bitbucket)\.|^git\./, "code"],
  [/(^|\.)(youtube\.com|youtu\.be|vimeo\.com|twitch\.tv|rutube\.ru)$/, "smart_display"],
  [/(^|\.)(spotify\.com|soundcloud\.com|bandcamp\.com|music\.yandex\.\w+)$/, "music_note"],
  [/(^|\.)(t\.me|telegram\.\w+|discord\.\w+|vk\.com|wa\.me)$/, "chat"],
  [/(^|\.)(reddit\.com|news\.ycombinator\.com|x\.com|twitter\.com|mastodon\.\w+)$/, "forum"],
  [/^maps\.|(^|\.)openstreetmap\.org$/, "map"],
  [/(^|\.)(wikipedia|archlinux)\.org$|^(docs|wiki|man)\./, "menu_book"],
  [/^(localhost|127\.|192\.168\.|10\.|\[::1\])/, "lan"]
]
function link(text) {
  const s = text.trim()
  const m = s.match(/^([a-z][a-z0-9+.-]*):\/\/([^\s\/?#]+)([^\s]*)$/i)
  if (!m || m[1].toLowerCase() === "file") return null
  // имя и пароль из адреса на экран не выводим
  const host = m[2].replace(/^.*@/, "").toLowerCase()
  if (!/^https?$/i.test(m[1])) return { host: m[1] + " · " + host, icon: "link" }
  const bare = host.replace(/:\d+$/, "").replace(/^www\./, "")
  const file = m[3].replace(/[?#].*$/, "")
  const icon = /\.(png|jpe?g|webp|gif|svg|avif)$/i.test(file) ? "image" : /\.pdf$/i.test(file) ? "picture_as_pdf" : /\.(zip|tar|gz|xz|zst|7z|iso|deb|rpm)$/i.test(file) ? "download" : ""
  const known = HOSTS.find(h => h[0].test(bare))
  return { host: host.replace(/^www\./, ""), icon: icon || (known ? known[1] : "link") }
}

function of(row) {
  if (!row || row.entryType === "image") return { kind: "", icon: "description" }
  if (row.entryType === "file") return { kind: "file", icon: "draft" }
  const text = String(row.fullText || "")
  const cs = colors(text)
  if (cs.length) return { kind: "color", icon: "palette", colors: cs }
  const l = text.length < 4096 ? link(text) : null
  if (l) return { kind: "link", icon: l.icon, host: l.host }
  const s = text.trim()
  if (/^(mailto:)?[^\s@\/]+@[^\s@\/]+\.[a-z]{2,}$/i.test(s)) return { kind: "mail", icon: "mail" }
  if (/^(~|\/[\w.-]+)\/[^\n]*$/.test(s) && s.length < 300) return { kind: "path", icon: "folder_open" }
  if (/^\+?[\d\s()-]{10,18}$/.test(s) && s.replace(/\D/g, "").length >= 10) return { kind: "phone", icon: "call" }
  return { kind: "", icon: "description" }
}
