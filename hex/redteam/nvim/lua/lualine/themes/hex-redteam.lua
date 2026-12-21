-- HEX Red Team — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#0b0505", bg = "#ff3434", gui = "bold" }, b = { fg = "#f2dcdc", bg = "#2c1111" }, c = { fg = "#9a7373", bg = "#150909" } },
  insert = { a = { fg = "#0b0505", bg = "#f89090", gui = "bold" }, b = { fg = "#f2dcdc", bg = "#2c1111" }, c = { fg = "#9a7373", bg = "#150909" } },
  visual = { a = { fg = "#0b0505", bg = "#d84545", gui = "bold" }, b = { fg = "#f2dcdc", bg = "#2c1111" }, c = { fg = "#9a7373", bg = "#150909" } },
  replace = { a = { fg = "#0b0505", bg = "#ffcf3f", gui = "bold" }, b = { fg = "#f2dcdc", bg = "#2c1111" }, c = { fg = "#9a7373", bg = "#150909" } },
  command = { a = { fg = "#0b0505", bg = "#fb6666", gui = "bold" }, b = { fg = "#f2dcdc", bg = "#2c1111" }, c = { fg = "#9a7373", bg = "#150909" } },
  terminal = { a = { fg = "#0b0505", bg = "#fff3f3", gui = "bold" }, b = { fg = "#f2dcdc", bg = "#2c1111" }, c = { fg = "#9a7373", bg = "#150909" } },
  inactive = { a = { fg = "#8f6464", bg = "#150909" }, b = { fg = "#8f6464", bg = "#150909" }, c = { fg = "#8f6464", bg = "#150909" } },
}
