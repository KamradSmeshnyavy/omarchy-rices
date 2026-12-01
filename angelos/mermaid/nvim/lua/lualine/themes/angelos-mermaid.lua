-- AngelOS Mermaid — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#ffffff", bg = "#e0466e", gui = "bold" }, b = { fg = "#123238", bg = "#cfeceb" }, c = { fg = "#4f7a80", bg = "#cfeceb" } },
  insert = { a = { fg = "#f2fbfa", bg = "#1d8264", gui = "bold" }, b = { fg = "#123238", bg = "#cfeceb" }, c = { fg = "#4f7a80", bg = "#cfeceb" } },
  visual = { a = { fg = "#f2fbfa", bg = "#b2324c", gui = "bold" }, b = { fg = "#123238", bg = "#cfeceb" }, c = { fg = "#4f7a80", bg = "#cfeceb" } },
  replace = { a = { fg = "#f2fbfa", bg = "#c53755", gui = "bold" }, b = { fg = "#123238", bg = "#cfeceb" }, c = { fg = "#4f7a80", bg = "#cfeceb" } },
  command = { a = { fg = "#f2fbfa", bg = "#2a5fc6", gui = "bold" }, b = { fg = "#123238", bg = "#cfeceb" }, c = { fg = "#4f7a80", bg = "#cfeceb" } },
  terminal = { a = { fg = "#f2fbfa", bg = "#237a93", gui = "bold" }, b = { fg = "#123238", bg = "#cfeceb" }, c = { fg = "#4f7a80", bg = "#cfeceb" } },
  inactive = { a = { fg = "#718e92", bg = "#cfeceb" }, b = { fg = "#718e92", bg = "#cfeceb" }, c = { fg = "#718e92", bg = "#cfeceb" } },
}
