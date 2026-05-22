local M = {}

function M.find_match(patterns)
    return function(line)
        local match
        local level
        for i, pattern in ipairs(patterns) do
            local m = line:match(pattern)
            if m then
                match = m
                level = i
                break
            end
        end
        if match then
            return {match = match, level = level}
        end
        return nil
    end
end

return M
