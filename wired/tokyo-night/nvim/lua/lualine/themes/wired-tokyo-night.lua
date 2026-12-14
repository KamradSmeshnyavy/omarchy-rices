-- Wired Tokyo Night — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#1a1b26", bg = "#7aa2f7", gui = "bold" }, b = { fg = "#c0caf5", bg = "#24283b" }, c = { fg = "#7b82a8", bg = "#1f2335" } },
  insert = { a = { fg = "#1a1b26", bg = "#9ece6a", gui = "bold" }, b = { fg = "#c0caf5", bg = "#24283b" }, c = { fg = "#7b82a8", bg = "#1f2335" } },
  visual = { a = { fg = "#1a1b26", bg = "#89ddff", gui = "bold" }, b = { fg = "#c0caf5", bg = "#24283b" }, c = { fg = "#7b82a8", bg = "#1f2335" } },
  replace = { a = { fg = "#1a1b26", bg = "#f7768e", gui = "bold" }, b = { fg = "#c0caf5", bg = "#24283b" }, c = { fg = "#7b82a8", bg = "#1f2335" } },
  command = { a = { fg = "#1a1b26", bg = "#2ac3de", gui = "bold" }, b = { fg = "#c0caf5", bg = "#24283b" }, c = { fg = "#7b82a8", bg = "#1f2335" } },
  terminal = { a = { fg = "#1a1b26", bg = "#7aa2f7", gui = "bold" }, b = { fg = "#c0caf5", bg = "#24283b" }, c = { fg = "#7b82a8", bg = "#1f2335" } },
  inactive = { a = { fg = "#606990", bg = "#1f2335" }, b = { fg = "#606990", bg = "#1f2335" }, c = { fg = "#606990", bg = "#1f2335" } },
}
