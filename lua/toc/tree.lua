local M = {}
local Node = {}
Node.__index = Node

local NuiNode = require("nui.tree").Node

function Node.new(data)
    local self = setmetatable({}, Node)
    self.data = data
    self.children = {}
    self.parent = nil
    self.section_no = nil
    self.child_no = 0
    return self
end
function Node.get_children(self)
    return self.children
end
function Node.append_child(self, child)
    table.insert(self.children, child)
end

local function get_root_level(levels, sections)
    for _, level in pairs(levels) do
        if #sections[level] > 0 then
            return level
        end
    end
    return 0
end

local function section_numbering(root_level)
    local count = 1
    local function get_numbering(node, level)
        local section_number = ""
        if node.parent == nil then
            if level == root_level then
                section_number = tostring(count)
                count = count + 1
            else section_number = section_number.rep("0.", level - root_level) .. "1"
            end
        else section_number = node.parent.section_no .. "." .. tostring(node.child_no)
        end
        return section_number
    end
    return get_numbering
end

function M.build_forest(content)
    local forest = {}
    local nodes = {}

    local levels = {}
    for level in pairs(content) do
        table.insert(levels, level)
    end
    table.sort(levels)

    local root_level = get_root_level(levels, content)
    local get_numbering = section_numbering(root_level)

    local malformed_count = 0
    for _, level in pairs(levels) do
        local sections = content[level]
        for _, section in ipairs(sections) do
            local node = Node.new(section)
            local parent = section.parent and nodes[section.parent]
            node.data.level = node.data.level - root_level
            node.parent = parent
            node.child_no = parent and #parent:get_children() + 1
            node.section_no = get_numbering(node, level)
            nodes[section.id] = node

            if parent == nil then
                if section.level == 0 then
                    table.insert(forest, node)
                else
                    table.insert(forest,malformed_count + 1, node)
                    malformed_count = malformed_count + 1
            end
            else
                parent:append_child(node)
            end
        end
    end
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
    return NuiNode(
        { text = node.data.section_name, level = node.data.level, line_nr = node.data.line_no, section_no = node.section_no},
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
