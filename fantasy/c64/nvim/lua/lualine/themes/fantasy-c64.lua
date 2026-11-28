-- Fantasy Commodore 64 — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#ffffff", bg = "#9f4e44", gui = "bold" }, b = { fg = "#ffffff", bg = "#50459b" }, c = { fg = "#898989", bg = "#30295d" } },
  insert = { a = { fg = "#000000", bg = "#5cab5e", gui = "bold" }, b = { fg = "#ffffff", bg = "#50459b" }, c = { fg = "#898989", bg = "#30295d" } },
  visual = { a = { fg = "#000000", bg = "#a661a9", gui = "bold" }, b = { fg = "#ffffff", bg = "#50459b" }, c = { fg = "#898989", bg = "#30295d" } },
  replace = { a = { fg = "#000000", bg = "#aa635a", gui = "bold" }, b = { fg = "#ffffff", bg = "#50459b" }, c = { fg = "#898989", bg = "#30295d" } },
  command = { a = { fg = "#000000", bg = "#c9d487", gui = "bold" }, b = { fg = "#ffffff", bg = "#50459b" }, c = { fg = "#898989", bg = "#30295d" } },
  terminal = { a = { fg = "#000000", bg = "#766db1", gui = "bold" }, b = { fg = "#ffffff", bg = "#50459b" }, c = { fg = "#898989", bg = "#30295d" } },
  inactive = { a = { fg = "#898989", bg = "#30295d" }, b = { fg = "#898989", bg = "#30295d" }, c = { fg = "#898989", bg = "#30295d" } },
}
