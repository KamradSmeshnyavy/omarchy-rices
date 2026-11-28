-- Handheld Зелёный — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#9bbc0f", bg = "#306230", gui = "bold" }, b = { fg = "#0f380f", bg = "#8bac0f" }, c = { fg = "#234723", bg = "#93b40f" } },
  insert = { a = { fg = "#9bbc0f", bg = "#234723", gui = "bold" }, b = { fg = "#0f380f", bg = "#8bac0f" }, c = { fg = "#234723", bg = "#93b40f" } },
  visual = { a = { fg = "#9bbc0f", bg = "#0f380f", gui = "bold" }, b = { fg = "#0f380f", bg = "#8bac0f" }, c = { fg = "#234723", bg = "#93b40f" } },
  replace = { a = { fg = "#9bbc0f", bg = "#0f380f", gui = "bold" }, b = { fg = "#0f380f", bg = "#8bac0f" }, c = { fg = "#234723", bg = "#93b40f" } },
  command = { a = { fg = "#9bbc0f", bg = "#0f380f", gui = "bold" }, b = { fg = "#0f380f", bg = "#8bac0f" }, c = { fg = "#234723", bg = "#93b40f" } },
  terminal = { a = { fg = "#9bbc0f", bg = "#1b471b", gui = "bold" }, b = { fg = "#0f380f", bg = "#8bac0f" }, c = { fg = "#234723", bg = "#93b40f" } },
  inactive = { a = { fg = "#306230", bg = "#93b40f" }, b = { fg = "#306230", bg = "#93b40f" }, c = { fg = "#306230", bg = "#93b40f" } },
}
