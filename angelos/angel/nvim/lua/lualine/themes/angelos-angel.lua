-- AngelOS Angel — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#ffffff", bg = "#fb407f", gui = "bold" }, b = { fg = "#17141f", bg = "#efe5cc" }, c = { fg = "#5d5666", bg = "#efe5cc" } },
  insert = { a = { fg = "#fbf5e6", bg = "#137a52", gui = "bold" }, b = { fg = "#17141f", bg = "#efe5cc" }, c = { fg = "#5d5666", bg = "#efe5cc" } },
  visual = { a = { fg = "#fbf5e6", bg = "#d32d55", gui = "bold" }, b = { fg = "#17141f", bg = "#efe5cc" }, c = { fg = "#5d5666", bg = "#efe5cc" } },
  replace = { a = { fg = "#fbf5e6", bg = "#c8264b", gui = "bold" }, b = { fg = "#17141f", bg = "#efe5cc" }, c = { fg = "#5d5666", bg = "#efe5cc" } },
  command = { a = { fg = "#fbf5e6", bg = "#7b4fc9", gui = "bold" }, b = { fg = "#17141f", bg = "#efe5cc" }, c = { fg = "#5d5666", bg = "#efe5cc" } },
  terminal = { a = { fg = "#fbf5e6", bg = "#7d5cc4", gui = "bold" }, b = { fg = "#17141f", bg = "#efe5cc" }, c = { fg = "#5d5666", bg = "#efe5cc" } },
  inactive = { a = { fg = "#8c868c", bg = "#efe5cc" }, b = { fg = "#8c868c", bg = "#efe5cc" }, c = { fg = "#8c868c", bg = "#efe5cc" } },
}
