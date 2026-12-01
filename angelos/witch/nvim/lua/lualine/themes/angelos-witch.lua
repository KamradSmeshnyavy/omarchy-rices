-- AngelOS Witch — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#1d1430", bg = "#b06cff", gui = "bold" }, b = { fg = "#f1e6ff", bg = "#36265a" }, c = { fg = "#a991c9", bg = "#2a1d44" } },
  insert = { a = { fg = "#1d1430", bg = "#3fae6a", gui = "bold" }, b = { fg = "#f1e6ff", bg = "#36265a" }, c = { fg = "#a991c9", bg = "#2a1d44" } },
  visual = { a = { fg = "#1d1430", bg = "#ff8392", gui = "bold" }, b = { fg = "#f1e6ff", bg = "#36265a" }, c = { fg = "#a991c9", bg = "#2a1d44" } },
  replace = { a = { fg = "#1d1430", bg = "#ff5a6e", gui = "bold" }, b = { fg = "#f1e6ff", bg = "#36265a" }, c = { fg = "#a991c9", bg = "#2a1d44" } },
  command = { a = { fg = "#1d1430", bg = "#5ac8e0", gui = "bold" }, b = { fg = "#f1e6ff", bg = "#36265a" }, c = { fg = "#a991c9", bg = "#2a1d44" } },
  terminal = { a = { fg = "#1d1430", bg = "#ff8fd0", gui = "bold" }, b = { fg = "#f1e6ff", bg = "#36265a" }, c = { fg = "#a991c9", bg = "#2a1d44" } },
  inactive = { a = { fg = "#7f6c9b", bg = "#2a1d44" }, b = { fg = "#7f6c9b", bg = "#2a1d44" }, c = { fg = "#7f6c9b", bg = "#2a1d44" } },
}
