return {
	{
		"saghen/blink.cmp",
		version = "1.*",
		opts = {
			keymap = {
				preset = "default",
				["<Tab>"] = { "accept", "fallback" },
				["<CR>"] = { "fallback" },
				["<Space>"] = { "fallback" },
				["<Left>"] = { "fallback" },
				["<Right>"] = { "fallback" },
				["<Up>"] = { "fallback" },
				["<Down>"] = { "fallback" },
				["<M-m>"] = { "select_prev" },
				["<M-n>"] = { "select_next" },
			},
			appearance = {
				nerd_font_variant = "mono",
			},
			completion = {
				documentation = { auto_show = false },
				list = {
					selection = {
						auto_insert = false,
						preselect = false,
					},
				},
				ghost_text = {
					enabled = true,
					show_with_menu = true,
					show_without_menu = true,
				},
			},
			sources = {
				default = { "lsp", "path", "snippets", "buffer" },
			},
			fuzzy = { implementation = "prefer_rust" },
		},
		opts_extend = { "sources.default" },
	},
}
