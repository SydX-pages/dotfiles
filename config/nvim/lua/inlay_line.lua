-- 只显示光标所在行的 inlay hints。
--
-- nvim 的 vim.lsp.inlay_hint.enable() 只能按 buffer 开关（filter 只有 bufnr），
-- 没有按行过滤的选项。所以这里绕开 nvim 的渲染：
--   1. 关闭该 buffer 的原生 hints
--   2. 光标停下 150ms 后，直接向 LSP 请求「当前行」范围的 textDocument/inlayHint
--   3. 用 extmark 自己画出来
local M = {}

local ns = vim.api.nvim_create_namespace("user.inlay_line")
local timers = {} -- bufnr -> uv_timer_t
local tokens = {} -- bufnr -> number，用来丢弃过期的响应
local autos = {} -- bufnr -> augroup id

local function resolve(bufnr)
    if bufnr == nil or bufnr == 0 then
        return vim.api.nvim_get_current_buf()
    end
    return bufnr
end

local function label_text(label)
    if type(label) == "string" then
        return label
    end
    local out = {}
    for _, part in ipairs(label) do
        out[#out + 1] = part.value or ""
    end
    return table.concat(out)
end

local function stop(bufnr)
    local t = timers[bufnr]
    if t then
        t:stop()
        if not t:is_closing() then
            t:close()
        end
        timers[bufnr] = nil
    end
    if autos[bufnr] then
        pcall(vim.api.nvim_del_augroup_by_id, autos[bufnr])
        autos[bufnr] = nil
    end
    tokens[bufnr] = nil
    if vim.api.nvim_buf_is_valid(bufnr) then
        vim.api.nvim_buf_clear_namespace(bufnr, ns, 0, -1)
    end
end

local function render(bufnr, lnum)
    local clients = vim.lsp.get_clients({ bufnr = bufnr, method = "textDocument/inlayHint" })
    if #clients == 0 then
        return
    end

    local ok, line = pcall(vim.api.nvim_buf_get_lines, bufnr, lnum, lnum + 1, false)
    if not ok or not line[1] then
        return
    end
    line = line[1]

    local token = (tokens[bufnr] or 0) + 1
    tokens[bufnr] = token

    for _, client in ipairs(clients) do
        client:request("textDocument/inlayHint", {
            textDocument = vim.lsp.util.make_text_document_params(bufnr),
            range = {
                start = { line = lnum, character = 0 },
                ["end"] = { line = lnum + 1, character = 0 },
            },
        }, function(err, result)
            if err or tokens[bufnr] ~= token then
                return
            end
            if not vim.api.nvim_buf_is_valid(bufnr) then
                return
            end
            if vim.api.nvim_get_current_buf() ~= bufnr then
                return
            end
            if vim.api.nvim_win_get_cursor(0)[1] - 1 ~= lnum then
                return
            end

            vim.api.nvim_buf_clear_namespace(bufnr, ns, 0, -1)

            local encoding = client.offset_encoding or "utf-16"
            for _, hint in ipairs(result or {}) do
                if hint.position.line == lnum then
                    local col = hint.position.character
                    if encoding == "utf-16" then
                        col = vim.str_byteindex(line, col, true)
                    elseif encoding == "utf-32" then
                        col = vim.str_byteindex(line, col, false)
                    end
                    col = math.max(0, math.min(col, #line))

                    local text = label_text(hint.label)
                    if hint.paddingLeft then
                        text = " " .. text
                    end
                    if hint.paddingRight then
                        text = text .. " "
                    end

                    pcall(vim.api.nvim_buf_set_extmark, bufnr, ns, lnum, col, {
                        virt_text = { { text, "Comment" } },
                        virt_text_pos = "inline",
                        hl_mode = "combine",
                    })
                end
            end
        end)
    end
end

local function schedule(bufnr)
    if vim.b[bufnr].inlay_mode ~= "line" then
        return
    end

    local t = timers[bufnr]
    if not t then
        t = vim.uv.new_timer()
        timers[bufnr] = t
    end
    t:stop()
    t:start(150, 0, vim.schedule_wrap(function()
        if not vim.api.nvim_buf_is_valid(bufnr) then
            return
        end
        if vim.b[bufnr].inlay_mode ~= "line" then
            return
        end
        local win = vim.api.nvim_get_current_win()
        if vim.api.nvim_win_get_buf(win) ~= bufnr then
            return
        end
        render(bufnr, vim.api.nvim_win_get_cursor(win)[1] - 1)
    end))
end

---@param mode "line"|"all"|"off"
function M.set(bufnr, mode)
    bufnr = resolve(bufnr)
    vim.b[bufnr].inlay_mode = mode

    if mode == "line" then
        -- 关掉 nvim 原生的整屏 hints，改用我们自己的单行渲染
        vim.lsp.inlay_hint.enable(false, { bufnr = bufnr })

        if not autos[bufnr] then
            local group = vim.api.nvim_create_augroup("user_inlay_line_" .. bufnr, { clear = true })
            autos[bufnr] = group
            vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI", "BufEnter", "InsertLeave" }, {
                group = group,
                buffer = bufnr,
                callback = function()
                    schedule(bufnr)
                end,
            })
            vim.api.nvim_create_autocmd({ "BufLeave", "BufHidden", "BufWipeout" }, {
                group = group,
                buffer = bufnr,
                callback = function()
                    if vim.api.nvim_buf_is_valid(bufnr) then
                        vim.api.nvim_buf_clear_namespace(bufnr, ns, 0, -1)
                    end
                end,
            })
        end
        schedule(bufnr)
    else
        stop(bufnr)
        vim.lsp.inlay_hint.enable(mode == "all", { bufnr = bufnr })
    end
end

--- 立刻渲染一次（调试用）
function M.show_now(bufnr)
    bufnr = resolve(bufnr)
    render(bufnr, vim.api.nvim_win_get_cursor(0)[1] - 1)
end

return M
