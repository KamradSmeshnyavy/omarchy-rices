-- Handheld Rustic GB — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#edb4a1", bg = "#764462", gui = "bold" }, b = { fg = "#2c2137", bg = "#a96868" }, c = { fg = "#6f405c", bg = "#cb8e84" } },
  insert = { a = { fg = "#edb4a1", bg = "#6f405c", gui = "bold" }, b = { fg = "#2c2137", bg = "#a96868" }, c = { fg = "#6f405c", bg = "#cb8e84" } },
  visual = { a = { fg = "#edb4a1", bg = "#2c2137", gui = "bold" }, b = { fg = "#2c2137", bg = "#a96868" }, c = { fg = "#6f405c", bg = "#cb8e84" } },
  replace = { a = { fg = "#edb4a1", bg = "#2c2137", gui = "bold" }, b = { fg = "#2c2137", bg = "#a96868" }, c = { fg = "#6f405c", bg = "#cb8e84" } },
  command = { a = { fg = "#edb4a1", bg = "#2c2137", gui = "bold" }, b = { fg = "#2c2137", bg = "#a96868" }, c = { fg = "#6f405c", bg = "#cb8e84" } },
  terminal = { a = { fg = "#edb4a1", bg = "#462d46", gui = "bold" }, b = { fg = "#2c2137", bg = "#a96868" }, c = { fg = "#6f405c", bg = "#cb8e84" } },
  inactive = { a = { fg = "#764462", bg = "#cb8e84" }, b = { fg = "#764462", bg = "#cb8e84" }, c = { fg = "#764462", bg = "#cb8e84" } },
}
