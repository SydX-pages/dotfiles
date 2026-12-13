-- 让 aerial 在 .astro 文件里同时显示：
--   * treesitter 后端从 astro 语法树里提取的 HTML/组件结构
--   * LSP（astro-language-server）提供的 script 部分符号
--
-- aerial 一次只会选用一个后端，所以这里在 treesitter 的
-- post_add_all_symbols 回调里同步请求一次 documentSymbol，再把结果拼到前面。

local M = {}

-- astro-language-server 刚启动时可能还没准备好，会先返回空结果；
-- 这里记录每个 buffer 的补试次数，拿到符号后就不再重试。
local retry_state = {}
local MAX_RETRIES = 6
local RETRY_DELAY = 800

---@param syntax_tree TSTree?
---@return integer?, integer?
local function frontmatter_range(syntax_tree)
    if not syntax_tree then
        return nil, nil
    end
    local root = syntax_tree:root()
    for node in root:iter_children() do
        if node:type() == "frontmatter" then
            local start_row, _, end_row = node:range()
            return start_row + 1, end_row + 1
        end
    end
    return nil, nil
end

local function convert_range(range)
    if not range then
        return nil
    end
    return {
        lnum = range.start.line + 1,
        col = range.start.character,
        end_lnum = range["end"].line + 1,
        end_col = range["end"].character,
    }
end

---把 LSP DocumentSymbol[] 转成 aerial.Symbol 树
---@param symbols table
---@param bufnr integer
---@param parent table?
---@param level integer
---@param include_kind table<string, boolean>
local function process_symbols(symbols, bufnr, parent, level, include_kind)
    local list = {}
    local max_line = vim.api.nvim_buf_line_count(bufnr)

    for _, symbol in ipairs(symbols or {}) do
        local range = (symbol.location and symbol.location.range) or symbol.range
        local kind = vim.lsp.protocol.SymbolKind[symbol.kind] or "Unknown"

        if range and include_kind[kind] and type(symbol.name) == "string" then
            local item = vim.tbl_deep_extend("force", {
                kind = kind,
                name = (symbol.name:gsub("\n.*", "")),
                level = level,
                parent = parent,
                selection_range = convert_range(symbol.selectionRange),
            }, convert_range(range))
            item.end_lnum = math.min(item.end_lnum, max_line)

            if symbol.children then
                item.children = process_symbols(symbol.children, bufnr, item, level + 1, include_kind)
            end
            table.insert(list, item)
        elseif symbol.children then
            -- 父节点不在 filter_kind 里时，把子节点提升到当前层
            vim.list_extend(list, process_symbols(symbol.children, bufnr, parent, level, include_kind))
        end
    end

    table.sort(list, function(a, b)
        local ar = a.selection_range or a
        local br = b.selection_range or b
        if ar.lnum == br.lnum then
            return ar.col < br.col
        end
        return ar.lnum < br.lnum
    end)

    return list
end

---@param bufnr integer
local function schedule_retry(bufnr)
    local state = retry_state[bufnr]
    if not state then
        state = { attempts = 0, pending = false }
        retry_state[bufnr] = state
    end
    if state.pending or state.attempts >= MAX_RETRIES then
        return
    end

    state.attempts = state.attempts + 1
    state.pending = true
    vim.defer_fn(function()
        state.pending = false
        if not vim.api.nvim_buf_is_valid(bufnr) then
            retry_state[bufnr] = nil
            return
        end
        local backends = require("aerial.backends")
        if backends.is_backend_attached(bufnr, "treesitter") then
            pcall(require("aerial").refetch_symbols, bufnr)
        else
            retry_state[bufnr] = nil
        end
    end, RETRY_DELAY)
end

---@param bufnr integer
---@param items aerial.Symbol[]
---@param ctx table
function M.post_add_all_symbols(bufnr, items, ctx)
    if ctx.backend_name ~= "treesitter" or ctx.lang ~= "astro" then
        return items
    end
    if vim.bo[bufnr].filetype ~= "astro" then
        return items
    end

    local client = require("aerial.backends.lsp.util").get_client(bufnr)
    if not client or not client.server_capabilities.documentSymbolProvider then
        return items
    end

    -- request_sync 内部会 vim.wait；在 fast event 里会失败，交给 pcall 静默跳过
    local ok, response = pcall(
        client.request_sync,
        client,
        "textDocument/documentSymbol",
        { textDocument = vim.lsp.util.make_text_document_params(bufnr) },
        1000,
        bufnr
    )
    if not ok then
        -- 例如 fast event 里不能 vim.wait，直接放弃这次合并
        return items
    end
    if not response then
        -- 超时：server 可能还在初始化，过一会再试
        schedule_retry(bufnr)
        return items
    end
    if response.err then
        return items
    end
    if not response.result or #response.result == 0 then
        schedule_retry(bufnr)
        return items
    end

    local script_items = process_symbols(
        response.result,
        bufnr,
        nil,
        0,
        require("aerial.config").get_filter_kind_map(bufnr)
    )

    -- astro-language-server 也会把模板表达式里的符号一起返回，这里只保留
    -- frontmatter（第一个 --- ... ---）中的 script 符号
    local fm_start, fm_end = frontmatter_range(ctx.syntax_tree)
    if fm_start then
        local filtered = {}
        for _, item in ipairs(script_items) do
            if item.lnum <= fm_end and item.end_lnum >= fm_start then
                table.insert(filtered, item)
            end
        end
        script_items = filtered
    end

    if #script_items == 0 then
        return items
    end

    retry_state[bufnr] = nil

    -- frontmatter / script 在文件顶部，放到 HTML 结构前面
    return vim.list_extend(script_items, items)
end

---LSP 晚于 aerial 第一次取符号时，attached 之后再刷新一次，保证 script 部分能合并进来
function M.setup()
    vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("AstroAerialSymbols", { clear = true }),
        callback = function(args)
            local client = vim.lsp.get_client_by_id(args.data.client_id)
            if not client or client.name ~= "astro" then
                return
            end
            if vim.bo[args.buf].filetype ~= "astro" then
                return
            end
            vim.defer_fn(function()
                if not vim.api.nvim_buf_is_valid(args.buf) then
                    return
                end
                if require("aerial.backends").get_attached_backend(args.buf) then
                    pcall(require("aerial").refetch_symbols, args.buf)
                end
            end, 300)
        end,
    })
end

return M
