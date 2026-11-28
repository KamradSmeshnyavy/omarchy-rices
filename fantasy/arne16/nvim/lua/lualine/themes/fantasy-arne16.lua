-- Fantasy Arne 16 — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#ffffff", bg = "#be2633", gui = "bold" }, b = { fg = "#ffffff", bg = "#1b2632" }, c = { fg = "#9d9d9d", bg = "#10171e" } },
  insert = { a = { fg = "#000000", bg = "#44891a", gui = "bold" }, b = { fg = "#ffffff", bg = "#1b2632" }, c = { fg = "#9d9d9d", bg = "#10171e" } },
  visual = { a = { fg = "#000000", bg = "#e06f8b", gui = "bold" }, b = { fg = "#ffffff", bg = "#1b2632" }, c = { fg = "#9d9d9d", bg = "#10171e" } },
  replace = { a = { fg = "#000000", bg = "#c94b56", gui = "bold" }, b = { fg = "#ffffff", bg = "#1b2632" }, c = { fg = "#9d9d9d", bg = "#10171e" } },
  command = { a = { fg = "#000000", bg = "#f7e26b", gui = "bold" }, b = { fg = "#ffffff", bg = "#1b2632" }, c = { fg = "#9d9d9d", bg = "#10171e" } },
  terminal = { a = { fg = "#000000", bg = "#31a2f2", gui = "bold" }, b = { fg = "#ffffff", bg = "#1b2632" }, c = { fg = "#9d9d9d", bg = "#10171e" } },
  inactive = { a = { fg = "#9d9d9d", bg = "#10171e" }, b = { fg = "#9d9d9d", bg = "#10171e" }, c = { fg = "#9d9d9d", bg = "#10171e" } },
}
