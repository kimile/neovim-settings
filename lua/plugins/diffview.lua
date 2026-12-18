return {
    "sindrets/diffview.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    cmd = { "DiffviewOpen", "DiffviewFileHistory", "DiffviewClose" },
    keys = {
        { "<leader>gv", "<cmd>DiffviewOpen<CR>",            desc = "Diffview: all changes" },
        { "<leader>gf", "<cmd>DiffviewFileHistory %<CR>",   desc = "Diffview: file history" },
        { "<leader>gF", "<cmd>DiffviewFileHistory<CR>",     desc = "Diffview: repo history" },
        {
            "<leader>gq",
            function()
                -- close the fugitive status float if open, else the diffview
                for _, win in ipairs(vim.api.nvim_list_wins()) do
                    if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "fugitive" then
                        vim.api.nvim_win_close(win, true)
                        return
                    end
                end
                vim.cmd("DiffviewClose")
            end,
            desc = "Close fugitive status / diffview",
        },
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
        -- real files diffview loads (working-tree side) would stay in the bufferline;
        -- unlist those that weren't already open and wipe them when the view closes
        local preexisting, opened = {}, {}
        local function track(bufnr)
            if vim.bo[bufnr].buftype ~= "" or preexisting[bufnr] then return end
            if vim.api.nvim_buf_get_name(bufnr):match("^diffview://") then return end
            opened[bufnr] = true
            vim.bo[bufnr].buflisted = false
        end
        return {
            enhanced_diff_hl = true,
            view = {
                default = { layout = "diff2_horizontal" },
            },
            hooks = {
                -- fires on open and whenever a diff pane loads a file (file switch)
                view_opened = function()
                    preexisting, opened = {}, {}
                    for _, b in ipairs(vim.api.nvim_list_bufs()) do
                        if vim.bo[b].buflisted then preexisting[b] = true end
                    end
                end,
                view_closed = function()
                    local mine = opened
                    opened = {}
                    vim.schedule(function()
                        for b in pairs(mine) do
                            if vim.api.nvim_buf_is_valid(b) and not vim.bo[b].modified
                                and #vim.fn.win_findbuf(b) == 0 then
                                pcall(vim.api.nvim_buf_delete, b, {})
                            end
                        end
                    end)
                end,
                diff_buf_win_enter = function(bufnr)
                    track(bufnr)
                    wheel_focus(bufnr)
                    focus_main()
                end,
            },
        }
    end,
}
