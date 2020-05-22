Object = require "classic"
Event = require "event"
local Ship = Object:extend()


function Ship:new(name, sprite, world, input)
	self.sprite = sprite 
	self.quad = sprite:getQuad(name)
	self.rotationspeed = 7
	self.angle = 0
	self.pauseState = true
	self.active = false
	self.input = input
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

	self.onGameOver = Event()
end


function Ship:resize(w, h)
	self.position.x = w / 2
	self.position.y = h / 2
	self.body:setPosition(self.position.x, self.position.y)
end


function Ship:laser()
	return laser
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

	if self.input:state("right") then
		self.angle = self.angle + self.rotationspeed * dt * self.input:value("right")
	end

	if self.input:state("left") then
		self.angle = self.angle + self.rotationspeed * dt * self.input:value("left")
	end

	if self.input:state("fire") then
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

	self.body:setAngle(self.angle)
	self:laser():update(dt)
end


function Ship:draw()
	if not self.active then
		return
	end
	love.graphics.draw(
		self.sprite:getImage(),
		self.quad.quad,
		self.position.x, self.position.y,
		self.angle,
		self.scale.x, self.scale.y,
		self.quad.ox, self.quad.oy
	)
	self:laser():draw()
end


function Ship:setActive(state)
	self.active = state
end


function Ship:pause(state)
	self.pauseState = state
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
		self.sound:play()
		self.onGameOver:invoke()
	end
end


return Ship;
