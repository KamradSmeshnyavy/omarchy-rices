-- Wired Mono: своя схема wired-mono (omarchy-themes/rices/wired/build.py)
return {
	{
		dir = vim.fn.expand("~/.local/state/omarchy/current/theme/nvim"),
		name = "wired-mono",
		lazy = false,
		priority = 1000,
	},
	{
		"LazyVim/LazyVim",
		opts = { colorscheme = "wired-mono" },
	},
}
