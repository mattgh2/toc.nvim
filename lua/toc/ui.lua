local Layout = require("nui.layout")
local Popup = require("nui.popup")
local Menu = require("nui.menu")
local event = require("nui.utils.autocmd").event
local NuiTree = require("nui.tree")
local NuiLine = require("nui.line")
local NuiText = require("nui.text")

local M = {}

local popup = Popup({
  enter = true,
  focusable = true,
  border = {
    style = "rounded",
    text = {
        top = "Table of Contents",
        top_align = "center"
    },
    padding = { top = 1, bottom = 1, left = 1, right = 1},
  },
  position = "50%",
  size = {
    width = "40%",
    height = "60%",
  },
})

function M.open_menu()
    local buf = vim.api.nvim_get_current_buf()
    popup:mount()
    local sections = require("toc.buf_util").parse_lines(buf)
    local forest = require("toc.tree").build_forest(sections)

    local tree = NuiTree({
        bufnr = popup.bufnr,
        nodes = require("toc.tree").build_table(forest),
    })
    popup:map("n", "l", function()
        local node = tree:get_node()
        if node:expand() then
            tree:render()
        end
    end)
    popup:map("n", "h", function()
        local node = tree:get_node()
        if node:collapse() then
            tree:render()
        end
    end)
    popup:on(event.BufEnter, function()
        vim.api.nvim_win_set_option(popup.winid, "cursorline", true)
        vim.api.nvim_win_set_option(popup.winid, "cursorlineopt", "line")
    end)
    tree:render()
end

return M
