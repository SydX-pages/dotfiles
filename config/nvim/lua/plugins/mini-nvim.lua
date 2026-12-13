return {
	{
		"echasnovski/mini.nvim",
		-- 只用其中几个模块，没 setup 的模块不会生效。
		config = function()
			-- mini.extra：额外 picker（诊断、最近文件、按键表……）
			require("mini.extra").setup()

			-- mini.pick：模糊搜索（文件、grep、buffer、帮助）
			-- 纯 Lua，不需要 fzf / fd / rg；grep 在 git 仓库里走 git grep。
			require("mini.pick").setup()

			-- mini.indentscope：缩进参考线
			require("mini.indentscope").setup({
				symbol = "|",
				options = { try_as_border = true },
			})

			-- 终端、帮助、浮窗、插件面板这类 buffer 不画缩进线
			vim.api.nvim_create_autocmd("BufWinEnter", {
				callback = function(args)
					if vim.bo[args.buf].buftype ~= "" then
						vim.b[args.buf].miniindentscope_disable = true
					end
				end,
			})

			-- mini.surround：成对符号增删改（默认 sa/sd/sr/sf/sF/sh）
			require("mini.surround").setup()
		end,
	},
}
