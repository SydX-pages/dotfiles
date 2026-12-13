return {
	{
		"stevearc/overseer.nvim",
		---@module 'overseer'
		---@type overseer.SetupOpts
		opts = {},
		config = function(_, opts)
			local overseer = require("overseer")
			overseer.setup(opts)

			-- 内置的 npm 模板没带输出窗口；补一个底部面板，任务一开始就打开。
			-- （比如 npm run dev 这种一直不结束的，等“结果”是等不到的。）
			overseer.add_template_hook({ module = "^npm$" }, function(task_defn, task_util)
				task_util.add_component(task_defn, { "open_output", direction = "dock", focus = false })
			end)
		end,
	},
}
