-- HEX Blue Team — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#040a12", bg = "#3d8bff", gui = "bold" }, b = { fg = "#d6e5f5", bg = "#12253d" }, c = { fg = "#61809f", bg = "#0a1422" } },
  insert = { a = { fg = "#040a12", bg = "#91bcfa", gui = "bold" }, b = { fg = "#d6e5f5", bg = "#12253d" }, c = { fg = "#61809f", bg = "#0a1422" } },
  visual = { a = { fg = "#040a12", bg = "#4a87dd", gui = "bold" }, b = { fg = "#d6e5f5", bg = "#12253d" }, c = { fg = "#61809f", bg = "#0a1422" } },
  replace = { a = { fg = "#040a12", bg = "#ff5f6d", gui = "bold" }, b = { fg = "#d6e5f5", bg = "#12253d" }, c = { fg = "#61809f", bg = "#0a1422" } },
  command = { a = { fg = "#040a12", bg = "#6ba6fc", gui = "bold" }, b = { fg = "#d6e5f5", bg = "#12253d" }, c = { fg = "#61809f", bg = "#0a1422" } },
  terminal = { a = { fg = "#040a12", bg = "#f3f8ff", gui = "bold" }, b = { fg = "#d6e5f5", bg = "#12253d" }, c = { fg = "#61809f", bg = "#0a1422" } },
  inactive = { a = { fg = "#61809f", bg = "#0a1422" }, b = { fg = "#61809f", bg = "#0a1422" }, c = { fg = "#61809f", bg = "#0a1422" } },
}
