-- Handheld Lava-GB — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#ff8e80", bg = "#4a2480", gui = "bold" }, b = { fg = "#051f39", bg = "#c53a9d" }, c = { fg = "#4a2480", bg = "#e2648e" } },
  insert = { a = { fg = "#ff8e80", bg = "#4a2480", gui = "bold" }, b = { fg = "#051f39", bg = "#c53a9d" }, c = { fg = "#4a2480", bg = "#e2648e" } },
  visual = { a = { fg = "#ff8e80", bg = "#051f39", gui = "bold" }, b = { fg = "#051f39", bg = "#c53a9d" }, c = { fg = "#4a2480", bg = "#e2648e" } },
  replace = { a = { fg = "#ff8e80", bg = "#051f39", gui = "bold" }, b = { fg = "#051f39", bg = "#c53a9d" }, c = { fg = "#4a2480", bg = "#e2648e" } },
  command = { a = { fg = "#ff8e80", bg = "#051f39", gui = "bold" }, b = { fg = "#051f39", bg = "#c53a9d" }, c = { fg = "#4a2480", bg = "#e2648e" } },
  terminal = { a = { fg = "#ff8e80", bg = "#1d2152", gui = "bold" }, b = { fg = "#051f39", bg = "#c53a9d" }, c = { fg = "#4a2480", bg = "#e2648e" } },
  inactive = { a = { fg = "#4a2480", bg = "#e2648e" }, b = { fg = "#4a2480", bg = "#e2648e" }, c = { fg = "#4a2480", bg = "#e2648e" } },
}
