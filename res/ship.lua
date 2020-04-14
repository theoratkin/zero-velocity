Node = require "node"
local Ship = Node:extend()


function Ship:new(name, sprite)
	self.super:new(name)
	self.name = name
	self.sprite = sprite 
	self.quad = sprite:getQuad(self.name)
	self.rotationspeed = 10
	self.angle = math.rad(180)
	self.children = {}

	self.scale = Vector(5, 5)

	self.position = Vector(
		love.graphics:getWidth() / 2,
		love.graphics:getHeight() / 2
	)
end


function Ship:keypressed(key, scancode, isrepeat)
end


function Ship:update(dt)
	local joystick = love.joystick.getJoysticks()[1]
	local axis = 0
	local fireDown = false
	local treshold = 0.3
	if joystick ~= nil then
		axis = joystick:getAxis(1)
		fireDown = joystick:isDown(1)
		if math.abs(axis) < treshold then
			axis = 0
		end
	end

	if  love.keyboard.isScancodeDown("right") or
	    love.keyboard.isScancodeDown("d") or
		axis > 0
	then
		self:rotate(self.rotationspeed * dt)
	end

	if  love.keyboard.isScancodeDown("left") or
	    love.keyboard.isScancodeDown("a") or
		axis < 0
	then
		self:rotate(self.rotationspeed * -dt)
	end

	if love.keyboard.isScancodeDown("space") or fireDown then
		self.children[1].active = true 
		self.children[2].active = true 
	else
		self.children[1].active = false
		self.children[2].active = false
	end

	self.position = Vector(
		love.graphics:getWidth() / 2,
		love.graphics:getHeight() / 2
	)

	for k,v in pairs(self.children) do
		v:update(dt)
	end
end


function Ship:draw()
	for k,v in pairs(self.children) do
		v:draw()
	end
	self:drawcall(self.sprite, self.quad)
end


return Ship;
