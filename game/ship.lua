Object = require "classic"
Event = require "event"
local Ship = Object:extend()


function Ship:new()
	self.quad = sprites:getQuad("ship")
	self.rotationspeed = 7
	self.angle = 0
	self.pauseState = true
	self.active = false
	self.ignorefirebutton = false

	self.scale = Vector(5, 5)

	self.position = Vector(
		love.graphics:getWidth() / 2,
		love.graphics:getHeight() / 2
	)

	self.body = love.physics.newBody(
		world,
		self.position.x + self.quad.ox * self.scale.x,
		self.position.y + self.quad.oy * self.scale.y,
		"static"
	)
	self.shape = love.physics.newRectangleShape(
		self.quad.w * self.scale.x,
		self.quad.h * self.scale.y
	)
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


function Ship:update(dt)
	if self.pauseState then
		return
	end
	if not self.active then
		self.body:setActive(false)
		laser:setActive(false)
		return
	else
		self.body:setActive(true)
	end

	if input:state("right") then
		self.angle = self.angle + self.rotationspeed * dt * input:value("right")
	end

	if input:state("left") then
		self.angle = self.angle + self.rotationspeed * dt * input:value("left")
	end

	if input:state("fire") then
		if not self.ignorefirebutton then
			if laser:canFire() then
				laser:setActive(true)
			else
				laser:setActive(false)
			end
		end
	else
		self.ignorefirebutton = false
		laser:setActive(false)
	end

	self.body:setAngle(self.angle)
	laser:update(dt)
end


function Ship:draw()
	if not self.active then
		return
	end
	love.graphics.draw(
		sprites:getImage(),
		self.quad.quad,
		self.position.x, self.position.y,
		self.angle,
		self.scale.x, self.scale.y,
		self.quad.ox, self.quad.oy
	)
	laser:draw()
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
		laser.sound:pause()
		self.sound:play()
		self.onGameOver:invoke()
	end
end


return Ship;
