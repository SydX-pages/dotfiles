return {
	{
		"stevearc/aerial.nvim",
		config = function()
			local astro_aerial = require("config.astro_aerial")
			require("aerial").setup({
				-- optionally use on_attach to set keymaps when aerial has attached to a buffer
				on_attach = function(bufnr)
					-- Jump forwards/backwards with '{' and '}'
					vim.keymap.set("n", "{", "<cmd>AerialPrev<CR>", { buffer = bufnr })
					vim.keymap.set("n", "}", "<cmd>AerialNext<CR>", { buffer = bufnr })
				end,
				-- .astro：HTML 结构（treesitter）+ script 符号（LSP）合并显示
				post_add_all_symbols = astro_aerial.post_add_all_symbols,
			})
			astro_aerial.setup()
			-- You probably also want to set a keymap to toggle aerial
			vim.keymap.set("n", "<leader>a", "<cmd>AerialToggle!<CR>")
		end,
	},
}
