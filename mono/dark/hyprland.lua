-- Mono: окна как KWin у него — без рамки (рамку убирает стиль Customizer, borderSize 0; цвета — на случай, если
-- её включат), а размытие под полупрозрачными окнами притемнено, чтобы светлые обои их не высветляли
-- (omarchy-themes/rices/mono/build.py).
hl.config({
	general = { col = { active_border = "rgba(6e6e70ff)", inactive_border = "rgba(323234aa)" } },
	group = { col = { border_active = "rgba(6e6e70ff)", border_inactive = "rgba(323234aa)" } },
	decoration = { blur = { brightness = 0.55, contrast = 0.95 } },
})

-- терминалы — сплошные, как его cool-retro-term на видео (замер по кадрам: ≈ #1e1e20–#252525 при любых обоях);
-- иначе стоковое правило Omarchy 0.985/0.96 перемножается с прозрачностью окон Customizer и обои просвечивают
hl.window_rule({
	match = { tag = "terminal" },
	opacity = "1.0 override 1.0 override",
})
