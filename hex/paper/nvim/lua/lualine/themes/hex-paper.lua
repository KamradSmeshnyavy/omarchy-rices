-- HEX Paper — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#f3efe4", bg = "#17703a", gui = "bold" }, b = { fg = "#1c1b17", bg = "#d8d0bc" }, c = { fg = "#6d6858", bg = "#e9e3d3" } },
  insert = { a = { fg = "#f3efe4", bg = "#1a4127", gui = "bold" }, b = { fg = "#1c1b17", bg = "#d8d0bc" }, c = { fg = "#6d6858", bg = "#e9e3d3" } },
  visual = { a = { fg = "#f3efe4", bg = "#356d44", gui = "bold" }, b = { fg = "#1c1b17", bg = "#d8d0bc" }, c = { fg = "#6d6858", bg = "#e9e3d3" } },
  replace = { a = { fg = "#f3efe4", bg = "#b3261e", gui = "bold" }, b = { fg = "#1c1b17", bg = "#d8d0bc" }, c = { fg = "#6d6858", bg = "#e9e3d3" } },
  command = { a = { fg = "#f3efe4", bg = "#185630", gui = "bold" }, b = { fg = "#1c1b17", bg = "#d8d0bc" }, c = { fg = "#6d6858", bg = "#e9e3d3" } },
  terminal = { a = { fg = "#f3efe4", bg = "#000000", gui = "bold" }, b = { fg = "#1c1b17", bg = "#d8d0bc" }, c = { fg = "#6d6858", bg = "#e9e3d3" } },
  inactive = { a = { fg = "#6d6858", bg = "#e9e3d3" }, b = { fg = "#6d6858", bg = "#e9e3d3" }, c = { fg = "#6d6858", bg = "#e9e3d3" } },
}
