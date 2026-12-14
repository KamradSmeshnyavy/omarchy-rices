-- Wired Dracula: рамка — градиент акцента под 45°, неактивная — overlay
-- (omarchy-themes/rices/wired/build.py). Толщину, скругление и анимации задаёт стиль Customizer «Wired».
hl.config({
	general = { col = { active_border = { colors = { "rgba(ff79c6ff)", "rgba(bd93f9ff)" }, angle = 45 },
		inactive_border = "rgba(343746cc)" } },
	group = { col = { border_active = "rgba(ff79c6ff)", border_inactive = "rgba(343746cc)" } },
	decoration = { blur = { vibrancy = 0.16 }, shadow = { color = "rgba(282a3699)" } },
})
