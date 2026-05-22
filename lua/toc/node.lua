local Node = {}
Node.__index = Node

function Node.new(data)
    local self = setmetatable({}, Node)
    self.data = data
    self.children = {}
    self.parent = nil
    self.section_no = nil
    self.child_no = 0
    self.child_counts = {0,0,0,0,0}
    return self
end
function Node.get_children(self)
    return self.children
end
function Node.append_child(self, child)
    table.insert(self.children, child)
end
return Node
