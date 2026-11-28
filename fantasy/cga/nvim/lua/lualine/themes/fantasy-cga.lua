-- Fantasy CGA 16 — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#000000", bg = "#ff5555", gui = "bold" }, b = { fg = "#ffffff", bg = "#0000aa" }, c = { fg = "#7a7a7a", bg = "#000066" } },
  insert = { a = { fg = "#000000", bg = "#55ff55", gui = "bold" }, b = { fg = "#ffffff", bg = "#0000aa" }, c = { fg = "#7a7a7a", bg = "#000066" } },
  visual = { a = { fg = "#000000", bg = "#ff55ff", gui = "bold" }, b = { fg = "#ffffff", bg = "#0000aa" }, c = { fg = "#7a7a7a", bg = "#000066" } },
  replace = { a = { fg = "#000000", bg = "#ff5555", gui = "bold" }, b = { fg = "#ffffff", bg = "#0000aa" }, c = { fg = "#7a7a7a", bg = "#000066" } },
  command = { a = { fg = "#000000", bg = "#ffff55", gui = "bold" }, b = { fg = "#ffffff", bg = "#0000aa" }, c = { fg = "#7a7a7a", bg = "#000066" } },
  terminal = { a = { fg = "#000000", bg = "#5f5fff", gui = "bold" }, b = { fg = "#ffffff", bg = "#0000aa" }, c = { fg = "#7a7a7a", bg = "#000066" } },
  inactive = { a = { fg = "#5f5f5f", bg = "#000066" }, b = { fg = "#5f5f5f", bg = "#000066" }, c = { fg = "#5f5f5f", bg = "#000066" } },
}
