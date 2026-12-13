return {
    {
        "folke/tokyonight.nvim",
        lazy = false,
        priority = 1000,
        opts = {
            style = "storm",
            transparent = true,
            styles = {
                sidebars = "transparent",
            },
            -- tokyonight 构建高亮时调用它；只改这里点名的组。
            on_highlights = function(hl, colors)
                -- 当前行号：保留亮粉色。
                hl.CursorLineNr = { fg = "#f92aad", bold = true }

                -- 状态栏画在 StatusLine 之上：状态栏区块若 bg = NONE，
                -- 就会露出这层背景。清掉它，lualine 的透明区块才能露出终端背景。
                for _, name in ipairs({ "StatusLine", "StatusLineNC" }) do
                    local value = hl[name]
                    if type(value) == "table" then
                        value.bg = "none"
                    end
                end

                -- 浮窗（LSP 悬浮、诊断、函数签名）和弹出菜单（命令行补全、blink.cmp）
                -- 画在 NormalFloat / Pmenu / BlinkCmp* 上。清掉背景，
                -- 让终端背景透出来。
                for _, name in ipairs({
                    "NormalFloat",
                    "FloatBorder",
                    "FloatTitle",
                    "Pmenu",
                    "PmenuSbar",
                    "PmenuThumb",
                    "PmenuKind",
                    "PmenuKindSel",
                    "PmenuExtra",
                    "PmenuExtraSel",
                    "PmenuMatch",
                    "PmenuMatchSel",
                    "BlinkCmpMenu",
                    "BlinkCmpMenuBorder",
                    "BlinkCmpDoc",
                    "BlinkCmpDocBorder",
                    "BlinkCmpSignatureHelp",
                    "BlinkCmpSignatureHelpBorder",
                }) do
                    local value = hl[name]
                    if type(value) == "table" then
                        value.bg = "none"
                    end
                end

                -- 菜单选中项：用一块 tokyonight 的 Visual 色，
                -- 否则清掉背景后就分不清光标在哪一项。
                hl.PmenuSel = { fg = colors.fg, bg = colors.bg_visual }
                hl.BlinkCmpMenuSelection = { fg = colors.fg, bg = colors.bg_visual }

                -- 行尾诊断文字：保留严重级别的文字颜色，去掉背景色块。
                for _, name in ipairs({
                    "DiagnosticVirtualTextError",
                    "DiagnosticVirtualTextWarn",
                    "DiagnosticVirtualTextInfo",
                    "DiagnosticVirtualTextHint",
                    "DiagnosticVirtualTextOk",
                }) do
                    local value = hl[name]
                    if type(value) == "table" then
                        value.bg = "none"
                    end
                end

                -- aerial 当前符号行：tokyonight 把它链接到 LspInlayHint（带背景），
                -- 这里只留文字颜色。
                hl.AerialLine = { fg = colors.dark3, bg = "none" }

                -- 缩进参考线：暗青色，比注释灰（#565f89）和行号灰（#3b4261）
                -- 都暗，但带一点青色相，能区分开。
                hl.MiniIndentscopeSymbol = { fg = colors.terminal_black }
                hl.MiniIndentscopeSymbolOff = { fg = colors.terminal_black }

                -- Markdown 标题：tokyonight 会给每一级标题加一层淡色背景，去掉。
                for i = 1, 6 do
                    local value = hl["@markup.heading." .. i .. ".markdown"]
                    if type(value) == "table" then
                        value.bg = "none"
                    end
                end
            end,
        },
        config = function(_, opts)
            require("tokyonight").setup(opts)
            vim.cmd.colorscheme("tokyonight")
        end,
    },
}
