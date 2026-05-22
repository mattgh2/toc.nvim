local M = {}
-- Helper function to grab the parent
local function get_parent(level, previous_sections)
    local i = #previous_sections
    print(i)
    while i > 0 and level <= previous_sections[i].level do
        i = i - 1
    end
    return i > 0 and previous_sections[i].id or nil
end
function M.parse_lines(bufnr)
    local sections = {}
    local previous_sections = {}
    local patterns = {
        "\\part%{(.-)%}",
        "\\chapter%{(.-)%}",
        "\\section%{(.-)%}",
        "\\subsection%{(.-)%}",
        "\\subsubsection%{(.-)%}",
    }
    local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
    for j, line in ipairs(lines) do
        line = line:match("^(.-)%%") or line
        local match
        local level
        for i, pattern in ipairs(patterns) do
            local m = line:match(pattern)
            if m then
                match = m
                level = i
            end
        end
        if match then
            local section = {
                line_no = j,
                id = j,
                section_name = match,
                level = level,
            }
            section.parent = get_parent(level, previous_sections)
            table.insert(previous_sections, section)
            sections[level] = sections[level] or {}
            table.insert(sections[level], section)
        end
    end
    return sections
end
return M
