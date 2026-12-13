-- 插件相关快捷键，按插件分组。

-- nvim-tree
vim.keymap.set("n", "<leader>e", "<cmd>NvimTreeToggle<CR>", { desc = "Toggle file tree" })
vim.keymap.set("n", "<leader>ef", "<cmd>NvimTreeFindFile<CR>", { desc = "Find current file in tree" })

-- bufferline
vim.keymap.set("n", "<Tab>", "<cmd>BufferLineCycleNext<CR>", { desc = "Next buffer" })
vim.keymap.set("n", "<S-Tab>", "<cmd>BufferLineCyclePrev<CR>", { desc = "Previous buffer" })
-- 原生“备用文件”：重新显示刚才离开的 buffer（在 nvim-tree 里也能用）。
vim.keymap.set("n", "<C-v>", "<C-^>", { desc = "Back to previous buffer" })

-- <C-x>：关闭当前窗口（buffer 保留）。
-- <C-q>q：删除当前 buffer。<C-q>a：退出整个 Neovim。
vim.keymap.set({ "n", "i" }, "<C-x>", "<cmd>q<CR>", { desc = "Close window" })
vim.keymap.set("n", "<C-q>q", "<cmd>bdelete<CR>", { desc = "Delete buffer" })
vim.keymap.set("n", "<C-q>a", "<cmd>qa<CR>", { desc = "Quit all" })

vim.keymap.set("n", "<C-b>", "<cmd>BufferLinePick<CR>", { desc = "Pick buffer" })
vim.keymap.set("n", "<M-b>", "<cmd>BufferLinePickClose<CR>", { desc = "Pick buffer to close" })

-- nvim-lspconfig（buffer 局部：只在 server 挂载后生效）
-- grd 走 LSP，可以跳到别的文件。
vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(args)
		local buf = args.buf
		vim.keymap.set("n", "grd", vim.lsp.buf.definition, {
			buffer = buf,
			desc = "LSP: go to definition",
		})
		vim.keymap.set("n", "<leader>d", vim.diagnostic.open_float, {
			buffer = buf,
			desc = "LSP: show diagnostic",
		})
	end,
})

-- conform.nvim
for _, mode in ipairs({ "n", "i" }) do
	vim.keymap.set(mode, "<C-f>", function()
		require("conform").format({ async = true, lsp_format = "fallback" })
	end, { desc = "Format file" })
end

-- aerial.nvim
vim.keymap.set("n", "<leader>a", "<cmd>AerialToggle!<CR>", { desc = "Toggle outline" })

-- overseer.nvim
-- <M-CR>：选一个任务运行（沿用了老配置里 RunCode 的按键）。
-- <leader>t：任务列表，可以看输出、停止、重启。
vim.keymap.set({ "n", "i", "v" }, "<M-CR>", "<cmd>OverseerRun<CR>", { desc = "Run task" })
vim.keymap.set("n", "<leader>t", "<cmd>OverseerToggle<CR>", { desc = "Toggle task list" })

-- codecompanion（opencode 的 ACP 聊天）
-- <leader>cc：打开/关掉聊天窗口；<leader>cn：开一个新对话。
vim.keymap.set("n", "<leader>cc", "<cmd>CodeCompanionChat Toggle<CR>", { desc = "Toggle AI chat" })
vim.keymap.set("n", "<leader>cn", "<cmd>CodeCompanionChat<CR>", { desc = "New AI chat" })
vim.keymap.set({ "n", "v" }, "<leader>ca", "<cmd>CodeCompanionActions<CR>", { desc = "AI actions" })

