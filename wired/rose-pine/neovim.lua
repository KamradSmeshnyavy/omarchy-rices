-- Wired Rosé Pine: официальная схема (rose-pine-main) и своя wired-rose-pine (omarchy-themes/rices/wired/build.py).
-- Какая грузится — ~/.config/omarchy/wired-nvim: gen | official (omarchy-wired-nvim); сравнить — :colorscheme <имя>.
local f = io.open(vim.fn.expand("~/.config/omarchy/wired-nvim"), "r")
local mode = f and f:read("*l") or "official"
if f then f:close() end
return {
	{ "rose-pine/neovim", name = "rose-pine", priority = 1000, opts = { variant = "main" } },
	{
		dir = vim.fn.expand("~/.local/state/omarchy/current/theme/nvim"),
		name = "wired-rose-pine",
		lazy = false,
		priority = 1000,
	},
	{
		"LazyVim/LazyVim",
		opts = { colorscheme = mode == "gen" and "wired-rose-pine" or "rose-pine-main" },
	},
}
