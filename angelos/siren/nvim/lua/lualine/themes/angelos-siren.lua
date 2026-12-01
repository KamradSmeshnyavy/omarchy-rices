-- AngelOS Siren — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#040814", bg = "#7fffe0", gui = "bold" }, b = { fg = "#cfe6ff", bg = "#111c38" }, c = { fg = "#6f8aa8", bg = "#0a1226" } },
  insert = { a = { fg = "#040814", bg = "#39c0a8", gui = "bold" }, b = { fg = "#cfe6ff", bg = "#111c38" }, c = { fg = "#6f8aa8", bg = "#0a1226" } },
  visual = { a = { fg = "#040814", bg = "#5f7ba7", gui = "bold" }, b = { fg = "#cfe6ff", bg = "#111c38" }, c = { fg = "#6f8aa8", bg = "#0a1226" } },
  replace = { a = { fg = "#040814", bg = "#637ea9", gui = "bold" }, b = { fg = "#cfe6ff", bg = "#111c38" }, c = { fg = "#6f8aa8", bg = "#0a1226" } },
  command = { a = { fg = "#040814", bg = "#5180ab", gui = "bold" }, b = { fg = "#cfe6ff", bg = "#111c38" }, c = { fg = "#6f8aa8", bg = "#0a1226" } },
  terminal = { a = { fg = "#040814", bg = "#39c0a8", gui = "bold" }, b = { fg = "#cfe6ff", bg = "#111c38" }, c = { fg = "#6f8aa8", bg = "#0a1226" } },
  inactive = { a = { fg = "#4f637c", bg = "#0a1226" }, b = { fg = "#4f637c", bg = "#0a1226" }, c = { fg = "#4f637c", bg = "#0a1226" } },
}
