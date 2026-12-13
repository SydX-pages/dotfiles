return {
	{
		"SmiteshP/nvim-navic",
		opts = {
			-- 有 LSP 的 buffer 自动附着，普通文本不受影响。
			lsp = { auto_attach = true },
			-- 层级之间用 > 分隔。
			separator = " > ",
			-- 打开 navic 自己的高亮组，符号图标才有颜色。
			highlight = true,
			-- 太深就省略中间层级，避免顶栏被占满。
			depth_limit = 4,
			depth_limit_indicator = "..",
		},
	},
}
