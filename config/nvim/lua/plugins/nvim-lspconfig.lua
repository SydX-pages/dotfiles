return {
	{
		"neovim/nvim-lspconfig",
		-- 启动时加载：mason-lspconfig 会自动 vim.lsp.enable()，
		-- 各 server 的默认配置就在本插件的 lsp/ 目录里。
		-- 这个插件只提供 server 默认配置；LSP 客户端本身是 Neovim 内置的。
	},
}
