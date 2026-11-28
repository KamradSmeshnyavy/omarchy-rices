-- Fantasy AAP-16 — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#ffffff", bg = "#9f3f1f", gui = "bold" }, b = { fg = "#ffffff", bg = "#332222" }, c = { fg = "#7a7a95", bg = "#211718" } },
  insert = { a = { fg = "#070708", bg = "#55aa44", gui = "bold" }, b = { fg = "#ffffff", bg = "#332222" }, c = { fg = "#7a7a95", bg = "#211718" } },
  visual = { a = { fg = "#070708", bg = "#cc8855", gui = "bold" }, b = { fg = "#ffffff", bg = "#332222" }, c = { fg = "#7a7a95", bg = "#211718" } },
  replace = { a = { fg = "#070708", bg = "#b46a50", gui = "bold" }, b = { fg = "#ffffff", bg = "#332222" }, c = { fg = "#7a7a95", bg = "#211718" } },
  command = { a = { fg = "#070708", bg = "#ffdd55", gui = "bold" }, b = { fg = "#ffffff", bg = "#332222" }, c = { fg = "#7a7a95", bg = "#211718" } },
  terminal = { a = { fg = "#070708", bg = "#3388dd", gui = "bold" }, b = { fg = "#ffffff", bg = "#332222" }, c = { fg = "#7a7a95", bg = "#211718" } },
  inactive = { a = { fg = "#5f5f7f", bg = "#211718" }, b = { fg = "#5f5f7f", bg = "#211718" }, c = { fg = "#5f5f7f", bg = "#211718" } },
}
