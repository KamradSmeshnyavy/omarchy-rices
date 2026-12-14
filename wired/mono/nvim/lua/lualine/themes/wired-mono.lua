-- Wired Mono — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#141414", bg = "#e6e6e6", gui = "bold" }, b = { fg = "#d8d8d8", bg = "#242424" }, c = { fg = "#8a8a8a", bg = "#1b1b1b" } },
  insert = { a = { fg = "#141414", bg = "#a8a8a8", gui = "bold" }, b = { fg = "#d8d8d8", bg = "#242424" }, c = { fg = "#8a8a8a", bg = "#1b1b1b" } },
  visual = { a = { fg = "#141414", bg = "#e6e6e6", gui = "bold" }, b = { fg = "#d8d8d8", bg = "#242424" }, c = { fg = "#8a8a8a", bg = "#1b1b1b" } },
  replace = { a = { fg = "#141414", bg = "#c8c8c8", gui = "bold" }, b = { fg = "#d8d8d8", bg = "#242424" }, c = { fg = "#8a8a8a", bg = "#1b1b1b" } },
  command = { a = { fg = "#141414", bg = "#c8c8c8", gui = "bold" }, b = { fg = "#d8d8d8", bg = "#242424" }, c = { fg = "#8a8a8a", bg = "#1b1b1b" } },
  terminal = { a = { fg = "#141414", bg = "#ffffff", gui = "bold" }, b = { fg = "#d8d8d8", bg = "#242424" }, c = { fg = "#8a8a8a", bg = "#1b1b1b" } },
  inactive = { a = { fg = "#666666", bg = "#1b1b1b" }, b = { fg = "#666666", bg = "#1b1b1b" }, c = { fg = "#666666", bg = "#1b1b1b" } },
}
