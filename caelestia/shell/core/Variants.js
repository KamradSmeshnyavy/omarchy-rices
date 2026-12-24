.pragma library
// caelestia: варианты райса — один список для Super+M, окна настроек и сервиса. preset — имя пресета в Customizer,
// bar — где в этом варианте стоит бар, frame — есть ли рамка (для миниатюр).
var list = [
  { id: "classic", name: "Classic", preset: "Caelestia", bar: "left", frame: true },
  { id: "glass", name: "Glass", preset: "Caelestia-Glass", bar: "left", frame: true },
  { id: "notch", name: "Notch", preset: "Caelestia-Notch", bar: "bottom", frame: false },
  { id: "zen", name: "Zen", preset: "Caelestia-Zen", bar: "left", frame: false },
  { id: "slate", name: "Slate", preset: "Caelestia-Slate", bar: "top", frame: true },
  { id: "matrix", name: "Matrix", preset: "Caelestia-Matrix", bar: "left", frame: true },
  { id: "islands", name: "Islands", preset: "Caelestia-Islands", bar: "top", frame: false },
  { id: "solo", name: "Solo", preset: "Caelestia-Solo", bar: "top", frame: false },
  { id: "skew", name: "Skew", preset: "Caelestia-Skew", bar: "top", frame: false },
  { id: "duo", name: "Duo", preset: "Caelestia-Duo", bar: "top", frame: true }
]
function byId(id) {
  for (var i = 0; i < list.length; i++) if (list[i].id === id) return list[i]
  return list[0]
}
