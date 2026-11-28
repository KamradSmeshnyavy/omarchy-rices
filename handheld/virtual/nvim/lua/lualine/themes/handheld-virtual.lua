-- Handheld Красный — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#0c0000", bg = "#b02b2b", gui = "bold" }, b = { fg = "#ff3030", bg = "#4a0000" }, c = { fg = "#c15a5a", bg = "#2b0000" } },
  insert = { a = { fg = "#0c0000", bg = "#c15a5a", gui = "bold" }, b = { fg = "#ff3030", bg = "#4a0000" }, c = { fg = "#c15a5a", bg = "#2b0000" } },
  visual = { a = { fg = "#0c0000", bg = "#ff3030", gui = "bold" }, b = { fg = "#ff3030", bg = "#4a0000" }, c = { fg = "#c15a5a", bg = "#2b0000" } },
  replace = { a = { fg = "#0c0000", bg = "#ff3030", gui = "bold" }, b = { fg = "#ff3030", bg = "#4a0000" }, c = { fg = "#c15a5a", bg = "#2b0000" } },
  command = { a = { fg = "#0c0000", bg = "#ff3030", gui = "bold" }, b = { fg = "#ff3030", bg = "#4a0000" }, c = { fg = "#c15a5a", bg = "#2b0000" } },
  terminal = { a = { fg = "#0c0000", bg = "#e23939", gui = "bold" }, b = { fg = "#ff3030", bg = "#4a0000" }, c = { fg = "#c15a5a", bg = "#2b0000" } },
  inactive = { a = { fg = "#b02b2b", bg = "#2b0000" }, b = { fg = "#b02b2b", bg = "#2b0000" }, c = { fg = "#b02b2b", bg = "#2b0000" } },
}
