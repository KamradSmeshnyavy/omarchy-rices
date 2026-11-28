-- Handheld Янтарь — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#110900", bg = "#b8740e", gui = "bold" }, b = { fg = "#ffc34d", bg = "#462700" }, c = { fg = "#b8740e", bg = "#2c1800" } },
  insert = { a = { fg = "#110900", bg = "#b8740e", gui = "bold" }, b = { fg = "#ffc34d", bg = "#462700" }, c = { fg = "#b8740e", bg = "#2c1800" } },
  visual = { a = { fg = "#110900", bg = "#ffc34d", gui = "bold" }, b = { fg = "#ffc34d", bg = "#462700" }, c = { fg = "#b8740e", bg = "#2c1800" } },
  replace = { a = { fg = "#110900", bg = "#ffc34d", gui = "bold" }, b = { fg = "#ffc34d", bg = "#462700" }, c = { fg = "#b8740e", bg = "#2c1800" } },
  command = { a = { fg = "#110900", bg = "#ffc34d", gui = "bold" }, b = { fg = "#ffc34d", bg = "#462700" }, c = { fg = "#b8740e", bg = "#2c1800" } },
  terminal = { a = { fg = "#110900", bg = "#e6a737", gui = "bold" }, b = { fg = "#ffc34d", bg = "#462700" }, c = { fg = "#b8740e", bg = "#2c1800" } },
  inactive = { a = { fg = "#b8740e", bg = "#2c1800" }, b = { fg = "#b8740e", bg = "#2c1800" }, c = { fg = "#b8740e", bg = "#2c1800" } },
}
