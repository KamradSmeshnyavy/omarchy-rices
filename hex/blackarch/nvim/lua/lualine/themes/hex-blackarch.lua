-- HEX BlackArch — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#000000", bg = "#36a3d9", gui = "bold" }, b = { fg = "#e6e1cf", bg = "#15191f" }, c = { fg = "#6e757e", bg = "#0a0c0f" } },
  insert = { a = { fg = "#000000", bg = "#b8cc52", gui = "bold" }, b = { fg = "#e6e1cf", bg = "#15191f" }, c = { fg = "#6e757e", bg = "#0a0c0f" } },
  visual = { a = { fg = "#000000", bg = "#f07178", gui = "bold" }, b = { fg = "#e6e1cf", bg = "#15191f" }, c = { fg = "#6e757e", bg = "#0a0c0f" } },
  replace = { a = { fg = "#000000", bg = "#f07178", gui = "bold" }, b = { fg = "#e6e1cf", bg = "#15191f" }, c = { fg = "#6e757e", bg = "#0a0c0f" } },
  command = { a = { fg = "#000000", bg = "#4fb4e6", gui = "bold" }, b = { fg = "#e6e1cf", bg = "#15191f" }, c = { fg = "#6e757e", bg = "#0a0c0f" } },
  terminal = { a = { fg = "#000000", bg = "#ffcb6b", gui = "bold" }, b = { fg = "#e6e1cf", bg = "#15191f" }, c = { fg = "#6e757e", bg = "#0a0c0f" } },
  inactive = { a = { fg = "#6e757e", bg = "#0a0c0f" }, b = { fg = "#6e757e", bg = "#0a0c0f" }, c = { fg = "#6e757e", bg = "#0a0c0f" } },
}
