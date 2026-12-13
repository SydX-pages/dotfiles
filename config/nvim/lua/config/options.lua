-- Neovim 原生选项（不需要插件）

-- 颜色 / 外观
vim.opt.termguicolors = true

-- 状态栏 / 命令行（原生，不靠插件）
vim.opt.laststatus = 3 -- 全局一条状态栏，而不是每个窗口一条
vim.opt.cmdheight = 0 -- 不使用时隐藏命令行
vim.opt.showmode = false -- 不在最后一行显示 -- INSERT --
vim.opt.ruler = false -- 不在角落显示光标位置
vim.opt.shortmess:append("cCq")

-- 始终显示顶部的 buffer 标签栏
vim.opt.showtabline = 2

-- 行号：只显示绝对行号，并高亮当前行号
vim.opt.number = true
vim.opt.relativenumber = false
vim.opt.cursorline = true
vim.opt.cursorlineopt = "number"

-- 代码折叠（原生，用 treesitter 计算折叠范围）
vim.o.foldcolumn = "1"
vim.o.foldlevel = 99
vim.o.foldlevelstart = 99
vim.o.foldenable = true
vim.o.foldmethod = "expr"
vim.o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
-- 折叠行不要默认的“+-- 12 lines: 首行内容”，直接显示首行本身（带高亮）
vim.opt.foldtext = ""
vim.opt.fillchars = {
	fold = " ",
	foldopen = "▾",
	foldsep = " ",
	foldclose = "▸",
	eob = " ", -- 隐藏缓冲区末尾的 "~"
	stl = " ", -- 状态栏空白填充
	stlnc = " ", -- 非活动状态栏空白填充
}

-- 编辑基础设置
vim.opt.clipboard = "unnamedplus"
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.splitright = true

-- 视口
vim.opt.scrolloff = 8
vim.opt.wrap = true
vim.opt.linebreak = true
vim.opt.breakindent = true

-- 搜索高亮
vim.opt.hlsearch = true
vim.opt.incsearch = true

-- :substitute 实时预览
vim.opt.inccommand = "split"

-- 命令行补全
vim.opt.wildmenu = true
vim.opt.wildmode = "longest:full,full"

-- 界面响应 / 弹出菜单
vim.opt.updatetime = 250
vim.opt.signcolumn = "yes"
vim.opt.pumheight = 10
vim.opt.winborder = "rounded"

-- :q 等命令遇到未保存修改时先询问，而不是直接报错
vim.opt.confirm = true
