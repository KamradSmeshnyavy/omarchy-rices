-- Handheld Grapefruit — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#fff5dd", bg = "#b76591", gui = "bold" }, b = { fg = "#65296c", bg = "#f4b26b" }, c = { fg = "#a25980", bg = "#fad4a4" } },
  insert = { a = { fg = "#fff5dd", bg = "#a25980", gui = "bold" }, b = { fg = "#65296c", bg = "#f4b26b" }, c = { fg = "#a25980", bg = "#fad4a4" } },
  visual = { a = { fg = "#fff5dd", bg = "#65296c", gui = "bold" }, b = { fg = "#65296c", bg = "#f4b26b" }, c = { fg = "#a25980", bg = "#fad4a4" } },
  replace = { a = { fg = "#fff5dd", bg = "#65296c", gui = "bold" }, b = { fg = "#65296c", bg = "#f4b26b" }, c = { fg = "#a25980", bg = "#fad4a4" } },
  command = { a = { fg = "#fff5dd", bg = "#65296c", gui = "bold" }, b = { fg = "#65296c", bg = "#f4b26b" }, c = { fg = "#a25980", bg = "#fad4a4" } },
  terminal = { a = { fg = "#fff5dd", bg = "#823e79", gui = "bold" }, b = { fg = "#65296c", bg = "#f4b26b" }, c = { fg = "#a25980", bg = "#fad4a4" } },
  inactive = { a = { fg = "#b76591", bg = "#fad4a4" }, b = { fg = "#b76591", bg = "#fad4a4" }, c = { fg = "#b76591", bg = "#fad4a4" } },
}
