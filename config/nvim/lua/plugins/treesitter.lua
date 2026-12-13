return {
	{
		"nvim-treesitter/nvim-treesitter",
		build = ":TSUpdate",
		config = function()
			-- 本机无法直连 github.com，解析器源码改走镜像下载
			-- 不需要时可删除这段，或把镜像换成自己的代理前缀
			local mirror = "https://gh-proxy.com/"
			for _, p in pairs(require("nvim-treesitter.parsers")) do
				local url = p.install_info and p.install_info.url
				if url and url:match("^https://github%.com/") then
					p.install_info.url = mirror .. url
				end
			end

			local configs = require("nvim-treesitter")
			configs.setup({
				auto_install = true,
				ensure_installed = {
					"c",
					"lua",
					"vim",
					"vimdoc",
					"query",
					"javascript",
					"html",
					"java",
					"python",
				},
				sync_install = false,
				highlight = { enable = true },
				indent = { enable = true },
			})
		end,
	},
}
