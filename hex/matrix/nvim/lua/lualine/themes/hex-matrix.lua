-- HEX Matrix — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#000802", bg = "#00ff41", gui = "bold" }, b = { fg = "#9effb4", bg = "#07230e" }, c = { fg = "#1f8a3a", bg = "#021006" } },
  insert = { a = { fg = "#000802", bg = "#d6f25a", gui = "bold" }, b = { fg = "#9effb4", bg = "#07230e" }, c = { fg = "#1f8a3a", bg = "#021006" } },
  visual = { a = { fg = "#000802", bg = "#ff8ac4", gui = "bold" }, b = { fg = "#9effb4", bg = "#07230e" }, c = { fg = "#1f8a3a", bg = "#021006" } },
  replace = { a = { fg = "#000802", bg = "#ff3b30", gui = "bold" }, b = { fg = "#9effb4", bg = "#07230e" }, c = { fg = "#1f8a3a", bg = "#021006" } },
  command = { a = { fg = "#000802", bg = "#7fb0ff", gui = "bold" }, b = { fg = "#9effb4", bg = "#07230e" }, c = { fg = "#1f8a3a", bg = "#021006" } },
  terminal = { a = { fg = "#000802", bg = "#5fe8ff", gui = "bold" }, b = { fg = "#9effb4", bg = "#07230e" }, c = { fg = "#1f8a3a", bg = "#021006" } },
  inactive = { a = { fg = "#1f8a3a", bg = "#021006" }, b = { fg = "#1f8a3a", bg = "#021006" }, c = { fg = "#1f8a3a", bg = "#021006" } },
}
