-- Wired Tokyo Dracula: рамка — градиент акцента под 45°, неактивная — overlay
-- (omarchy-themes/rices/wired/build.py). Толщину, скругление и анимации задаёт стиль Customizer «Wired».
hl.config({
	general = { col = { active_border = { colors = { "rgba(7aa2f7ff)", "rgba(c099ffff)" }, angle = 45 },
		inactive_border = "rgba(24283bcc)" } },
	group = { col = { border_active = "rgba(7aa2f7ff)", border_inactive = "rgba(24283bcc)" } },
	decoration = { blur = { vibrancy = 0.16 }, shadow = { color = "rgba(1a1b2699)" } },
})
