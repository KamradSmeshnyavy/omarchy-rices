-- Handheld Kirokaze Gameboy — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#e2f3e4", bg = "#46878f", gui = "bold" }, b = { fg = "#332c50", bg = "#94e344" }, c = { fg = "#3a7076", bg = "#bbeb94" } },
  insert = { a = { fg = "#e2f3e4", bg = "#3a7076", gui = "bold" }, b = { fg = "#332c50", bg = "#94e344" }, c = { fg = "#3a7076", bg = "#bbeb94" } },
  visual = { a = { fg = "#e2f3e4", bg = "#332c50", gui = "bold" }, b = { fg = "#332c50", bg = "#94e344" }, c = { fg = "#3a7076", bg = "#bbeb94" } },
  replace = { a = { fg = "#e2f3e4", bg = "#332c50", gui = "bold" }, b = { fg = "#332c50", bg = "#94e344" }, c = { fg = "#3a7076", bg = "#bbeb94" } },
  command = { a = { fg = "#e2f3e4", bg = "#332c50", gui = "bold" }, b = { fg = "#332c50", bg = "#94e344" }, c = { fg = "#3a7076", bg = "#bbeb94" } },
  terminal = { a = { fg = "#e2f3e4", bg = "#3a4c66", gui = "bold" }, b = { fg = "#332c50", bg = "#94e344" }, c = { fg = "#3a7076", bg = "#bbeb94" } },
  inactive = { a = { fg = "#46878f", bg = "#bbeb94" }, b = { fg = "#46878f", bg = "#bbeb94" }, c = { fg = "#46878f", bg = "#bbeb94" } },
}
