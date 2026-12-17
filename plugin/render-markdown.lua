-- github.com/MeanderingProgrammer/render-markdown.nvim
-- Renders markdown in normal mode; insert mode and the cursor line show the raw source.
vim.pack.add({ "https://github.com/MeanderingProgrammer/render-markdown.nvim" })

require("render-markdown").setup({
	-- Off: components that add noise without aiding reading. Flip `enabled` to restore one.
	dash = { enabled = false },
	checkbox = { enabled = false },
	sign = { enabled = false },
	indent = { enabled = false },
	html = { enabled = false },
	latex = { enabled = false },

	bullet = { enabled = true },
	heading = { enabled = true },
	link = { enabled = true },
	pipe_table = { enabled = true },
	quote = { enabled = true },

	code = {
		enabled = true,
		width = "block",
		border = "thick",
		left_pad = 3,
		right_pad = 60,
		language_pad = 2,
		background_inset = 0,
	},

	-- LSP hovers and other floats: code blocks sit on the float's own background.
	overrides = {
		buftype = {
			nofile = { code = { disable_background = true, highlight_border = false } },
		},
	},
})
