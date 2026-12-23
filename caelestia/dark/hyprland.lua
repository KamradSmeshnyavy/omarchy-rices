-- Caelestia Dark: рамки и тень окон как в caelestia-dots (hypr/variables.lua). Отступы и скругление — пресет Customizer.
local active = "rgba(9bd0cce6)"
local inactive = "rgba(a2adac11)"
hl.config({
	general = { col = { active_border = active, inactive_border = inactive } },
	group = { col = { border_active = active, border_inactive = inactive } },
	decoration = { shadow = { enabled = true, range = 15, render_power = 4, color = "rgba(33676410)" } },
})
