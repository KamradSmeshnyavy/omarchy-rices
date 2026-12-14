-- Wired Tokyo Dracula: официальная схема (tokyonight-moon) и своя wired-tokyo-dracula (omarchy-themes/rices/wired/build.py).
-- Какая грузится — ~/.config/omarchy/wired-nvim: gen | official (omarchy-wired-nvim); сравнить — :colorscheme <имя>.
local f = io.open(vim.fn.expand("~/.config/omarchy/wired-nvim"), "r")
local mode = f and f:read("*l") or "official"
if f then f:close() end
return {
	{ "folke/tokyonight.nvim", priority = 1000 },
	{
		dir = vim.fn.expand("~/.local/state/omarchy/current/theme/nvim"),
		name = "wired-tokyo-dracula",
		lazy = false,
		priority = 1000,
	},
	{
		"LazyVim/LazyVim",
		opts = { colorscheme = mode == "gen" and "wired-tokyo-dracula" or "tokyonight-moon" },
	},
}
