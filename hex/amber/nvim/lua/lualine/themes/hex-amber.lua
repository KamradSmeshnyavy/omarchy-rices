-- HEX Amber — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#0b0700", bg = "#ffb000", gui = "bold" }, b = { fg = "#ffc56a", bg = "#2b1c06" }, c = { fg = "#9d7432", bg = "#150d02" } },
  insert = { a = { fg = "#0b0700", bg = "#a9d66b", gui = "bold" }, b = { fg = "#ffc56a", bg = "#2b1c06" }, c = { fg = "#9d7432", bg = "#150d02" } },
  visual = { a = { fg = "#0b0700", bg = "#e0a0c8", gui = "bold" }, b = { fg = "#ffc56a", bg = "#2b1c06" }, c = { fg = "#9d7432", bg = "#150d02" } },
  replace = { a = { fg = "#0b0700", bg = "#ff4f3a", gui = "bold" }, b = { fg = "#ffc56a", bg = "#2b1c06" }, c = { fg = "#9d7432", bg = "#150d02" } },
  command = { a = { fg = "#0b0700", bg = "#7fc8b8", gui = "bold" }, b = { fg = "#ffc56a", bg = "#2b1c06" }, c = { fg = "#9d7432", bg = "#150d02" } },
  terminal = { a = { fg = "#0b0700", bg = "#ffd25a", gui = "bold" }, b = { fg = "#ffc56a", bg = "#2b1c06" }, c = { fg = "#9d7432", bg = "#150d02" } },
  inactive = { a = { fg = "#93651c", bg = "#150d02" }, b = { fg = "#93651c", bg = "#150d02" }, c = { fg = "#93651c", bg = "#150d02" } },
}
