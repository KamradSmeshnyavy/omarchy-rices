-- Wired Mono: рамка — градиент акцента под 45°, неактивная — overlay
-- (omarchy-themes/rices/wired/build.py). Толщину, скругление и анимации задаёт стиль Customizer «Wired».
hl.config({
	general = { col = { active_border = { colors = { "rgba(e6e6e6ff)", "rgba(8a8a8aff)" }, angle = 45 },
		inactive_border = "rgba(242424cc)" } },
	group = { col = { border_active = "rgba(e6e6e6ff)", border_inactive = "rgba(242424cc)" } },
	decoration = { blur = { vibrancy = 0.16 }, shadow = { color = "rgba(14141499)" } },
})
