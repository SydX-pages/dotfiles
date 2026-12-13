return {
	{
		"nvim-treesitter/nvim-treesitter-textobjects",
		branch = "main",
		dependencies = { "nvim-treesitter/nvim-treesitter" },
		init = function()
			-- 内置 ftplugin 的若干映射会和 ]f/[f 这类按键冲突，
			-- 按插件文档的建议关掉内置 ftplugin 映射。
			vim.g.no_plugin_maps = true
		end,
		config = function()
			require("nvim-treesitter-textobjects").setup({
				select = {
					-- 光标不在对象内时，自动向前找最近的一个
					lookahead = true,
				},
				move = {
					-- 跳转记入 jumplist，<C-o> 可以回来
					set_jumps = true,
				},
			})
		end,
	},
}