-- mini.pick（模糊搜索）
vim.keymap.set("n", "<leader>ff", "<cmd>Pick files<CR>", { desc = "Find files" })
-- 从指定目录找文件（默认家目录），面板里 <C-d> 切换是否显示隐藏文件。
-- 只依赖 fd；没装会直接提示。
vim.keymap.set("n", "<leader>fF", function()
	if vim.fn.executable("fd") ~= 1 then
		vim.notify("需要先安装 fd（例如 sudo pacman -S fd）", vim.log.levels.ERROR)
		return
	end
	vim.ui.input({ prompt = "Find files under: ", default = vim.fn.expand("~"), completion = "dir" }, function(dir)
		if not dir or dir == "" then
			return
		end
		dir = vim.fn.expand(dir)
		if vim.fn.isdirectory(dir) == 0 then
			vim.notify("Not a directory: " .. dir, vim.log.levels.WARN)
			return
		end

		local pick = require("mini.pick")
		local hidden = false
		local source_name = function()
			return hidden and "Files (fd, hidden)" or "Files (fd)"
		end
		local command = function()
			local cmd = { "fd", "--type=f" }
			if hidden then
				table.insert(cmd, "--hidden")
			end
			return cmd
		end

		-- 重新跑 fd；先杀掉上一次还没结束的进程，避免结果互相覆盖
		local proc
		local function load()
			if proc then
				proc:kill()
			end
			proc = pick.set_picker_items_from_cli(command(), { spawn_opts = { cwd = dir } })
		end

		-- <C-d>：切换是否显示隐藏文件，保留已输入的查询
		local function toggle_hidden()
			hidden = not hidden
			pick.set_picker_opts({ source = { name = source_name() } })
			load()
			pick.set_picker_query(pick.get_picker_query())
		end

		pick.start({
			source = {
				cwd = dir,
				name = source_name(),
				items = vim.schedule_wrap(load),
				-- 沿用文件 picker 的图标
				show = function(buf_id, items, query)
					pick.default_show(buf_id, items, query, { show_icons = true })
				end,
			},
			mappings = {
				toggle_hidden = { char = "<C-d>", func = toggle_hidden },
			},
		})
	end)
end, { desc = "Find files under directory" })
-- grep：有 rg 或在 git 仓库里就用实时搜索；否则退回普通 grep（慢但能用）。
vim.keymap.set("n", "<leader>fg", function()
	local has_rg = vim.fn.executable("rg") == 1
	local in_git = vim.fn.systemlist({ "git", "rev-parse", "--is-inside-work-tree" })[1] == "true"
	if has_rg or in_git then
		require("mini.pick").builtin.grep_live()
	else
		require("mini.pick").builtin.grep()
	end
end, { desc = "Grep in project" })
vim.keymap.set("n", "<leader>fo", "<cmd>Pick oldfiles<CR>", { desc = "Recent files" })
vim.keymap.set("n", "<leader>fh", "<cmd>Pick help<CR>", { desc = "Help tags" })
vim.keymap.set("n", "<leader>fd", "<cmd>Pick diagnostic<CR>", { desc = "Diagnostics" })
-- 搜索所有按键（包括 sr、af、]f 这种不在 leader 下面的），回车直接执行。
-- 只在这个面板打开期间临时忽略大小写，关闭后立刻恢复，
-- 所以 / ? :s 在文件里的搜索仍然区分大小写。
vim.keymap.set("n", "<leader>?", function()
	local ignorecase, smartcase = vim.o.ignorecase, vim.o.smartcase
	vim.o.ignorecase, vim.o.smartcase = true, false
	local ok, err = pcall(require("mini.extra").pickers.keymaps, {})
	vim.o.ignorecase, vim.o.smartcase = ignorecase, smartcase
	if not ok then
		error(err)
	end
end, { desc = "Search keymaps" })

-- nvim-treesitter-textobjects
-- af/if 选函数，ac/ic 选类；]f/[f 跳函数，]c/[c 跳类。
local function ts_select(query)
	return function()
		require("nvim-treesitter-textobjects.select").select_textobject(query, "textobjects")
	end
end
local function ts_move(direction, query)
	return function()
		require("nvim-treesitter-textobjects.move")[direction](query, "textobjects")
	end
end
vim.keymap.set({ "n", "x", "o" }, "af", ts_select("@function.outer"), { desc = "Select function" })
vim.keymap.set({ "n", "x", "o" }, "if", ts_select("@function.inner"), { desc = "Select inner function" })
vim.keymap.set({ "n", "x", "o" }, "ac", ts_select("@class.outer"), { desc = "Select class" })
vim.keymap.set({ "n", "x", "o" }, "ic", ts_select("@class.inner"), { desc = "Select inner class" })
vim.keymap.set({ "n", "x", "o" }, "]f", ts_move("goto_next_start", "@function.outer"), { desc = "Next function" })
vim.keymap.set(
	{ "n", "x", "o" },
	"[f",
	ts_move("goto_previous_start", "@function.outer"),
	{ desc = "Previous function" }
)
vim.keymap.set({ "n", "x", "o" }, "]c", ts_move("goto_next_start", "@class.outer"), { desc = "Next class" })
vim.keymap.set({ "n", "x", "o" }, "[c", ts_move("goto_previous_start", "@class.outer"), { desc = "Previous class" })
