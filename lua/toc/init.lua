local M = {}
local function setup_highlights()
    vim.api.nvim_set_hl(0, "TocH1", { link = "Title" })
    vim.api.nvim_set_hl(0, "TocH2", { link = "Function" })
    vim.api.nvim_set_hl(0, "TocH3", { link = "String" })
    vim.api.nvim_set_hl(0, "TocH4", { link = "Identifier" })
    vim.api.nvim_set_hl(0, "TocH5", { link = "Comment" })
end

function M.setup(opts)
    vim.api.nvim_create_user_command("TOC", function()
        require("toc.ui").open_menu()
    end, {})

    vim.api.nvim_create_autocmd("ColorScheme", { callback = setup_highlights })
    setup_highlights()
end
return M
