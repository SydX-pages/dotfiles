return {
	{
		"olimorris/codecompanion.nvim",
		version = "^20.0.0",
		-- 用到命令时再加载，不拖慢启动。
		cmd = { "CodeCompanion", "CodeCompanionChat", "CodeCompanionActions", "CodeCompanionCmd" },
		dependencies = {
			"nvim-lua/plenary.nvim",
			"nvim-treesitter/nvim-treesitter",
		},
		opts = {
			interactions = {
				chat = {
					-- opencode 是内置的 ACP 适配器，会自动启动 `opencode acp`。
					-- 模型、工具、权限、MCP、AGENTS.md 都交给 opencode 自己管。
					adapter = "opencode",
					keymaps = {
						-- CodeCompanion 默认把 <C-c> 设成“删除聊天 buffer 并断开
						-- ACP”，既会毁掉会话，又占了原生 <C-c>（退出插入模式）。
						-- 直接关掉这个映射，让 <C-c> 保持 Vim 原生行为。
						-- 想收起窗口用 <leader>cc，或在窗口里 :q。
						close = false,
					},
				},
			},
		},
	},
}
