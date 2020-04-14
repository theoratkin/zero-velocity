Node = require "node"
local Laser = Node:extend()

function Laser:new(name, sprite, ship)
	self.sprite = sprite
	self.name = name
	self.quad = sprite:getQuad(self.name)
	self.active = false
	if name == "laser2" then
		self.quad.ox = -5
		self.quad.oy = -14
	else
		self.quad.ox = 6
		self.quad.oy = -14
	end
	self.ship = ship

	self.position = Vector()
	self.scale = Vector(5, 5)
end

function Laser:update(dt)
	self.position.x = self.ship.position.x
	self.position.y = self.ship.position.y
	self.rotation = self.parent.rotation
end

function Laser:draw()
	if self.active then
		self:drawcall(self.sprite, self.quad)
	end
end

return Laser
