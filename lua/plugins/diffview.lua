return {
    "sindrets/diffview.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    cmd = { "DiffviewOpen", "DiffviewFileHistory", "DiffviewClose" },
    keys = {
        { "<leader>gv", "<cmd>DiffviewOpen<CR>",            desc = "Diffview: all changes" },
        { "<leader>gf", "<cmd>DiffviewFileHistory %<CR>",   desc = "Diffview: file history" },
        { "<leader>gF", "<cmd>DiffviewFileHistory<CR>",     desc = "Diffview: repo history" },
        { "<leader>gq", "<cmd>DiffviewClose<CR>",           desc = "Diffview: close" },
    },
    opts = function()
        -- focus starts in the file panel; scrollbind only syncs once a diff pane is current
        local function focus_main()
            vim.schedule(function()
                local view = require("diffview.lib").get_current_view()
                local main = view and view.cur_layout and view.cur_layout:get_main_win()
                if main and vim.api.nvim_win_is_valid(main.id) then
                    vim.api.nvim_set_current_win(main.id)
                end
            end)
        end
        -- scrollbind only syncs when the scrolled window is current; wheel scrolls the
        -- window under the mouse without focusing it, so focus it first
        local function wheel_focus(bufnr)
            for key, ctrl in pairs({ ["<ScrollWheelUp>"] = "\25", ["<ScrollWheelDown>"] = "\5" }) do
                vim.keymap.set({ "n", "v" }, key, function()
                    local win = vim.fn.getmousepos().winid
                    if win > 0 and win ~= vim.api.nvim_get_current_win() then
                        vim.api.nvim_set_current_win(win)
                    end
                    vim.cmd("normal! 3" .. ctrl)
                end, { buffer = bufnr, silent = true })
            end
        end
        return {
            enhanced_diff_hl = true,
            view = {
                default = { layout = "diff2_horizontal" },
            },
            hooks = {
                -- fires on open and whenever a diff pane loads a file (file switch)
                diff_buf_win_enter = function(bufnr)
                    wheel_focus(bufnr)
                    focus_main()
                end,
            },
        }
    end,
}
