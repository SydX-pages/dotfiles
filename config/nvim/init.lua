-- Neovim 配置入口

-- 关闭 netrw（用 nvim-tree 代替）
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

require("config.options")
require("config.treesitter")
require("config.keymaps")
require("config.lazy")
require("config.lsp")
require("config.plugin-keymaps")
