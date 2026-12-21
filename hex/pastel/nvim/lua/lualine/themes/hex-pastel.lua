-- HEX Pastel — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#0d0e1a", bg = "#7dcea0", gui = "bold" }, b = { fg = "#dcd7e6", bg = "#22243c" }, c = { fg = "#7f7c9c", bg = "#15172a" } },
  insert = { a = { fg = "#0d0e1a", bg = "#b1d3c6", gui = "bold" }, b = { fg = "#dcd7e6", bg = "#22243c" }, c = { fg = "#7f7c9c", bg = "#15172a" } },
  visual = { a = { fg = "#0d0e1a", bg = "#7eb19f", gui = "bold" }, b = { fg = "#dcd7e6", bg = "#22243c" }, c = { fg = "#7f7c9c", bg = "#15172a" } },
  replace = { a = { fg = "#0d0e1a", bg = "#f1948a", gui = "bold" }, b = { fg = "#dcd7e6", bg = "#22243c" }, c = { fg = "#7f7c9c", bg = "#15172a" } },
  command = { a = { fg = "#0d0e1a", bg = "#9ad1b5", gui = "bold" }, b = { fg = "#dcd7e6", bg = "#22243c" }, c = { fg = "#7f7c9c", bg = "#15172a" } },
  terminal = { a = { fg = "#0d0e1a", bg = "#f6f3fb", gui = "bold" }, b = { fg = "#dcd7e6", bg = "#22243c" }, c = { fg = "#7f7c9c", bg = "#15172a" } },
  inactive = { a = { fg = "#7f7c9c", bg = "#15172a" }, b = { fg = "#7f7c9c", bg = "#15172a" }, c = { fg = "#7f7c9c", bg = "#15172a" } },
}
