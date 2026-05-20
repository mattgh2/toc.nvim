local NuiText = require("nui.text")

local text = NuiText("Something Went Wrong!", {
})

local bufnr, ns_id, linenr_start, byte_start = 0, -1, 1, 0

text:render(bufnr, ns_id, linenr_start, byte_start)
