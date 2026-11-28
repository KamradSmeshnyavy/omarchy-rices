-- Handheld Coldfire GB — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#f6c6a8", bg = "#5b768d", gui = "bold" }, b = { fg = "#46425e", bg = "#d17c7c" }, c = { fg = "#435668", bg = "#e4a192" } },
  insert = { a = { fg = "#f6c6a8", bg = "#435668", gui = "bold" }, b = { fg = "#46425e", bg = "#d17c7c" }, c = { fg = "#435668", bg = "#e4a192" } },
  visual = { a = { fg = "#f6c6a8", bg = "#46425e", gui = "bold" }, b = { fg = "#46425e", bg = "#d17c7c" }, c = { fg = "#435668", bg = "#e4a192" } },
  replace = { a = { fg = "#f6c6a8", bg = "#46425e", gui = "bold" }, b = { fg = "#46425e", bg = "#d17c7c" }, c = { fg = "#435668", bg = "#e4a192" } },
  command = { a = { fg = "#f6c6a8", bg = "#46425e", gui = "bold" }, b = { fg = "#46425e", bg = "#d17c7c" }, c = { fg = "#435668", bg = "#e4a192" } },
  terminal = { a = { fg = "#f6c6a8", bg = "#4d546e", gui = "bold" }, b = { fg = "#46425e", bg = "#d17c7c" }, c = { fg = "#435668", bg = "#e4a192" } },
  inactive = { a = { fg = "#5b768d", bg = "#e4a192" }, b = { fg = "#5b768d", bg = "#e4a192" }, c = { fg = "#5b768d", bg = "#e4a192" } },
}
