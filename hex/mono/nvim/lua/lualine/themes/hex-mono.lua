-- HEX Mono — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#000000", bg = "#ffffff", gui = "bold" }, b = { fg = "#e4e4e4", bg = "#1c1c1c" }, c = { fg = "#777777", bg = "#0d0d0d" } },
  insert = { a = { fg = "#000000", bg = "#a8a8a8", gui = "bold" }, b = { fg = "#e4e4e4", bg = "#1c1c1c" }, c = { fg = "#777777", bg = "#0d0d0d" } },
  visual = { a = { fg = "#000000", bg = "#c4c4c4", gui = "bold" }, b = { fg = "#e4e4e4", bg = "#1c1c1c" }, c = { fg = "#777777", bg = "#0d0d0d" } },
  replace = { a = { fg = "#000000", bg = "#ff3b3b", gui = "bold" }, b = { fg = "#e4e4e4", bg = "#1c1c1c" }, c = { fg = "#777777", bg = "#0d0d0d" } },
  command = { a = { fg = "#000000", bg = "#dcdcdc", gui = "bold" }, b = { fg = "#e4e4e4", bg = "#1c1c1c" }, c = { fg = "#777777", bg = "#0d0d0d" } },
  terminal = { a = { fg = "#000000", bg = "#f0f0f0", gui = "bold" }, b = { fg = "#e4e4e4", bg = "#1c1c1c" }, c = { fg = "#777777", bg = "#0d0d0d" } },
  inactive = { a = { fg = "#707070", bg = "#0d0d0d" }, b = { fg = "#707070", bg = "#0d0d0d" }, c = { fg = "#707070", bg = "#0d0d0d" } },
}
