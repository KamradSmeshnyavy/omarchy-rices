-- Handheld Серый — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#c5cba8", bg = "#4e5340", gui = "bold" }, b = { fg = "#222420", bg = "#8b9474" }, c = { fg = "#4e5340", bg = "#a8b08e" } },
  insert = { a = { fg = "#c5cba8", bg = "#4e5340", gui = "bold" }, b = { fg = "#222420", bg = "#8b9474" }, c = { fg = "#4e5340", bg = "#a8b08e" } },
  visual = { a = { fg = "#c5cba8", bg = "#222420", gui = "bold" }, b = { fg = "#222420", bg = "#8b9474" }, c = { fg = "#4e5340", bg = "#a8b08e" } },
  replace = { a = { fg = "#c5cba8", bg = "#222420", gui = "bold" }, b = { fg = "#222420", bg = "#8b9474" }, c = { fg = "#4e5340", bg = "#a8b08e" } },
  command = { a = { fg = "#c5cba8", bg = "#222420", gui = "bold" }, b = { fg = "#222420", bg = "#8b9474" }, c = { fg = "#4e5340", bg = "#a8b08e" } },
  terminal = { a = { fg = "#c5cba8", bg = "#31342b", gui = "bold" }, b = { fg = "#222420", bg = "#8b9474" }, c = { fg = "#4e5340", bg = "#a8b08e" } },
  inactive = { a = { fg = "#4e5340", bg = "#a8b08e" }, b = { fg = "#4e5340", bg = "#a8b08e" }, c = { fg = "#4e5340", bg = "#a8b08e" } },
}
