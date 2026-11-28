-- Fantasy Bubblegum 16 — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#fafdff", bg = "#d62411", gui = "bold" }, b = { fg = "#fafdff", bg = "#430067" }, c = { fg = "#68aed4", bg = "#310948" } },
  insert = { a = { fg = "#16171a", bg = "#10d275", gui = "bold" }, b = { fg = "#fafdff", bg = "#430067" }, c = { fg = "#68aed4", bg = "#310948" } },
  visual = { a = { fg = "#16171a", bg = "#ff80a4", gui = "bold" }, b = { fg = "#fafdff", bg = "#430067" }, c = { fg = "#68aed4", bg = "#310948" } },
  replace = { a = { fg = "#16171a", bg = "#de5445", gui = "bold" }, b = { fg = "#fafdff", bg = "#430067" }, c = { fg = "#68aed4", bg = "#310948" } },
  command = { a = { fg = "#16171a", bg = "#ffd100", gui = "bold" }, b = { fg = "#fafdff", bg = "#430067" }, c = { fg = "#68aed4", bg = "#310948" } },
  terminal = { a = { fg = "#16171a", bg = "#2b8faa", gui = "bold" }, b = { fg = "#fafdff", bg = "#430067" }, c = { fg = "#68aed4", bg = "#310948" } },
  inactive = { a = { fg = "#68aed4", bg = "#310948" }, b = { fg = "#68aed4", bg = "#310948" }, c = { fg = "#68aed4", bg = "#310948" } },
}
