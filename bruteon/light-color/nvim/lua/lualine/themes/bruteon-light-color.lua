-- Bruteon Color — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#19120c", bg = "#e6bda2", gui = "bold" }, b = { fg = "#19120c", bg = "#e0cfc3" }, c = { fg = "#6f6864", bg = "#efe0d6" } },
  insert = { a = { fg = "#f8f1ed", bg = "#2c558c", gui = "bold" }, b = { fg = "#19120c", bg = "#e0cfc3" }, c = { fg = "#6f6864", bg = "#efe0d6" } },
  visual = { a = { fg = "#f8f1ed", bg = "#8c522c", gui = "bold" }, b = { fg = "#19120c", bg = "#e0cfc3" }, c = { fg = "#6f6864", bg = "#efe0d6" } },
  replace = { a = { fg = "#f8f1ed", bg = "#8f382d", gui = "bold" }, b = { fg = "#19120c", bg = "#e0cfc3" }, c = { fg = "#6f6864", bg = "#efe0d6" } },
  command = { a = { fg = "#f8f1ed", bg = "#693e21", gui = "bold" }, b = { fg = "#19120c", bg = "#e0cfc3" }, c = { fg = "#6f6864", bg = "#efe0d6" } },
  terminal = { a = { fg = "#f8f1ed", bg = "#8c522c", gui = "bold" }, b = { fg = "#19120c", bg = "#e0cfc3" }, c = { fg = "#6f6864", bg = "#efe0d6" } },
  inactive = { a = { fg = "#7d7671", bg = "#efe0d6" }, b = { fg = "#7d7671", bg = "#efe0d6" }, c = { fg = "#7d7671", bg = "#efe0d6" } },
}
