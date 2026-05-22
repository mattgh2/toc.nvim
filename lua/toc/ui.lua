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
      top = " Table of Contents ",
      top_align = "center",
      bottom = " <CR> jump  q close ",
      bottom_align = "right",
    },
    padding = { top = 1, bottom = 1, left = 2, right = 2 },
  },
  position = "50%",
  size = {
    width = math.min(60, math.floor(vim.o.columns * 0.4)),
    height = math.min(30, math.floor(vim.o.lines * 0.6)),
  },
  buf_options = {
    modifiable = false,
    readonly = true,
    filetype = "toc",
  },
  win_options = {
    cursorline = true,
    number = false,
    relativenumber = false,
    signcolumn = "no",
    wrap = false,
    winhighlight = "Normal:Normal,FloatBorder:FloatBorder,CursorLine:CursorLine",
  },
  zindex = 50,
})
function M.open_menu()
    local bufnr = vim.api.nvim_get_current_buf()
    popup:mount()
    local t = require("toc.tree").build_forest(bufnr)
    local root_level, forest = t.root_level, t.forest

    local tree = NuiTree({
        bufnr = popup.bufnr,
        nodes = require("toc.tree").build_table(forest),

        prepare_node = function(node)
            local line = NuiLine()
            line:append(string.rep("  ", node.level  - root_level))
            if node:has_children() then
                line:append(node:is_expanded() and " " or " ")
            else
                line:append("  ")
            end
            line:append(NuiText(node.section_no .. " " ..  node.text, "TocH" .. tostring(node.level)))
            return line
        end,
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

    popup:map("n", "<CR>", function()
        local node = tree:get_node()
        popup:unmount()
        print(node.line_no)
        vim.api.nvim_win_set_cursor(0, {node.line_nr, 0})
    end)
    popup:map("n", "q", function()
        popup:unmount()
    end, { noremap = true })

    popup:on(event.BufEnter, function()
        vim.api.nvim_win_set_option(popup.winid, "cursorline", true)
        vim.api.nvim_win_set_option(popup.winid, "cursorlineopt", "line")
    end)
    tree:render()
end

return M
