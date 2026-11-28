-- Handheld DMG-NSO — lualine: NORMAL в сигнальном цвете, остальные режимы — роли палитры.
return {
  normal = { a = { fg = "#8cad28", bg = "#375923", gui = "bold" }, b = { fg = "#1f3e2e", bg = "#6c9421" }, c = { fg = "#263e18", bg = "#7ca024" } },
  insert = { a = { fg = "#8cad28", bg = "#263e18", gui = "bold" }, b = { fg = "#1f3e2e", bg = "#6c9421" }, c = { fg = "#263e18", bg = "#7ca024" } },
  visual = { a = { fg = "#8cad28", bg = "#1f3e2e", gui = "bold" }, b = { fg = "#1f3e2e", bg = "#6c9421" }, c = { fg = "#263e18", bg = "#7ca024" } },
  replace = { a = { fg = "#8cad28", bg = "#1f3e2e", gui = "bold" }, b = { fg = "#1f3e2e", bg = "#6c9421" }, c = { fg = "#263e18", bg = "#7ca024" } },
  command = { a = { fg = "#8cad28", bg = "#1f3e2e", gui = "bold" }, b = { fg = "#1f3e2e", bg = "#6c9421" }, c = { fg = "#263e18", bg = "#7ca024" } },
  terminal = { a = { fg = "#8cad28", bg = "#223d23", gui = "bold" }, b = { fg = "#1f3e2e", bg = "#6c9421" }, c = { fg = "#263e18", bg = "#7ca024" } },
  inactive = { a = { fg = "#375923", bg = "#7ca024" }, b = { fg = "#375923", bg = "#7ca024" }, c = { fg = "#375923", bg = "#7ca024" } },
}
