-- Wired Everforest — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#2d353b", bg = "#a7c080", gui = "bold" }, b = { fg = "#d3c6aa", bg = "#3d484d" }, c = { fg = "#9da9a0", bg = "#343f44" } },
  insert = { a = { fg = "#2d353b", bg = "#83c092", gui = "bold" }, b = { fg = "#d3c6aa", bg = "#3d484d" }, c = { fg = "#9da9a0", bg = "#343f44" } },
  visual = { a = { fg = "#2d353b", bg = "#e69875", gui = "bold" }, b = { fg = "#d3c6aa", bg = "#3d484d" }, c = { fg = "#9da9a0", bg = "#343f44" } },
  replace = { a = { fg = "#2d353b", bg = "#e67e80", gui = "bold" }, b = { fg = "#d3c6aa", bg = "#3d484d" }, c = { fg = "#9da9a0", bg = "#343f44" } },
  command = { a = { fg = "#2d353b", bg = "#dbbc7f", gui = "bold" }, b = { fg = "#d3c6aa", bg = "#3d484d" }, c = { fg = "#9da9a0", bg = "#343f44" } },
  terminal = { a = { fg = "#2d353b", bg = "#a7c080", gui = "bold" }, b = { fg = "#d3c6aa", bg = "#3d484d" }, c = { fg = "#9da9a0", bg = "#343f44" } },
  inactive = { a = { fg = "#7a8478", bg = "#343f44" }, b = { fg = "#7a8478", bg = "#343f44" }, c = { fg = "#7a8478", bg = "#343f44" } },
}
