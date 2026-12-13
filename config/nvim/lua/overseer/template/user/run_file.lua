-- 运行当前文件（单文件脚本用）。
-- 放在 lua/overseer/template/user/ 下，overseer 会自动发现，不需要手动注册。

local function build_command(file, filetype)
	if filetype == "python" then
		local python = vim.fn.executable("python3") == 1 and "python3" or "python"
		return { python, "-u", file }
	elseif filetype == "javascript" then
		return { "node", file }
	elseif filetype == "sh" then
		return { "bash", file }
	elseif filetype == "lua" then
		return { "lua", file }
	end

	-- C / C++：先编译到源文件同目录的 .out/ 里，再运行。用 sh 串起来，&& 保证编译成功才运行。
	local compiler = filetype == "c" and "gcc" or "g++"
	local link = filetype == "c" and " -lm" or ""
	local out = vim.fs.joinpath(vim.fs.dirname(file), ".out", vim.fn.fnamemodify(file, ":t:r"))
	vim.fn.mkdir(vim.fs.dirname(out), "p")
	return string.format(
		"%s %s -o %s%s && %s",
		compiler,
		vim.fn.shellescape(file),
		vim.fn.shellescape(out),
		link,
		vim.fn.shellescape(out)
	)
end

return {
	-- 模板列表里显示的名字。
	name = "Run file",
	-- 只在下面这些文件类型里出现。
	condition = {
		filetype = { "python", "javascript", "sh", "lua", "c", "cpp" },
	},
	-- 用 generator 而不是直接写 builder：
	-- generator 在 <M-CR> 打开列表的瞬间执行，此时当前缓冲区就是要运行的文件。
	-- builder 可能过一会儿才执行（有异步模板时列表会稍晚结束，甚至自动直接运行），
	-- 那时当前缓冲区可能已经换掉了，再去取文件名就会拿到空字符串。
	generator = function()
		local file = vim.fn.expand("%:p")
		local filetype = vim.bo.filetype
		-- 没有文件名（比如空缓冲区）就没法运行，干脆不显示这个任务。
		if file == "" or vim.fn.filereadable(file) == 0 then
			return {}
		end

		local fname = vim.fn.fnamemodify(file, ":t")

		return {
			{
				name = "Run file",
				desc = "Run " .. fname,
				builder = function()
					return {
						-- 任务列表和完成提示里显示的名字；不写的话会显示整条命令。
						name = "Run " .. fname,
						cmd = build_command(file, filetype),
						-- 在文件所在目录运行，相对路径的导入/读取才正常。
						cwd = vim.fs.dirname(file),
						components = {
							"default",
							-- dock 就是 overseer 自己的底部面板，和 <leader>ot 是同一个窗口，
							-- 不会像 horizontal 那样在代码上方挤出一个分割。
							{ "open_output", direction = "dock", focus = false },
						},
					}
				end,
			},
		}
	end,
}
