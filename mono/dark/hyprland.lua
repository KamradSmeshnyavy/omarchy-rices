-- Mono: окна как KWin у него — без рамки (рамку убирает стиль Customizer, borderSize 0; цвета — на случай, если
-- её включат), а размытие под полупрозрачными окнами притемнено, чтобы светлые обои их не высветляли
-- (omarchy-themes/rices/mono/build.py).
hl.config({
	general = { col = { active_border = "rgba(6e6e70ff)", inactive_border = "rgba(323234aa)" } },
	group = { col = { border_active = "rgba(6e6e70ff)", border_inactive = "rgba(323234aa)" } },
	decoration = { blur = { brightness = 0.55, contrast = 0.95 } },
})

-- терминалы — как его cool-retro-term на видео: прозрачность только у фона (kitty background_opacity 0.8), окно целиком
-- не гасится (стоковые 0.985/0.96 Omarchy перемножались с прозрачностью Customizer), обои под ним не размыты
hl.window_rule({
	match = { tag = "terminal" },
	opacity = "1.0 override 1.0 override",
	no_blur = true,
})
