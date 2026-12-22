-- HEX Red Team — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#0b0505", bg = "#ff3434", gui = "bold" }, b = { fg = "#f2dcdc", bg = "#2c1111" }, c = { fg = "#9a7373", bg = "#150909" } },
  insert = { a = { fg = "#0b0505", bg = "#8fd18a", gui = "bold" }, b = { fg = "#f2dcdc", bg = "#2c1111" }, c = { fg = "#9a7373", bg = "#150909" } },
  visual = { a = { fg = "#0b0505", bg = "#d8a6f0", gui = "bold" }, b = { fg = "#f2dcdc", bg = "#2c1111" }, c = { fg = "#9a7373", bg = "#150909" } },
  replace = { a = { fg = "#0b0505", bg = "#ffcf3f", gui = "bold" }, b = { fg = "#f2dcdc", bg = "#2c1111" }, c = { fg = "#9a7373", bg = "#150909" } },
  command = { a = { fg = "#0b0505", bg = "#7fc4d8", gui = "bold" }, b = { fg = "#f2dcdc", bg = "#2c1111" }, c = { fg = "#9a7373", bg = "#150909" } },
  terminal = { a = { fg = "#0b0505", bg = "#ff8a3d", gui = "bold" }, b = { fg = "#f2dcdc", bg = "#2c1111" }, c = { fg = "#9a7373", bg = "#150909" } },
  inactive = { a = { fg = "#8f6464", bg = "#150909" }, b = { fg = "#8f6464", bg = "#150909" }, c = { fg = "#8f6464", bg = "#150909" } },
}
