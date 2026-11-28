-- Handheld Nintendo Gameboy (bgb) — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#e0f8d0", bg = "#346856", gui = "bold" }, b = { fg = "#081820", bg = "#88c070" }, c = { fg = "#346856", bg = "#b4dca0" } },
  insert = { a = { fg = "#e0f8d0", bg = "#346856", gui = "bold" }, b = { fg = "#081820", bg = "#88c070" }, c = { fg = "#346856", bg = "#b4dca0" } },
  visual = { a = { fg = "#e0f8d0", bg = "#081820", gui = "bold" }, b = { fg = "#081820", bg = "#88c070" }, c = { fg = "#346856", bg = "#b4dca0" } },
  replace = { a = { fg = "#e0f8d0", bg = "#081820", gui = "bold" }, b = { fg = "#081820", bg = "#88c070" }, c = { fg = "#346856", bg = "#b4dca0" } },
  command = { a = { fg = "#e0f8d0", bg = "#081820", gui = "bold" }, b = { fg = "#081820", bg = "#88c070" }, c = { fg = "#346856", bg = "#b4dca0" } },
  terminal = { a = { fg = "#e0f8d0", bg = "#173433", gui = "bold" }, b = { fg = "#081820", bg = "#88c070" }, c = { fg = "#346856", bg = "#b4dca0" } },
  inactive = { a = { fg = "#346856", bg = "#b4dca0" }, b = { fg = "#346856", bg = "#b4dca0" }, c = { fg = "#346856", bg = "#b4dca0" } },
}
