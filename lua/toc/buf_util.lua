local M = {}
function M.parse_lines(bufnr)
    local sections = {}
    local patterns = {
        "\\section%{(.-)%}",
        "\\subsection%{(.-)%}",
        "\\subsubsection%{(.-)%}",
    }
    local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
    for j, line in ipairs(lines) do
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
            table.insert(sections, {line_no = j, section_name = match, level = level})
        end
    end
    return sections
end
return M
