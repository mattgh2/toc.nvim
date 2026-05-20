local M = {}
local Node = {}
Node.__index = Node

local NuiNode = require("nui.tree").Node
local NuiText = require("nui.text")


function Node.new(data)
    local self = setmetatable({}, Node)
    self.data = data
    self.children = {}
    self.parent = nil
    return self
end
function Node.get_children(self)
    return self.children
end
function Node.append_child(self,child)
    table.insert(self.children, child)
end

function M.build_forest(content)
    local forest = {}
    local root = nil
    local current_sub = nil
    for _, line in ipairs(content) do
        local level = line.level
        local current = Node.new(line)
        if level == 1 then
            if root then table.insert(forest,root) end
            root = current
        elseif level == 2 then
            if root then table.insert(Node.get_children(root), current) end
            current_sub = current
        else
            if current_sub then table.insert(Node.get_children(current_sub), current) end
        end
    end
    if root then table.insert(forest, root) end
    return forest
end

local function dfs(node)
    if node == nil then
        return nil
    end
    local nui_children = {}
    for _, child in ipairs(Node.get_children(node)) do
        local nui_child = dfs(child)
        if nui_child then
            table.insert(nui_children, nui_child)
        end
    end
    local text = NuiText(node.data.section_name, "TocH" .. tostring(node.data.level))
    return NuiNode(
        { text = text, level = node.data.level, line_nr = node.data.line_no },
        nui_children
    )
end

function M.build_table(forest)
    local t = {}
    for _, root in ipairs(forest) do
        table.insert(t, dfs(root))
    end
    return t
end

M.Node = Node
return M
