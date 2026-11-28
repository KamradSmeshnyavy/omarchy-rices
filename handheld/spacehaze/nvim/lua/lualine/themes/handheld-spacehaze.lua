-- Handheld SpaceHaze — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#f8e3c4", bg = "#6b1fb1", gui = "bold" }, b = { fg = "#0b0630", bg = "#cc3495" }, c = { fg = "#6b1fb1", bg = "#e28cac" } },
  insert = { a = { fg = "#f8e3c4", bg = "#6b1fb1", gui = "bold" }, b = { fg = "#0b0630", bg = "#cc3495" }, c = { fg = "#6b1fb1", bg = "#e28cac" } },
  visual = { a = { fg = "#f8e3c4", bg = "#0b0630", gui = "bold" }, b = { fg = "#0b0630", bg = "#cc3495" }, c = { fg = "#6b1fb1", bg = "#e28cac" } },
  replace = { a = { fg = "#f8e3c4", bg = "#0b0630", gui = "bold" }, b = { fg = "#0b0630", bg = "#cc3495" }, c = { fg = "#6b1fb1", bg = "#e28cac" } },
  command = { a = { fg = "#f8e3c4", bg = "#0b0630", gui = "bold" }, b = { fg = "#0b0630", bg = "#cc3495" }, c = { fg = "#6b1fb1", bg = "#e28cac" } },
  terminal = { a = { fg = "#f8e3c4", bg = "#2d0f5d", gui = "bold" }, b = { fg = "#0b0630", bg = "#cc3495" }, c = { fg = "#6b1fb1", bg = "#e28cac" } },
  inactive = { a = { fg = "#6b1fb1", bg = "#e28cac" }, b = { fg = "#6b1fb1", bg = "#e28cac" }, c = { fg = "#6b1fb1", bg = "#e28cac" } },
}
