-- Handheld Andrade Gameboy — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#e3eec0", bg = "#5e6745", gui = "bold" }, b = { fg = "#202020", bg = "#aeba89" }, c = { fg = "#5e6745", bg = "#c8d4a4" } },
  insert = { a = { fg = "#e3eec0", bg = "#5e6745", gui = "bold" }, b = { fg = "#202020", bg = "#aeba89" }, c = { fg = "#5e6745", bg = "#c8d4a4" } },
  visual = { a = { fg = "#e3eec0", bg = "#202020", gui = "bold" }, b = { fg = "#202020", bg = "#aeba89" }, c = { fg = "#5e6745", bg = "#c8d4a4" } },
  replace = { a = { fg = "#e3eec0", bg = "#202020", gui = "bold" }, b = { fg = "#202020", bg = "#aeba89" }, c = { fg = "#5e6745", bg = "#c8d4a4" } },
  command = { a = { fg = "#e3eec0", bg = "#202020", gui = "bold" }, b = { fg = "#202020", bg = "#aeba89" }, c = { fg = "#5e6745", bg = "#c8d4a4" } },
  terminal = { a = { fg = "#e3eec0", bg = "#36392d", gui = "bold" }, b = { fg = "#202020", bg = "#aeba89" }, c = { fg = "#5e6745", bg = "#c8d4a4" } },
  inactive = { a = { fg = "#5e6745", bg = "#c8d4a4" }, b = { fg = "#5e6745", bg = "#c8d4a4" }, c = { fg = "#5e6745", bg = "#c8d4a4" } },
}
