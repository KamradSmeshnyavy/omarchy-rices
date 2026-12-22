-- HEX Netrunner — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#08080d", bg = "#fcee0a", gui = "bold" }, b = { fg = "#e6f1f1", bg = "#1e1e2b" }, c = { fg = "#767a8b", bg = "#11111a" } },
  insert = { a = { fg = "#08080d", bg = "#b6f06a", gui = "bold" }, b = { fg = "#e6f1f1", bg = "#1e1e2b" }, c = { fg = "#767a8b", bg = "#11111a" } },
  visual = { a = { fg = "#08080d", bg = "#d58cff", gui = "bold" }, b = { fg = "#e6f1f1", bg = "#1e1e2b" }, c = { fg = "#767a8b", bg = "#11111a" } },
  replace = { a = { fg = "#08080d", bg = "#ff2a55", gui = "bold" }, b = { fg = "#e6f1f1", bg = "#1e1e2b" }, c = { fg = "#767a8b", bg = "#11111a" } },
  command = { a = { fg = "#08080d", bg = "#fcee0a", gui = "bold" }, b = { fg = "#e6f1f1", bg = "#1e1e2b" }, c = { fg = "#767a8b", bg = "#11111a" } },
  terminal = { a = { fg = "#08080d", bg = "#4deeff", gui = "bold" }, b = { fg = "#e6f1f1", bg = "#1e1e2b" }, c = { fg = "#767a8b", bg = "#11111a" } },
  inactive = { a = { fg = "#6f7385", bg = "#11111a" }, b = { fg = "#6f7385", bg = "#11111a" }, c = { fg = "#6f7385", bg = "#11111a" } },
}
