Node = require "node"
local Asteroid = Node:extend()

function Asteroid:new(sprite, ship)
	self.index = love.math.random(1, 3)
	self.name = "asteroid" .. self.index
	self.sprite = sprite
	self.quad = self.sprite:getQuad(self.name)
	self.scale = Vector(5, 5)
	self.ship = ship
	self:reset()
end


function Asteroid:reset()
	-- Determening rotation
	local rotationdir  = love.math.random(1, 2)
	if rotationdir == 2 then rotationdir = -1 end
	self.rotationspeed = love.math.random(1, 3) * rotationdir

	-- Determening angle of approach
	local angle = math.rad(love.math.random(0, 360))
	self.dir = Vector(math.cos(angle), math.sin(angle))
	local w = love.graphics:getWidth()
	local h = love.graphics:getHeight()
	local diag = math.sqrt(w * w + h * h) / 2;
	local distance = love.math.random(diag + 50, diag + 300)
	self.position = self.ship.position + self.dir * distance

	self.speed = -love.math.random(50, 80)
end


function Asteroid:update(dt)
	self:rotate(self.rotationspeed * dt)
	self:translate(self.dir * dt * self.speed)
end


function Asteroid:draw()
	self:drawcall(self.sprite, self.quad)
end


return Asteroid
