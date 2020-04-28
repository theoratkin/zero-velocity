Node = require "node"
local Asteroid = Node:extend()

function Asteroid:new(sprite, ship, world, manager)
	self.index = love.math.random(1, 9)
	self.name = "asteroid" .. self.index
	self.sprite = sprite
	self.quad = self.sprite:getQuad(self.name)
	self.scale = Vector(5, 5)
	self.ship = ship
	self.manager = manager
	self.pauseState = false
	self.fullHealth = math.sqrt(self.quad.w * self.quad.h)

	self.body = love.physics.newBody(
		world,
		ship.position.x, ship.position.y,
		"dynamic"
	)
	self.shape = love.physics.newRectangleShape(self.quad.w * 5, self.quad.h * 5)
	self.fixture = love.physics.newFixture(self.body, self.shape)
	self.fixture:setUserData(self)
	--self.fixture:setSensor(true)

	self:reset()
end


function Asteroid:reset()
	self.health = self.fullHealth
	self.takingDamage = false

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
	self.resetbody = true

	self.speed = -love.math.random(50, 80)
end


function Asteroid:update(dt)
	if self.resetbody then
		self.resetbody = false
		self.body:setPosition(self.position.x, self.position.y)
	end
	if self.pauseState then
		self.body:setLinearVelocity(0, 0)
		self.body:setActive(false)
		return
	else
		self.body:setActive(true)
		self.body:setLinearVelocity(self.dir.x * self.speed, self.dir.y * self.speed)
	end
	if self.takingDamage then
		self.health = self.health - dt * self.manager.laser:getDamage()
		if self.health <= 0 then
			self.manager:onAsteroidDestroy(self)
			return
		end
	end
	self:rotate(self.rotationspeed * dt)
	self.position.x = self.body:getX()
	self.position.y = self.body:getY()
	self.body:setAngle(self.rotation)
end


function Asteroid:draw()
	local perc = self.health / self.fullHealth
	love.graphics.setColor(1, perc, perc, 1)
	self:drawcall(self.sprite, self.quad)
	love.graphics.setColor(1, 1, 1, 1)
end


function Asteroid:pause(state)
	self.pauseState = state
end


function Asteroid:destroy()
	self.body:destroy()
	self.body:release()
end


return Asteroid
