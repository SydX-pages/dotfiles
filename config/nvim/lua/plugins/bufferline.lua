return {
	{
		"akinsho/bufferline.nvim",
		version = "*",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		opts = {
			options = {
				mode = "buffers",
				show_buffer_close_icons = false,
				show_close_icon = false,
				separator_style = "thin",

				offsets = {
					{
						filetype = "NvimTree",
						text = "File Explorer",
						highlight = "Directory",
						separator = true,
					},
				},

				-- 隐藏最后一个真实 buffer 关闭后 Neovim 自动创建的空无名 buffer
				custom_filter = function(buf)
					return vim.fn.bufname(buf) ~= ""
				end,
			},
		},
	},
}
