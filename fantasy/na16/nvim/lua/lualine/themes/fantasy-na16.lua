-- Fantasy Na16 — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#f5edba", bg = "#a94852", gui = "bold" }, b = { fg = "#f5edba", bg = "#3e2137" }, c = { fg = "#8c8fae", bg = "#32192c" } },
  insert = { a = { fg = "#1f0e1c", bg = "#768c4b", gui = "bold" }, b = { fg = "#f5edba", bg = "#3e2137" }, c = { fg = "#8c8fae", bg = "#32192c" } },
  visual = { a = { fg = "#1f0e1c", bg = "#d26471", gui = "bold" }, b = { fg = "#f5edba", bg = "#3e2137" }, c = { fg = "#8c8fae", bg = "#32192c" } },
  replace = { a = { fg = "#1f0e1c", bg = "#b8676f", gui = "bold" }, b = { fg = "#f5edba", bg = "#3e2137" }, c = { fg = "#8c8fae", bg = "#32192c" } },
  command = { a = { fg = "#1f0e1c", bg = "#c0c741", gui = "bold" }, b = { fg = "#f5edba", bg = "#3e2137" }, c = { fg = "#8c8fae", bg = "#32192c" } },
  terminal = { a = { fg = "#1f0e1c", bg = "#408ca3", gui = "bold" }, b = { fg = "#f5edba", bg = "#3e2137" }, c = { fg = "#8c8fae", bg = "#32192c" } },
  inactive = { a = { fg = "#8c8fae", bg = "#32192c" }, b = { fg = "#8c8fae", bg = "#32192c" }, c = { fg = "#8c8fae", bg = "#32192c" } },
}
