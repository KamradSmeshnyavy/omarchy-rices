-- Handheld Gold GB — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#cfab51", bg = "#4d222c", gui = "bold" }, b = { fg = "#210b1b", bg = "#9d654c" }, c = { fg = "#4d222c", bg = "#b6884e" } },
  insert = { a = { fg = "#cfab51", bg = "#4d222c", gui = "bold" }, b = { fg = "#210b1b", bg = "#9d654c" }, c = { fg = "#4d222c", bg = "#b6884e" } },
  visual = { a = { fg = "#cfab51", bg = "#210b1b", gui = "bold" }, b = { fg = "#210b1b", bg = "#9d654c" }, c = { fg = "#4d222c", bg = "#b6884e" } },
  replace = { a = { fg = "#cfab51", bg = "#210b1b", gui = "bold" }, b = { fg = "#210b1b", bg = "#9d654c" }, c = { fg = "#4d222c", bg = "#b6884e" } },
  command = { a = { fg = "#cfab51", bg = "#210b1b", gui = "bold" }, b = { fg = "#210b1b", bg = "#9d654c" }, c = { fg = "#4d222c", bg = "#b6884e" } },
  terminal = { a = { fg = "#cfab51", bg = "#301321", gui = "bold" }, b = { fg = "#210b1b", bg = "#9d654c" }, c = { fg = "#4d222c", bg = "#b6884e" } },
  inactive = { a = { fg = "#4d222c", bg = "#b6884e" }, b = { fg = "#4d222c", bg = "#b6884e" }, c = { fg = "#4d222c", bg = "#b6884e" } },
}
