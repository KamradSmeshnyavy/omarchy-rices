-- Handheld Wish GB — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#8be5ff", bg = "#7550e8", gui = "bold" }, b = { fg = "#622e4c", bg = "#608fcf" }, c = { fg = "#6142c1", bg = "#76bae7" } },
  insert = { a = { fg = "#8be5ff", bg = "#6142c1", gui = "bold" }, b = { fg = "#622e4c", bg = "#608fcf" }, c = { fg = "#6142c1", bg = "#76bae7" } },
  visual = { a = { fg = "#8be5ff", bg = "#622e4c", gui = "bold" }, b = { fg = "#622e4c", bg = "#608fcf" }, c = { fg = "#6142c1", bg = "#76bae7" } },
  replace = { a = { fg = "#8be5ff", bg = "#622e4c", gui = "bold" }, b = { fg = "#622e4c", bg = "#608fcf" }, c = { fg = "#6142c1", bg = "#76bae7" } },
  command = { a = { fg = "#8be5ff", bg = "#622e4c", gui = "bold" }, b = { fg = "#622e4c", bg = "#608fcf" }, c = { fg = "#6142c1", bg = "#76bae7" } },
  terminal = { a = { fg = "#8be5ff", bg = "#693a83", gui = "bold" }, b = { fg = "#622e4c", bg = "#608fcf" }, c = { fg = "#6142c1", bg = "#76bae7" } },
  inactive = { a = { fg = "#7550e8", bg = "#76bae7" }, b = { fg = "#7550e8", bg = "#76bae7" }, c = { fg = "#7550e8", bg = "#76bae7" } },
}
