-- Handheld Moonlight GB — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#0f052d", bg = "#36868f", gui = "bold" }, b = { fg = "#5fc75d", bg = "#203671" }, c = { fg = "#36868f", bg = "#181e4f" } },
  insert = { a = { fg = "#0f052d", bg = "#36868f", gui = "bold" }, b = { fg = "#5fc75d", bg = "#203671" }, c = { fg = "#36868f", bg = "#181e4f" } },
  visual = { a = { fg = "#0f052d", bg = "#5fc75d", gui = "bold" }, b = { fg = "#5fc75d", bg = "#203671" }, c = { fg = "#36868f", bg = "#181e4f" } },
  replace = { a = { fg = "#0f052d", bg = "#5fc75d", gui = "bold" }, b = { fg = "#5fc75d", bg = "#203671" }, c = { fg = "#36868f", bg = "#181e4f" } },
  command = { a = { fg = "#0f052d", bg = "#5fc75d", gui = "bold" }, b = { fg = "#5fc75d", bg = "#203671" }, c = { fg = "#36868f", bg = "#181e4f" } },
  terminal = { a = { fg = "#0f052d", bg = "#51b06e", gui = "bold" }, b = { fg = "#5fc75d", bg = "#203671" }, c = { fg = "#36868f", bg = "#181e4f" } },
  inactive = { a = { fg = "#36868f", bg = "#181e4f" }, b = { fg = "#36868f", bg = "#181e4f" }, c = { fg = "#36868f", bg = "#181e4f" } },
}
