-- AngelOS Curse — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#070b08", bg = "#b6ff3a", gui = "bold" }, b = { fg = "#d6e8c8", bg = "#16231a" }, c = { fg = "#7f9a72", bg = "#0e1610" } },
  insert = { a = { fg = "#070b08", bg = "#b6ff3a", gui = "bold" }, b = { fg = "#d6e8c8", bg = "#16231a" }, c = { fg = "#7f9a72", bg = "#0e1610" } },
  visual = { a = { fg = "#070b08", bg = "#98707a", gui = "bold" }, b = { fg = "#d6e8c8", bg = "#16231a" }, c = { fg = "#7f9a72", bg = "#0e1610" } },
  replace = { a = { fg = "#070b08", bg = "#9a737d", gui = "bold" }, b = { fg = "#d6e8c8", bg = "#16231a" }, c = { fg = "#7f9a72", bg = "#0e1610" } },
  command = { a = { fg = "#070b08", bg = "#5a8a2a", gui = "bold" }, b = { fg = "#d6e8c8", bg = "#16231a" }, c = { fg = "#7f9a72", bg = "#0e1610" } },
  terminal = { a = { fg = "#070b08", bg = "#7fff8a", gui = "bold" }, b = { fg = "#d6e8c8", bg = "#16231a" }, c = { fg = "#7f9a72", bg = "#0e1610" } },
  inactive = { a = { fg = "#5b6f52", bg = "#0e1610" }, b = { fg = "#5b6f52", bg = "#0e1610" }, c = { fg = "#5b6f52", bg = "#0e1610" } },
}
