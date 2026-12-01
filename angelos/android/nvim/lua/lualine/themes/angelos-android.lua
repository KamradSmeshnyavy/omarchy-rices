-- AngelOS Android — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#ffffff", bg = "#1b95c6", gui = "bold" }, b = { fg = "#1b2233", bg = "#dfe6f2" }, c = { fg = "#5f6b85", bg = "#dfe6f2" } },
  insert = { a = { fg = "#f7f9fd", bg = "#197b56", gui = "bold" }, b = { fg = "#1b2233", bg = "#dfe6f2" }, c = { fg = "#5f6b85", bg = "#dfe6f2" } },
  visual = { a = { fg = "#f7f9fd", bg = "#be294c", gui = "bold" }, b = { fg = "#1b2233", bg = "#dfe6f2" }, c = { fg = "#5f6b85", bg = "#dfe6f2" } },
  replace = { a = { fg = "#f7f9fd", bg = "#d32d55", gui = "bold" }, b = { fg = "#1b2233", bg = "#dfe6f2" }, c = { fg = "#5f6b85", bg = "#dfe6f2" } },
  command = { a = { fg = "#f7f9fd", bg = "#c42d82", gui = "bold" }, b = { fg = "#1b2233", bg = "#dfe6f2" }, c = { fg = "#5f6b85", bg = "#dfe6f2" } },
  terminal = { a = { fg = "#f7f9fd", bg = "#5565d3", gui = "bold" }, b = { fg = "#1b2233", bg = "#dfe6f2" }, c = { fg = "#5f6b85", bg = "#dfe6f2" } },
  inactive = { a = { fg = "#858d9f", bg = "#dfe6f2" }, b = { fg = "#858d9f", bg = "#dfe6f2" }, c = { fg = "#858d9f", bg = "#dfe6f2" } },
}
