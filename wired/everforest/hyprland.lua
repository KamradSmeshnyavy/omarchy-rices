-- Wired Everforest: рамка — градиент акцента под 45°, неактивная — overlay
-- (omarchy-themes/rices/wired/build.py). Толщину, скругление и анимации задаёт стиль Customizer «Wired».
hl.config({
	general = { col = { active_border = { colors = { "rgba(a7c080ff)", "rgba(83c092ff)" }, angle = 45 },
		inactive_border = "rgba(3d484dcc)" } },
	group = { col = { border_active = "rgba(a7c080ff)", border_inactive = "rgba(3d484dcc)" } },
	decoration = { blur = { vibrancy = 0.16 }, shadow = { color = "rgba(2d353b99)" } },
})
