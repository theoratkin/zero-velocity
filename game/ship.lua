Node = require "node"
local Ship = Node:extend()


function Ship:new(name, sprite, world, ui)
	self.super:new(name)
	self.name = name
	self.sprite = sprite 
	self.quad = sprite:getQuad(self.name)
	self.rotationspeed = 7
	self.angle = math.rad(180)
	self.children = {}
	self.pauseState = true
	self.active = false
	self.ui = ui
	self.ignorefirebutton = false

	self.scale = Vector(5, 5)

	self.position = Vector(
		love.graphics:getWidth() / 2,
		love.graphics:getHeight() / 2
	)

	self.body = love.physics.newBody(
		world,
		self.position.x,
		self.position.y,
		"static"
	)
	self.shape = love.physics.newRectangleShape(self.quad.w * 2, self.quad.h * 2)
	self.fixture = love.physics.newFixture(self.body, self.shape)
	self.fixture:setUserData(self)
	self.fixture:setSensor(true)

	self.sound = love.audio.newSource("res/ship_explosion.ogg", "static")
end


function Ship:keypressed(key, scancode, isrepeat)
end


function Ship:resize(w, h)
	self.position.x = w / 2
	self.position.y = h / 2
	self.body:setPosition(self.position.x, self.position.y)
end


function Ship:laser()
	return self.children[1]
end


function Ship:update(dt)
	if self.pauseState then
		return
	end
	if not self.active then
		self.body:setActive(false)
		self:laser():setActive(false)
		return
	else
		self.body:setActive(true)
	end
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
	    love.keyboard.isScancodeDown("l") or
	    love.keyboard.isScancodeDown(";") or
		axis > 0
	then
		self:rotate(self.rotationspeed * dt)
	end

	if  love.keyboard.isScancodeDown("left") or
	    love.keyboard.isScancodeDown("a") or
	    love.keyboard.isScancodeDown("h") or
	    love.keyboard.isScancodeDown("j") or
		axis < 0
	then
		self:rotate(self.rotationspeed * -dt)
	end

	if love.keyboard.isScancodeDown("space") or fireDown then
		if not self.ignorefirebutton then
			if self:laser():canFire() then
				self:laser():setActive(true)
			else
				self:laser():setActive(false)
			end
		end
	else
		self.ignorefirebutton = false
		self:laser():setActive(false)
	end

	self.body:setAngle(self.rotation)

	for k,v in pairs(self.children) do
		v:update(dt)
	end
end


function Ship:draw()
	if not self.active then
		return
	end
	for k,v in pairs(self.children) do
		v:draw()
	end
	self:drawcall(self.sprite, self.quad)
end


function Ship:setActive(state)
	self.active = state
end


function Ship:pause(state)
	self.pauseState = state
end


function Ship:setGameOverCallback(func)
	self.onGameOver = func
end


function Ship:onContact(a, b)
	if self.pauseState then
		return
	end
	if a:is(Ship) or b:is(Ship) then
		-- Ignore collision with lasers.
		if a:is(Laser) or b:is(Laser) then
			return
		end
		self.pauseState = true
		self:laser().sound:pause()
		if self.onGameOver ~= nil then
			self.sound:play()
			self.onGameOver()
		end
	end
end


return Ship;
