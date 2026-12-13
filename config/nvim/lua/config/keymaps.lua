-- 快捷键（不依赖插件）

-- 插入模式：Ctrl + hjkl 移动光标
vim.keymap.set("i", "<C-h>", "<Left>")
vim.keymap.set("i", "<C-l>", "<Right>")
vim.keymap.set("i", "<C-j>", "<Down>")
vim.keymap.set("i", "<C-k>", "<Up>")

-- Alt + h/l：跳到行首 / 行尾
vim.keymap.set("n", "<M-h>", "^")
vim.keymap.set("n", "<M-l>", "$")
vim.keymap.set("v", "<M-h>", "^")
vim.keymap.set("v", "<M-l>", "$")
vim.keymap.set("i", "<M-h>", "<C-o>^")
vim.keymap.set("i", "<M-l>", "<C-o>$")

-- Alt + Shift + hjkl：在窗口之间移动
vim.keymap.set("n", "<M-H>", "<cmd>wincmd h<CR>", { desc = "Window left" })
vim.keymap.set("n", "<M-J>", "<cmd>wincmd j<CR>", { desc = "Window down" })
vim.keymap.set("n", "<M-K>", "<cmd>wincmd k<CR>", { desc = "Window up" })
vim.keymap.set("n", "<M-L>", "<cmd>wincmd l<CR>", { desc = "Window right" })
vim.keymap.set("i", "<M-H>", "<cmd>wincmd h<CR>", { desc = "Window left" })
vim.keymap.set("i", "<M-J>", "<cmd>wincmd j<CR>", { desc = "Window down" })
vim.keymap.set("i", "<M-K>", "<cmd>wincmd k<CR>", { desc = "Window up" })
vim.keymap.set("i", "<M-L>", "<cmd>wincmd l<CR>", { desc = "Window right" })
vim.keymap.set("v", "<M-H>", "<cmd>wincmd h<CR>", { desc = "Window left" })
vim.keymap.set("v", "<M-J>", "<cmd>wincmd j<CR>", { desc = "Window down" })
vim.keymap.set("v", "<M-K>", "<cmd>wincmd k<CR>", { desc = "Window up" })
vim.keymap.set("v", "<M-L>", "<cmd>wincmd l<CR>", { desc = "Window right" })

-- Alt + = / -：调整窗口宽度
vim.keymap.set("n", "<M-=>", "<C-w>>", { desc = "Increase window width" })
vim.keymap.set("n", "<M-->", "<C-w><", { desc = "Decrease window width" })

-- Alt + j/k：上下移动 10 行
vim.keymap.set("n", "<M-j>", "10j")
vim.keymap.set("n", "<M-k>", "10k")
vim.keymap.set("v", "<M-j>", "10j")
vim.keymap.set("v", "<M-k>", "10k")
vim.keymap.set("i", "<M-j>", "<C-o>10j")
vim.keymap.set("i", "<M-k>", "<C-o>10k")

-- 插入模式：按单词选择
vim.keymap.set("i", "<C-e>", "<S-Right>")
vim.keymap.set("i", "<C-b>", "<S-Left>")

-- 撤销 / 重做（插入模式通过 <C-o>；普通模式的 <C-r> 本来就是重做）
vim.keymap.set("i", "<C-z>", "<C-o>u")
vim.keymap.set("i", "<C-r>", "<C-o><C-r>")
vim.keymap.set("n", "<C-z>", "u")

-- Ctrl + s：保存
vim.keymap.set("n", "<C-s>", "<cmd>w<CR>")
vim.keymap.set("i", "<C-s>", "<cmd>w<CR>")
