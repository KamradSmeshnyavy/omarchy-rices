-- Mono — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#1e1e20", bg = "#dcdcde", gui = "bold" }, b = { fg = "#bebec0", bg = "#323234" }, c = { fg = "#8a8a8c", bg = "#262628" } },
  insert = { a = { fg = "#1e1e20", bg = "#a6a6a8", gui = "bold" }, b = { fg = "#bebec0", bg = "#323234" }, c = { fg = "#8a8a8c", bg = "#262628" } },
  visual = { a = { fg = "#1e1e20", bg = "#f0f0f2", gui = "bold" }, b = { fg = "#bebec0", bg = "#323234" }, c = { fg = "#8a8a8c", bg = "#262628" } },
  replace = { a = { fg = "#1e1e20", bg = "#ffffff", gui = "bold" }, b = { fg = "#bebec0", bg = "#323234" }, c = { fg = "#8a8a8c", bg = "#262628" } },
  command = { a = { fg = "#1e1e20", bg = "#c8c8ca", gui = "bold" }, b = { fg = "#bebec0", bg = "#323234" }, c = { fg = "#8a8a8c", bg = "#262628" } },
  terminal = { a = { fg = "#1e1e20", bg = "#ffffff", gui = "bold" }, b = { fg = "#bebec0", bg = "#323234" }, c = { fg = "#8a8a8c", bg = "#262628" } },
  inactive = { a = { fg = "#6d6d6f", bg = "#262628" }, b = { fg = "#6d6d6f", bg = "#262628" }, c = { fg = "#6d6d6f", bg = "#262628" } },
}
