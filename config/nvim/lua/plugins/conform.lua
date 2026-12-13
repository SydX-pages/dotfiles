return {
	{
		"stevearc/conform.nvim",
		-- 第一次保存前加载（保存时格式化），读取文件后也加载
		--（保证手动 <C-f> 时插件已经就绪）。
		event = { "BufWritePre", "BufReadPost" },
		cmd = { "ConformInfo" },
		opts = {
			formatters = {
				-- Astro 不是 Prettier 内置的，只对 Astro 文件加插件参数；
				-- 插件会从项目的 node_modules 里解析。
				prettier = {
					-- Prettier 按工作目录找插件。
					-- 从文件所在目录运行，才能找到项目里的 prettier-plugin-astro。
					cwd = function(_, ctx)
						return ctx.dirname
					end,
					args = function(_, ctx)
						local args = { "--stdin-filepath", "$FILENAME" }
						if vim.bo[ctx.buf].filetype == "astro" then
							vim.list_extend(args, { "--plugin", "prettier-plugin-astro" })
						end
						return args
					end,
				},
			},
			formatters_by_ft = {
				lua = { "stylua" },
				python = { "black" },
				c = { "clang-format" },
				cpp = { "clang-format" },
				java = { "google-java-format" },
				sh = { "beautysh" },
				xml = { "xmlformatter" },
				yaml = { "yamlfix" },
				json = { "clang-format" },
				css = { "prettier" },
				javascript = { "prettier" },
				javascriptreact = { "prettier" },
				typescript = { "prettier" },
				markdown = { "prettier" },
				astro = { "prettier" },
			},
			-- 保存时格式化。没有配置格式化器的文件类型，
			-- 回退到已挂载 LSP 的格式化。
			format_on_save = {
				lsp_format = "fallback",
				timeout_ms = 1000,
			},
		},
	},
}
