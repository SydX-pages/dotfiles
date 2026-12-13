-- 这里对所有已安装 parser 的文件类型都开启；没有 parser 的用 pcall 忽略错误。
vim.api.nvim_create_autocmd("FileType", {
	callback = function(args)
		pcall(vim.treesitter.start, args.buf)
	end,
})
