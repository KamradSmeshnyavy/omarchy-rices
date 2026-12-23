-- Caelestia Catppuccin Macchiato: рамки и тень окон как в caelestia-dots (hypr/variables.lua). Отступы и скругление — пресет Customizer.
local active = "rgba(bac3ffe6)"
local inactive = "rgba(c6c5d111)"
hl.config({
	general = { col = { active_border = active, inactive_border = inactive } },
	group = { col = { border_active = active, border_inactive = inactive } },
	decoration = { shadow = { enabled = true, range = 15, render_power = 4, color = "rgba(525b9210)" } },
})
