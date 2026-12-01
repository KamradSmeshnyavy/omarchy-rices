-- AngelOS Kitsune — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#ffffff", bg = "#e0481f", gui = "bold" }, b = { fg = "#3a2418", bg = "#f2e1c6" }, c = { fg = "#8a6a52", bg = "#f2e1c6" } },
  insert = { a = { fg = "#fff7ec", bg = "#467a34", gui = "bold" }, b = { fg = "#3a2418", bg = "#f2e1c6" }, c = { fg = "#8a6a52", bg = "#f2e1c6" } },
  visual = { a = { fg = "#fff7ec", bg = "#aa2032", gui = "bold" }, b = { fg = "#3a2418", bg = "#f2e1c6" }, c = { fg = "#8a6a52", bg = "#f2e1c6" } },
  replace = { a = { fg = "#fff7ec", bg = "#c8263b", gui = "bold" }, b = { fg = "#3a2418", bg = "#f2e1c6" }, c = { fg = "#8a6a52", bg = "#f2e1c6" } },
  command = { a = { fg = "#fff7ec", bg = "#c43a5a", gui = "bold" }, b = { fg = "#3a2418", bg = "#f2e1c6" }, c = { fg = "#8a6a52", bg = "#f2e1c6" } },
  terminal = { a = { fg = "#fff7ec", bg = "#a56028", gui = "bold" }, b = { fg = "#3a2418", bg = "#f2e1c6" }, c = { fg = "#8a6a52", bg = "#f2e1c6" } },
  inactive = { a = { fg = "#a38b78", bg = "#f2e1c6" }, b = { fg = "#a38b78", bg = "#f2e1c6" }, c = { fg = "#a38b78", bg = "#f2e1c6" } },
}
