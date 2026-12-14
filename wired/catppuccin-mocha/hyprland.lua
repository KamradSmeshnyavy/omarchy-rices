-- Wired Catppuccin Mocha: рамка — градиент акцента под 45°, неактивная — overlay
-- (omarchy-themes/rices/wired/build.py). Толщину, скругление и анимации задаёт стиль Customizer «Wired».
hl.config({
	general = { col = { active_border = { colors = { "rgba(89b4faff)", "rgba(cba6f7ff)" }, angle = 45 },
		inactive_border = "rgba(313244cc)" } },
	group = { col = { border_active = "rgba(89b4faff)", border_inactive = "rgba(313244cc)" } },
	decoration = { blur = { vibrancy = 0.16 }, shadow = { color = "rgba(1e1e2e99)" } },
})
