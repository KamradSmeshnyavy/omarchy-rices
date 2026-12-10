-- Bruteon: окна как в его hyprland.lua (omarchy-themes/rices/bruteon/build.py, цвета — engine.windows).
local border = "rgb(04060a)"
hl.config({
	general = { border_size = 2, col = { active_border = border, inactive_border = "rgba(00000000)" } },
	group = { col = { border_active = border, border_inactive = border } },
	decoration = {
		rounding = 12,
		shadow = { enabled = true, range = 0, render_power = 1, sharp = true, offset = "5 5", color = "rgb(050403)", color_inactive = "rgb(050403)" },
	},
})
-- заголовки окон (плагин hyprbars, грузит apps/hyprland/looknfeel.lua; собрать — just hypr-plugins)
omarchy_theme_bars = {
	config = {
		bar_height = 38, bar_color = "rgb(25343a)", ["col.text"] = "rgb(dfe3e7)",
		bar_text_font = "JetBrainsMono Nerd Font Bold", bar_text_size = 12, bar_text_align = "center",
		bar_padding = 15, bar_part_of_window = true, bar_precedence_over_border = true,
		on_double_click = [[hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })']],
	},
	buttons = {
		{ bg_color = "rgb(04060a)", fg_color = "rgb(efdfd6)", size = 16, icon = "󰅖", action = "hyprctl dispatch 'hl.dsp.window.close()'" },
	},
}
