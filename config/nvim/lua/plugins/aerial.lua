return {
	{
		"stevearc/aerial.nvim",
		-- 按 <leader>a 时才加载，默认在右侧显示大纲。
		cmd = { "AerialToggle" },
		opts = {
			layout = { default_direction = "right" },

			-- 默认顺序是 treesitter 优先，它的层级和 navic 不一样；
			-- navic 用的是 LSP 的 documentSymbol。把 lsp 放最前面，
			-- 两个插件看到的就是同一棵树。
			backends = { "lsp", "treesitter", "markdown", "asciidoc", "man" },

			-- 默认只显示类 / 函数 / 方法等；navic 会连字段、变量、
			-- 命名空间一起显示。false = 全部显示，和 navic 对齐。
			filter_kind = false,

			-- 默认是 true：在大纲里展开/折叠节点时，会把源码窗口的
			-- foldlevel 一起改掉。源码用的是 treesitter 折叠，所以
			-- 在 outline 里按 zM 会把整个文件也收起来。
			-- 关掉它，大纲和文件的折叠就互不影响。
			link_tree_to_folds = false,
		},
	},
}
