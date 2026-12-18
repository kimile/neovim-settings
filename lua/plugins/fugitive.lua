return {
    "tpope/vim-fugitive",
    config = function()
        -- status in a centered floating window (modal), like diffview's <leader>gv
        vim.keymap.set("n", "<leader>gs", function()
            local w, h = math.floor(vim.o.columns * 0.8), math.floor(vim.o.lines * 0.7)
            vim.api.nvim_open_win(vim.api.nvim_create_buf(false, true), true, {
                relative = "editor", border = "rounded", width = w, height = h,
                col = math.floor((vim.o.columns - w) / 2),
                row = math.floor((vim.o.lines - h) / 2) - 1,
            })
            vim.cmd("Git ++curwin")
        end, { desc = "Git status" })
        vim.keymap.set("n", "<leader>gc", ":Git commit<CR>",    { desc = "Git commit" })
        vim.keymap.set("n", "<leader>gp", ":Git push<CR>",      { desc = "Git push" })
        vim.keymap.set("n", "<leader>gl", ":Git pull<CR>",      { desc = "Git pull" })
        vim.keymap.set("n", "<leader>gb", ":Git blame<CR>",     { desc = "Git blame" })
        vim.keymap.set("n", "<leader>gd", ":Gdiffsplit<CR>",    { desc = "Git diff split" })
    end,
}
