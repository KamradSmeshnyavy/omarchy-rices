-- Wired Everforest: официальная схема (everforest) и своя wired-everforest (omarchy-themes/rices/wired/build.py).
-- Какая грузится — ~/.config/omarchy/wired-nvim: gen | official (omarchy-wired-nvim); сравнить — :colorscheme <имя>.
local f = io.open(vim.fn.expand("~/.config/omarchy/wired-nvim"), "r")
local mode = f and f:read("*l") or "official"
if f then f:close() end
return {
	{ "neanias/everforest-nvim", main = "everforest", priority = 1000, opts = { background = "medium" } },
	{
		dir = vim.fn.expand("~/.local/state/omarchy/current/theme/nvim"),
		name = "wired-everforest",
		lazy = false,
		priority = 1000,
	},
	{
		"LazyVim/LazyVim",
		opts = { colorscheme = mode == "gen" and "wired-everforest" or "everforest" },
	},
}
