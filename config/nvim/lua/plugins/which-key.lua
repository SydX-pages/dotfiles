return {
	{
		"folke/which-key.nvim",
		event = "VeryLazy",
		opts = {
			-- 按下 <leader> 后延迟显示，避免打断快速操作
			delay = 300,
			-- 给常用的前缀起名字，显示成 “+查找” 这种分组
			spec = {
				{ "<leader>a", group = "大纲" },
				{ "<leader>c", group = "AI" },
				{ "<leader>e", group = "文件树" },
				{ "<leader>f", group = "查找" },
				{ "<leader>t", group = "任务" },
				{ "<leader>?", desc = "Search keymaps" },
			},
		},
	},
}
