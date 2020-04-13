Object = require "classic"
Vector = require "vector"
local Node = Object:extend()


function Node:new(name, parent)
	self.name = name
	self.parent = parent
	self.children = {}

	self.rotation = 0;
	self.position = Vector()
	self.scale = Vector()
end


-- Transform

function Node:rotate(angle)
	self.rotation = self.rotation + angle;
end

function Node:translate(position)
	self.position.x = self.position.x + position.x
	self.position.y = self.position.y + position.y
end

function Node:translate(x, y)
	self.position.x = self.position.x + x
	self.position.y = self.position.y + y
end

function Node:scale(scale)
	self.scale.x = self.scale.x + scale.x
	self.scale.y = self.scale.y + scale.y
end

function Node:scale(x, y)
	self.scale.x = self.scale.x + x
	self.scale.y = self.scale.y + y
end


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

function Node:drawcall(sprite, name)
	local quad = sprite:getQuad(name)
	love.graphics.draw(
		sprite:getImage(),
		quad.quad,
		self.position.x, self.position.y,
		self.rotation,
		self.scale.x, self.scale.y,
		quad.ox, quad.oy
	)
end


function Node:keypressed(key, scancode, isrepeat)
	for k,v in pairs(self.children) do
		v:keypressed(key, scancode, isrepeat)
	end
end


return Node
