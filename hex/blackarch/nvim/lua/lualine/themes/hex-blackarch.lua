-- HEX BlackArch — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#000000", bg = "#36a3d9", gui = "bold" }, b = { fg = "#e6e1cf", bg = "#15191f" }, c = { fg = "#6e757e", bg = "#0a0c0f" } },
  insert = { a = { fg = "#000000", bg = "#97c5d4", gui = "bold" }, b = { fg = "#e6e1cf", bg = "#15191f" }, c = { fg = "#6e757e", bg = "#0a0c0f" } },
  visual = { a = { fg = "#000000", bg = "#4a93b9", gui = "bold" }, b = { fg = "#e6e1cf", bg = "#15191f" }, c = { fg = "#6e757e", bg = "#0a0c0f" } },
  replace = { a = { fg = "#000000", bg = "#f07178", gui = "bold" }, b = { fg = "#e6e1cf", bg = "#15191f" }, c = { fg = "#6e757e", bg = "#0a0c0f" } },
  command = { a = { fg = "#000000", bg = "#6bb6d6", gui = "bold" }, b = { fg = "#e6e1cf", bg = "#15191f" }, c = { fg = "#6e757e", bg = "#0a0c0f" } },
  terminal = { a = { fg = "#000000", bg = "#ffffff", gui = "bold" }, b = { fg = "#e6e1cf", bg = "#15191f" }, c = { fg = "#6e757e", bg = "#0a0c0f" } },
  inactive = { a = { fg = "#6e757e", bg = "#0a0c0f" }, b = { fg = "#6e757e", bg = "#0a0c0f" }, c = { fg = "#6e757e", bg = "#0a0c0f" } },
}
