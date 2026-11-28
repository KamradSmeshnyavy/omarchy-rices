-- Handheld AYY4 — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#f1f2da", bg = "#d46363", gui = "bold" }, b = { fg = "#00303b", bg = "#ffce96" }, c = { fg = "#a54d4d", bg = "#f8e0b8" } },
  insert = { a = { fg = "#f1f2da", bg = "#a54d4d", gui = "bold" }, b = { fg = "#00303b", bg = "#ffce96" }, c = { fg = "#a54d4d", bg = "#f8e0b8" } },
  visual = { a = { fg = "#f1f2da", bg = "#00303b", gui = "bold" }, b = { fg = "#00303b", bg = "#ffce96" }, c = { fg = "#a54d4d", bg = "#f8e0b8" } },
  replace = { a = { fg = "#f1f2da", bg = "#00303b", gui = "bold" }, b = { fg = "#00303b", bg = "#ffce96" }, c = { fg = "#a54d4d", bg = "#f8e0b8" } },
  command = { a = { fg = "#f1f2da", bg = "#00303b", gui = "bold" }, b = { fg = "#00303b", bg = "#ffce96" }, c = { fg = "#a54d4d", bg = "#f8e0b8" } },
  terminal = { a = { fg = "#f1f2da", bg = "#594950", gui = "bold" }, b = { fg = "#00303b", bg = "#ffce96" }, c = { fg = "#a54d4d", bg = "#f8e0b8" } },
  inactive = { a = { fg = "#d46363", bg = "#f8e0b8" }, b = { fg = "#d46363", bg = "#f8e0b8" }, c = { fg = "#d46363", bg = "#f8e0b8" } },
}
