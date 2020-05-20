Node = require "node"
Vector = require "vector"
local Laser = Node:extend()


function Laser:new(name, sprite, ship, asteroidManager, session)
	self.sprite = sprite
	self.name = name
	self.quad = sprite:getQuad(self.name)
	self.active = false
	self.ox = 6
	self.oy = 14
	self.quad.ox = self.ox
	self.quad.oy = self.oy
	self.ship = ship
	self.asteroidManager = asteroidManager
	self.length = 16

	self.heatingSpeed = 30
	self.coolingSpeed = 100
	self.recoverySpeed = 100
	self.fuelConsumptionRate = 10

	self.heat = 0
	self.overheat = false
	self.damageMul = 4

	self.session = session

	self.position = Vector()
	self.scale = 5

	self.body = love.physics.newBody(
		world,
		0, 0,
		"static"
	)
	self.shape = love.physics.newRectangleShape(
		self.quad.w * self.scale,
		self.quad.h * self.scale
	)
	self.fixture = love.physics.newFixture(self.body, self.shape)
	self.fixture:setUserData(self)
	self.fixture:setSensor(true)

	self.sound = love.audio.newSource("res/laser.ogg", "static")
	self.sound:setLooping(true)
	self.overheatingSound = love.audio.newSource("res/overheating.ogg", "static")
end


-- Returns true on overheat
function Laser:updateHeat(dt)
	-- Heating
	if self.active then
		if self.heat >= 100 or self.overheat then
			self:onOverheating()
			return true
		end
		self.heat = self.heat + dt * self.heatingSpeed
		session:reduceScore(self.fuelConsumptionRate * dt)

	-- Cooling
	else
		local speed = self.coolingSpeed
		if self.overheat then
			speed = self.recoverySpeed
		end
		self.heat = self.heat - dt * speed

		if self.heat <= 0 then
			self.overheat = false
			self.heat = 0
		end
	end

	return false
end


function Laser:update(dt)
	if self:updateHeat(dt) then
		return
	end

	if not self.active then
		return
	end

	self.rotation = self.parent.rotation
	if self.prevrotation == self.rotation then
		return
	end
	self.prevrotation = self.rotation

	self.position = self.ship.position

	local cs = math.cos(self.rotation + math.rad(90))
	local sn = math.sin(self.rotation + math.rad(90))
	local bodypos = Vector()
	bodypos.x = self.position.x + cs * 120
	bodypos.y = self.position.y + sn * 120

	self.body:setPosition(bodypos.x, bodypos.y)
	self.body:setAngle(self.rotation)
end


function Laser:canFire()
	return not self.overheat and self.session:getScore() ~= 0
end


function Laser:getDamage()
	return self.damageMul * self.heat
end


function Laser:setActive(state)
	self.active = state
	self.body:setActive(state)
	if state then
		self.sound:play()
	else
		self.sound:pause()
	end
end


function Laser:reset()
	self:setActive(false)
	self.heat = 0
end


function Laser:onOverheating()
	self.overheat = true
	self.overheatingSound:play()
end


function Laser:rotateVector(v, originOffset, cs, sn)
	local ox = v.x
	local oy = v.y
	local x = v.x + originOffset.x
	local y = v.y + originOffset.y
	local tx = x - ox
	local ty = y - oy
	local rx = tx * cs - ty * sn + ox
	local ry = tx * sn + ty * cs + oy
	return rx, ry
end


function Laser:drawLine(cs, sn, mirror)
	local offset = Vector(
		self.oy * self.scale,
		(self.ox * self.scale - self.scale / 2) * mirror
	)
	local rx, ry = self:rotateVector(self.position, offset, cs, sn)

	love.graphics.line(
		rx, ry,
		rx + cs * self.length * self.scale,
		ry + sn * self.length * self.scale
	)
end


function Laser:draw()
	if not self.active then
		return
	end

	local perc = self.heat / 100
	love.graphics.setColor(1, 0, 0, perc)
	love.graphics.setLineWidth(self.scale)

	local cs = math.cos(self.rotation + math.rad(90))
	local sn = math.sin(self.rotation + math.rad(90))

	self:drawLine(cs, sn, 1)
	self:drawLine(cs, sn, -1)

	love.graphics.setColor(1, 1, 1, 1)
end


function Laser:beginContact(a, b)
	if self.ship.pauseState then
		return
	end
	if a:is(Laser) then
		self.asteroidManager:laserBeginContact(b)
	elseif b:is(Laser) then
		self.asteroidManager:laserBeginContact(a)
	end
end


function Laser:endContact(a, b)
	if self.ship.pauseState then
		return
	end
	if a:is(Laser) then
		self.asteroidManager:laserEndContact(b)
	elseif b:is(Laser) then
		self.asteroidManager:laserEndContact(a)
	end
end


return Laser
