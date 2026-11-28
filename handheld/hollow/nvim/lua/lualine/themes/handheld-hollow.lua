-- Handheld Hollow — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#fafbf6", bg = "#565a75", gui = "bold" }, b = { fg = "#0f0f1b", bg = "#c6b7be" }, c = { fg = "#565a75", bg = "#e0d9da" } },
  insert = { a = { fg = "#fafbf6", bg = "#565a75", gui = "bold" }, b = { fg = "#0f0f1b", bg = "#c6b7be" }, c = { fg = "#565a75", bg = "#e0d9da" } },
  visual = { a = { fg = "#fafbf6", bg = "#0f0f1b", gui = "bold" }, b = { fg = "#0f0f1b", bg = "#c6b7be" }, c = { fg = "#565a75", bg = "#e0d9da" } },
  replace = { a = { fg = "#fafbf6", bg = "#0f0f1b", gui = "bold" }, b = { fg = "#0f0f1b", bg = "#c6b7be" }, c = { fg = "#565a75", bg = "#e0d9da" } },
  command = { a = { fg = "#fafbf6", bg = "#0f0f1b", gui = "bold" }, b = { fg = "#0f0f1b", bg = "#c6b7be" }, c = { fg = "#565a75", bg = "#e0d9da" } },
  terminal = { a = { fg = "#fafbf6", bg = "#28293a", gui = "bold" }, b = { fg = "#0f0f1b", bg = "#c6b7be" }, c = { fg = "#565a75", bg = "#e0d9da" } },
  inactive = { a = { fg = "#565a75", bg = "#e0d9da" }, b = { fg = "#565a75", bg = "#e0d9da" }, c = { fg = "#565a75", bg = "#e0d9da" } },
}
