-- Bruteon Dark Color — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#0f1417", bg = "#9ad5ee", gui = "bold" }, b = { fg = "#dfe3e7", bg = "#313435" }, c = { fg = "#858a8e", bg = "#1f272b" } },
  insert = { a = { fg = "#161e22", bg = "#eed89a", gui = "bold" }, b = { fg = "#dfe3e7", bg = "#313435" }, c = { fg = "#858a8e", bg = "#1f272b" } },
  visual = { a = { fg = "#0f1417", bg = "#9ad5ee", gui = "bold" }, b = { fg = "#dfe3e7", bg = "#313435" }, c = { fg = "#858a8e", bg = "#1f272b" } },
  replace = { a = { fg = "#161e22", bg = "#f7a197", gui = "bold" }, b = { fg = "#dfe3e7", bg = "#313435" }, c = { fg = "#858a8e", bg = "#1f272b" } },
  command = { a = { fg = "#161e22", bg = "#73c5e8", gui = "bold" }, b = { fg = "#dfe3e7", bg = "#313435" }, c = { fg = "#858a8e", bg = "#1f272b" } },
  terminal = { a = { fg = "#0f1417", bg = "#9ad5ee", gui = "bold" }, b = { fg = "#dfe3e7", bg = "#313435" }, c = { fg = "#858a8e", bg = "#1f272b" } },
  inactive = { a = { fg = "#858a8e", bg = "#1f272b" }, b = { fg = "#858a8e", bg = "#1f272b" }, c = { fg = "#858a8e", bg = "#1f272b" } },
}
