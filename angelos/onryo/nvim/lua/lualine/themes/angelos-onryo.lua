-- AngelOS Onryō — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#07090e", bg = "#5ad0ff", gui = "bold" }, b = { fg = "#d8e4ec", bg = "#182030" }, c = { fg = "#7f93a3", bg = "#10141c" } },
  insert = { a = { fg = "#07090e", bg = "#4a8a7a", gui = "bold" }, b = { fg = "#d8e4ec", bg = "#182030" }, c = { fg = "#7f93a3", bg = "#10141c" } },
  visual = { a = { fg = "#07090e", bg = "#9c727c", gui = "bold" }, b = { fg = "#d8e4ec", bg = "#182030" }, c = { fg = "#7f93a3", bg = "#10141c" } },
  replace = { a = { fg = "#07090e", bg = "#986c77", gui = "bold" }, b = { fg = "#d8e4ec", bg = "#182030" }, c = { fg = "#7f93a3", bg = "#10141c" } },
  command = { a = { fg = "#07090e", bg = "#5180c7", gui = "bold" }, b = { fg = "#d8e4ec", bg = "#182030" }, c = { fg = "#7f93a3", bg = "#10141c" } },
  terminal = { a = { fg = "#07090e", bg = "#8fe3ff", gui = "bold" }, b = { fg = "#d8e4ec", bg = "#182030" }, c = { fg = "#7f93a3", bg = "#10141c" } },
  inactive = { a = { fg = "#5b6a76", bg = "#10141c" }, b = { fg = "#5b6a76", bg = "#10141c" }, c = { fg = "#5b6a76", bg = "#10141c" } },
}
