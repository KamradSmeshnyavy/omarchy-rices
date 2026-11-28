-- Fantasy Steam Lords — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#c0d1cc", bg = "#775c4f", gui = "bold" }, b = { fg = "#c0d1cc", bg = "#2f213b" }, c = { fg = "#778399", bg = "#25192d" } },
  insert = { a = { fg = "#170e19", bg = "#648768", gui = "bold" }, b = { fg = "#c0d1cc", bg = "#2f213b" }, c = { fg = "#778399", bg = "#25192d" } },
  visual = { a = { fg = "#170e19", bg = "#7c94a1", gui = "bold" }, b = { fg = "#c0d1cc", bg = "#2f213b" }, c = { fg = "#778399", bg = "#25192d" } },
  replace = { a = { fg = "#170e19", bg = "#8e786d", gui = "bold" }, b = { fg = "#c0d1cc", bg = "#2f213b" }, c = { fg = "#778399", bg = "#25192d" } },
  command = { a = { fg = "#170e19", bg = "#a19f7c", gui = "bold" }, b = { fg = "#c0d1cc", bg = "#2f213b" }, c = { fg = "#778399", bg = "#25192d" } },
  terminal = { a = { fg = "#170e19", bg = "#778399", gui = "bold" }, b = { fg = "#c0d1cc", bg = "#2f213b" }, c = { fg = "#778399", bg = "#25192d" } },
  inactive = { a = { fg = "#65738c", bg = "#25192d" }, b = { fg = "#65738c", bg = "#25192d" }, c = { fg = "#65738c", bg = "#25192d" } },
}
