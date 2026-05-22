local M = {}
local function setup_highlights()
    local function resolve(group)
        local h = vim.api.nvim_get_hl(0, { name = group, link = false }).fg
        if h == nil then
            error("highlight group " .. group .. " is nil")
        end
        return h and string.format("#%06x", h) or nil
    end
    -- vim.api.nvim_set_hl(0, "TocH1", {fg=resolve("Function")})
    -- vim.api.nvim_set_hl(0, "TocH2", {fg=resolve("Function")})
    -- vim.api.nvim_set_hl(0, "TocH3", {fg=resolve("Function")})
    -- vim.api.nvim_set_hl(0, "TocH2", {fg="#0c4acf"})
    -- vim.api.nvim_set_hl(0, "TocH3", {fg="#cf0c2a"})
    vim.api.nvim_set_hl(0, "TocH1",         { fg = "#e06c75", bold = true })
    vim.api.nvim_set_hl(0, "TocH2",      { fg = "#e5c07b", bold = true })
    vim.api.nvim_set_hl(0, "TocH3",      { fg = "#98c379" })
    vim.api.nvim_set_hl(0, "TocH4",   { fg = "#61afef" })
    vim.api.nvim_set_hl(0, "TocH5",{ fg = "#c678dd", italic = true })
end

function M.setup(opts)
    vim.api.nvim_create_user_command("TOC", function()
        require("toc.ui").open_menu()
    end, {})

    vim.api.nvim_create_autocmd("ColorScheme", { callback = setup_highlights })
    setup_highlights()
end
return M
