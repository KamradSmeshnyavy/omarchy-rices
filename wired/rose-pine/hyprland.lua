-- Wired Rosé Pine: рамка — градиент акцента под 45°, неактивная — overlay
-- (omarchy-themes/rices/wired/build.py). Толщину, скругление и анимации задаёт стиль Customizer «Wired».
hl.config({
	general = { col = { active_border = { colors = { "rgba(ebbcbaff)", "rgba(c4a7e7ff)" }, angle = 45 },
		inactive_border = "rgba(26233acc)" } },
	group = { col = { border_active = "rgba(ebbcbaff)", border_inactive = "rgba(26233acc)" } },
	decoration = { blur = { vibrancy = 0.16 }, shadow = { color = "rgba(19172499)" } },
})
