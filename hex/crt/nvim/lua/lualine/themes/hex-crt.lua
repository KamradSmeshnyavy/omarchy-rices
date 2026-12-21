-- HEX CRT — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#030a04", bg = "#33ff66", gui = "bold" }, b = { fg = "#7dfc9b", bg = "#0e2a13" }, c = { fg = "#2f8a45", bg = "#071209" } },
  insert = { a = { fg = "#030a04", bg = "#5cfd83", gui = "bold" }, b = { fg = "#7dfc9b", bg = "#0e2a13" }, c = { fg = "#2f8a45", bg = "#071209" } },
  visual = { a = { fg = "#030a04", bg = "#32d65a", gui = "bold" }, b = { fg = "#7dfc9b", bg = "#0e2a13" }, c = { fg = "#2f8a45", bg = "#071209" } },
  replace = { a = { fg = "#030a04", bg = "#ff5a4e", gui = "bold" }, b = { fg = "#7dfc9b", bg = "#0e2a13" }, c = { fg = "#2f8a45", bg = "#071209" } },
  command = { a = { fg = "#030a04", bg = "#49fe76", gui = "bold" }, b = { fg = "#7dfc9b", bg = "#0e2a13" }, c = { fg = "#2f8a45", bg = "#071209" } },
  terminal = { a = { fg = "#030a04", bg = "#d4ffe0", gui = "bold" }, b = { fg = "#7dfc9b", bg = "#0e2a13" }, c = { fg = "#2f8a45", bg = "#071209" } },
  inactive = { a = { fg = "#2f8a45", bg = "#071209" }, b = { fg = "#2f8a45", bg = "#071209" }, c = { fg = "#2f8a45", bg = "#071209" } },
}
