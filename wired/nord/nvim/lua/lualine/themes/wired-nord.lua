-- Wired Nord — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#2e3440", bg = "#88c0d0", gui = "bold" }, b = { fg = "#e5e9f0", bg = "#434c5e" }, c = { fg = "#a5afc0", bg = "#3b4252" } },
  insert = { a = { fg = "#2e3440", bg = "#a3be8c", gui = "bold" }, b = { fg = "#e5e9f0", bg = "#434c5e" }, c = { fg = "#a5afc0", bg = "#3b4252" } },
  visual = { a = { fg = "#2e3440", bg = "#81a1c1", gui = "bold" }, b = { fg = "#e5e9f0", bg = "#434c5e" }, c = { fg = "#a5afc0", bg = "#3b4252" } },
  replace = { a = { fg = "#2e3440", bg = "#d08a91", gui = "bold" }, b = { fg = "#e5e9f0", bg = "#434c5e" }, c = { fg = "#a5afc0", bg = "#3b4252" } },
  command = { a = { fg = "#2e3440", bg = "#8fbcbb", gui = "bold" }, b = { fg = "#e5e9f0", bg = "#434c5e" }, c = { fg = "#a5afc0", bg = "#3b4252" } },
  terminal = { a = { fg = "#2e3440", bg = "#88c0d0", gui = "bold" }, b = { fg = "#e5e9f0", bg = "#434c5e" }, c = { fg = "#a5afc0", bg = "#3b4252" } },
  inactive = { a = { fg = "#7b88a1", bg = "#3b4252" }, b = { fg = "#7b88a1", bg = "#3b4252" }, c = { fg = "#7b88a1", bg = "#3b4252" } },
}
