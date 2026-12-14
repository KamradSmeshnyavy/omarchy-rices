-- Wired Nord: рамка — градиент акцента под 45°, неактивная — overlay
-- (omarchy-themes/rices/wired/build.py). Толщину, скругление и анимации задаёт стиль Customizer «Wired».
hl.config({
	general = { col = { active_border = { colors = { "rgba(88c0d0ff)", "rgba(81a1c1ff)" }, angle = 45 },
		inactive_border = "rgba(434c5ecc)" } },
	group = { col = { border_active = "rgba(88c0d0ff)", border_inactive = "rgba(434c5ecc)" } },
	decoration = { blur = { vibrancy = 0.16 }, shadow = { color = "rgba(2e344099)" } },
})
