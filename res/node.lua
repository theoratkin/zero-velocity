Object = require "classic"
local Node = Object:extend()


function Node:new(name, parent)
	self.transform = love.math.newTransform()
	self.children = {}
	self.parent = parent
	self.name = name
end


-- Transform


-- Hierarchy

function Node:setParent(parent)
	if parent then
		parent:remove(self)
	end
	self.parent = parent
end


function Node:add(node)
	table.insert(self.children, node);
end


function Node:remove(name)
	self.children[name]:setParent(nil)
	table.remove(self.children, self:get(name))
end


function Node:get(name)
	for k,v in pairs(self,children) do
		if k == name then
			return v
		end
	end
end


function Node:count()
	return #self.children
end


-- Callbacks

function Node:update(dt)
	for k,v in pairs(self.children) do
		v:update(dt)
	end
end


function Node:draw()
	for k,v in pairs(self.children) do
		v:draw()
	end
end


function Node:keypressed(key, scancode, isrepeat)
	for k,v in pairs(self.children) do
		v:keypressed(key, scancode, isrepeat)
	end
end


return Node
