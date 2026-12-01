-- AngelOS Overdose — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#1a0f24", bg = "#ff2e7e", gui = "bold" }, b = { fg = "#ffe1f1", bg = "#2f1a42" }, c = { fg = "#a987b8", bg = "#241432" } },
  insert = { a = { fg = "#1a0f24", bg = "#57e3a2", gui = "bold" }, b = { fg = "#ffe1f1", bg = "#2f1a42" }, c = { fg = "#a987b8", bg = "#241432" } },
  visual = { a = { fg = "#1a0f24", bg = "#ff7a93", gui = "bold" }, b = { fg = "#ffe1f1", bg = "#2f1a42" }, c = { fg = "#a987b8", bg = "#241432" } },
  replace = { a = { fg = "#1a0f24", bg = "#ff4f6d", gui = "bold" }, b = { fg = "#ffe1f1", bg = "#2f1a42" }, c = { fg = "#a987b8", bg = "#241432" } },
  command = { a = { fg = "#1a0f24", bg = "#b36bff", gui = "bold" }, b = { fg = "#ffe1f1", bg = "#2f1a42" }, c = { fg = "#a987b8", bg = "#241432" } },
  terminal = { a = { fg = "#1a0f24", bg = "#a57cff", gui = "bold" }, b = { fg = "#ffe1f1", bg = "#2f1a42" }, c = { fg = "#a987b8", bg = "#241432" } },
  inactive = { a = { fg = "#7e638c", bg = "#241432" }, b = { fg = "#7e638c", bg = "#241432" }, c = { fg = "#7e638c", bg = "#241432" } },
}
