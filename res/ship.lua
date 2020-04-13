Node = require "node"
local Ship = Node:extend()


function Ship:new(name, texture)
	self.super:new(name)
	self.texture = texture
	self.quad = name
	self.rotationspeed = 10

	self.angle = math.rad(180)
	self.transform:setTransformation(
		love.graphics:getWidth() / 2,
		love.graphics:getHeight() / 2,
		self.angle, -- angle
		5, 5,       -- scale
		6, 7,       -- origin offset
		0, 0        -- shearing
	)
end


function Ship:keypressed(key, scancode, isrepeat)
end


function Ship:update(dt)
	local joystick = love.joystick.getJoysticks()[1]
	local axis = 0
	local treshold = 0.3
	if joystick ~= nil then
		axis = joystick:getAxis(1)
		if math.abs(axis) < treshold then
			axis = 0
		end
	end

	if love.keyboard.isScancodeDown("right") or
		 axis > 0
	then
		self.angle = self.angle + self.rotationspeed * dt;
		-- self.transform:rotate(self.rotationspeed * -dt)
	end

	if love.keyboard.isScancodeDown("left") or
		axis < 0
	then
		self.angle = self.angle + self.rotationspeed * -dt;
		-- self.transform:rotate(self.rotationspeed * dt)
	end
end


function Ship:draw()
	love.graphics.draw(
		self.texture:getImage(),
		self.texture:getQuad(self.quad),
		--self.transform
		love.graphics:getWidth() / 2,
		love.graphics:getHeight() / 2,
		self.angle,    -- angle
		5, 5, -- scale
		6, 7, -- origin offset
		0, 0  -- shearing
	)
end


return Ship;
