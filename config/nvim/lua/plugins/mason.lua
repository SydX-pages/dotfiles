return {
	{
		"williamboman/mason.nvim",
		-- 启动时加载：setup() 会把 Mason 的 bin 目录加到 PATH，
		-- LSP server（clangd、lua-language-server……）按名字启动。
		opts = {},
	},
}
