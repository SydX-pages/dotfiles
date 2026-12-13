return {
	{
		"nvim-lualine/lualine.nvim",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		opts = function()
			-- tokyonight 每种风格都自带一个 lualine 主题，跟随它当前使用的风格。
			-- 保留有颜色的 mode 区块（a），其余部分透明（去掉 b/c 的背景）。
			local style = "night"
			local ok, conf = pcall(require, "tokyonight.config")
			if ok and conf.options and conf.options.style then
				style = conf.options.style
			end

			local theme = require("lualine.themes.tokyonight-" .. style)
			for _, mode in pairs(theme) do
				if mode.b then
					mode.b.bg = "none"
				end
				if mode.c then
					mode.c.bg = "none"
				end
			end

			-- lualine 会把 z 区映射到主题的 a 色（mode 区块），
			-- location/datetime 就会带上彩色背景。改用透明的 c 色，
			-- 只有 mode 区块保留颜色。
			local bar = { fg = theme.normal.c.fg, bg = "none" }

			return {
				options = {
					theme = theme,
					globalstatus = true, -- 所有窗口共用一条状态栏（laststatus=3)
					section_separators = { left = "", right = "" },
					component_separators = { left = "", right = "" },
				},
				sections = {
					lualine_a = { "mode" },
					lualine_b = { "branch" },
					lualine_c = {
						-- 文件名和面包屑合成一个组件：图标 + 文件名，
						-- 有 LSP 时后面接 类 / 函数 / 方法。
						{
							function()
								local name = vim.api.nvim_buf_get_name(0)
								local file = vim.fn.fnamemodify(name, ":t")
								if file == "" then
									return ""
								end

								-- 文件图标用 devicons 自己的高亮，画完切回 c 区，
								-- 否则后面的文件名会沿用图标的颜色。
								local icon, icon_hl =
									require("nvim-web-devicons").get_icon(file, vim.fn.fnamemodify(name, ":e"), {
										default = true,
									})
								local prefix = ""
								if icon then
									prefix = "%#"
										.. (icon_hl or "DevIconDefault")
										.. "#"
										.. icon
										.. "%#lualine_c_normal# "
								end

								local ok, navic = pcall(require, "nvim-navic")
								if not ok or not navic.is_available() then
									return prefix .. file
								end

								local location = navic.get_location()
								if location == "" then
									return prefix .. file
								end

								return prefix .. file .. " > " .. location
							end,
							-- 侧栏、终端、帮助等没有文件名的窗口不显示。
							cond = function()
								return vim.bo.buftype == "" and vim.api.nvim_buf_get_name(0) ~= ""
							end,
						},
					},
					lualine_x = { "lsp_status", "filetype" },
					lualine_y = { "progress" },
					lualine_z = {
						{ "location", color = bar },
						{ "datetime", style = "%H:%M", color = bar },
					},
				},
				inactive_sections = {
					lualine_c = { "filename" },
					lualine_x = { "location" },
				},
			}
		end,
	},
}
