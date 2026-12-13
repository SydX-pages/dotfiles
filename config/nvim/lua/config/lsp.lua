-- LSP server 由 mason-lspconfig 自动启用（见 lua/plugins/mason-lspconfig.lua）。
-- 这里只保留全局诊断设置和单个 server 的覆盖配置。

-- 诊断：只用行尾虚拟文本和浮窗，不显示侧边符号，也不加下划线
vim.diagnostic.config({
	underline = false,
	signs = false,
	update_in_insert = true,
	virtual_text = { spacing = 2, prefix = "!", suffix = "!" },
	severity_sort = true,
	float = { border = "rounded" },
})

-- Lua：让 lua_ls 认识 Neovim 运行时和全局变量 vim。
vim.lsp.config("lua_ls", {
	settings = {
		Lua = {
			runtime = { version = "LuaJIT" },
			diagnostics = { globals = { "vim" } },
			workspace = {
				-- 让 lua_ls 看到 Neovim 自带的 Lua 模块（vim.*、插件 API）。
				library = vim.api.nvim_get_runtime_file("", true),
				checkThirdParty = false,
			},
			telemetry = { enable = false },
		},
	},
})
