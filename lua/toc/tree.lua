local M = {}
local NuiNode = require("nui.tree").Node
local Node = require("toc.node")

local function section_numbering(root_level)
    local major_number = 1
    local document_root = {1,1,1,1,1}
    local function get_numbering(node, level)
        local section_number = ""
        if node.parent == nil then
            if level == root_level then
                section_number = tostring(major_number)
                major_number = major_number + 1
            else
                section_number = section_number.rep("0.", level - root_level) .. document_root[level]
                document_root[level] = document_root[level] + 1
            end
        else section_number = node.parent.section_no .. "." .. string.rep("0.", level - node.parent.data.level - 1) .. tostring(node.child_no)
        end
        return section_number
    end
    return get_numbering
end

local function apply_numbering(root, get_numbering)
    local q = {}
    table.insert(q, root)
    while #q > 0 do
        local current = q[1]
        for _, child in ipairs(current:get_children()) do
            table.insert(q, child)
        end
        current.section_no = get_numbering(current, current.data.level)
        table.remove(q, 1)
    end
end


local function get_parent(level, previous_nodes)
    local i = #previous_nodes
    while i > 0 and level <= previous_nodes[i].data.level do
        i = i - 1
    end
    return i > 0 and previous_nodes[i] or nil
end

function M.build_forest(bufnr)
    local root_level = 5
    local previous_nodes = {}
    local forest = {}

    local patterns = {
        "\\part%{(.-)%}",
        "\\chapter%{(.-)%}",
        "\\section%{(.-)%}",
        "\\subsection%{(.-)%}",
        "\\subsubsection%{(.-)%}",
    }

    local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)

    local find_match = require("toc.buf_util").find_match(patterns)

    for i, line in ipairs(lines) do
        line = line:match("^(.-)%%") or line
        local match = find_match(line)
        if match then
            local section = {
                line_no = i,
                id = i,
                section_name = match.match,
                level = match.level,
            }
            root_level = math.min(root_level, section.level)

            local node = Node.new(section)
            local parent_node = get_parent(node.data.level, previous_nodes)

            node.parent = parent_node

            if parent_node then
            local child_count = parent_node.child_counts[section.level]
                node.child_no = child_count + 1
                parent_node.child_counts[section.level] = child_count + 1
            end

            if node.parent == nil then
                table.insert(forest, node)
            else
                Node.append_child(parent_node, node)
            end
            table.insert(previous_nodes, node)
        end
    end

    local get_numbering = section_numbering(root_level)
    for _, root in ipairs(forest) do
        apply_numbering(root, get_numbering)
    end

    return {root_level = root_level , forest = forest}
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
