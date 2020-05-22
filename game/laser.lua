Node = require "node"
Vector = require "vector"
local Laser = Node:extend()

function Laser:new(ship, asteroidManager, session)
	self.sprite = sprite
	self.active = false
	self.ox = 6
	self.oy = 14
	self.ship = ship
	self.asteroidManager = asteroidManager

	self.lasers = {
		{ ox = 6, oy = 14, length = 20, mirror = 1 },
		{ ox = 6, oy = 14, length = 20, mirror = -1 }
	}

	self.heatingSpeed = 30
	self.coolingSpeed = 100
	self.recoverySpeed = 100
	self.fuelConsumptionRate = 10

	self.heat = 0
	self.overheat = false
	self.damageMul = 2

	self.session = session

	self.position = Vector()
	self.scale = 5

	self.sound = love.audio.newSource("res/laser.ogg", "static")
	self.sound:setLooping(true)
	self.overheatingSound = love.audio.newSource("res/overheating.ogg", "static")

	self:init()
end


function Laser:init()
	for i, laser in pairs(self.lasers) do
		local body = love.physics.newBody(
			world,
			0, laser.length * self.scale / 2,
			"dynamic"
		)
		local shape = love.physics.newRectangleShape(
			0, laser.length * self.scale / 2, self.scale, laser.length * self.scale
		)
		local fixture = love.physics.newFixture(body, shape)
		fixture:setUserData(self)
		fixture:setSensor(true)

		laser.body = body
		laser.shape = shape
		laser.fixture = fixture
	end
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

	for i, laser in pairs(self.lasers) do
		laser.body:setAngle(self.rotation)
	end
end


function Laser:canFire()
	return not self.overheat and self.session:getScore() ~= 0
end


function Laser:getDamage()
	return self.damageMul * self.heat
end


function Laser:setActive(state)
	self.active = state
	for i, laser in pairs(self.lasers) do
		laser.body:setActive(state)
	end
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


function Laser:drawLaser(cs, sn, laser)
	local offset = Vector(
		laser.oy * self.scale,
		(laser.ox * self.scale - self.scale / 2) * laser.mirror
	)
	local rx, ry = self:rotateVector(self.position, offset, cs, sn)
	laser.body:setPosition(rx, ry)

	love.graphics.line(
		rx, ry,
		rx + cs * laser.length * self.scale,
		ry + sn * laser.length * self.scale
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

	for i, laser in pairs(self.lasers) do
		self:drawLaser(cs, sn, laser)
	end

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
