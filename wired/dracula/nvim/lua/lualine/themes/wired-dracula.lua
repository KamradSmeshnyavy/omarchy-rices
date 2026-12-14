-- Wired Dracula — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#282a36", bg = "#ff79c6", gui = "bold" }, b = { fg = "#f8f8f2", bg = "#343746" }, c = { fg = "#9da5c9", bg = "#2d2f3d" } },
  insert = { a = { fg = "#282a36", bg = "#f1fa8c", gui = "bold" }, b = { fg = "#f8f8f2", bg = "#343746" }, c = { fg = "#9da5c9", bg = "#2d2f3d" } },
  visual = { a = { fg = "#282a36", bg = "#ff79c6", gui = "bold" }, b = { fg = "#f8f8f2", bg = "#343746" }, c = { fg = "#9da5c9", bg = "#2d2f3d" } },
  replace = { a = { fg = "#282a36", bg = "#ff5555", gui = "bold" }, b = { fg = "#f8f8f2", bg = "#343746" }, c = { fg = "#9da5c9", bg = "#2d2f3d" } },
  command = { a = { fg = "#282a36", bg = "#8be9fd", gui = "bold" }, b = { fg = "#f8f8f2", bg = "#343746" }, c = { fg = "#9da5c9", bg = "#2d2f3d" } },
  terminal = { a = { fg = "#282a36", bg = "#50fa7b", gui = "bold" }, b = { fg = "#f8f8f2", bg = "#343746" }, c = { fg = "#9da5c9", bg = "#2d2f3d" } },
  inactive = { a = { fg = "#6272a4", bg = "#2d2f3d" }, b = { fg = "#6272a4", bg = "#2d2f3d" }, c = { fg = "#6272a4", bg = "#2d2f3d" } },
}
