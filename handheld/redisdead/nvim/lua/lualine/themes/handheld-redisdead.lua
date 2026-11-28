-- Handheld Red is Dead — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#fffcfe", bg = "#860020", gui = "bold" }, b = { fg = "#11070a", bg = "#ff0015" }, c = { fg = "#860020", bg = "#ff7e8a" } },
  insert = { a = { fg = "#fffcfe", bg = "#860020", gui = "bold" }, b = { fg = "#11070a", bg = "#ff0015" }, c = { fg = "#860020", bg = "#ff7e8a" } },
  visual = { a = { fg = "#fffcfe", bg = "#11070a", gui = "bold" }, b = { fg = "#11070a", bg = "#ff0015" }, c = { fg = "#860020", bg = "#ff7e8a" } },
  replace = { a = { fg = "#fffcfe", bg = "#11070a", gui = "bold" }, b = { fg = "#11070a", bg = "#ff0015" }, c = { fg = "#860020", bg = "#ff7e8a" } },
  command = { a = { fg = "#fffcfe", bg = "#11070a", gui = "bold" }, b = { fg = "#11070a", bg = "#ff0015" }, c = { fg = "#860020", bg = "#ff7e8a" } },
  terminal = { a = { fg = "#fffcfe", bg = "#3a0512", gui = "bold" }, b = { fg = "#11070a", bg = "#ff0015" }, c = { fg = "#860020", bg = "#ff7e8a" } },
  inactive = { a = { fg = "#860020", bg = "#ff7e8a" }, b = { fg = "#860020", bg = "#ff7e8a" }, c = { fg = "#860020", bg = "#ff7e8a" } },
}
