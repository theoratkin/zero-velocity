Node = require "node"
Vector = require "vector"
local Laser = Node:extend()


function Laser:new(name, sprite, ship, asteroid_manager, ui)
	self.sprite = sprite
	self.name = name
	self.quad = sprite:getQuad(self.name)
	self.active = false
	self.ox = 6
	self.oy = -14
	self.quad.ox = self.ox
	self.quad.oy = self.oy
	self.ship = ship
	self.asteroid_manager = asteroid_manager
	self.overheating = 0
	self.overheating_speed = 100
	self.cooling_speed = 200
	self.overheat_cooling_speed = 100
	self.overheat = false
	self.fuel_consumption_rate = 10
	self.ui = ui

	self.position = Vector()
	self.scale = Vector(5, 5)

	self.body = love.physics.newBody(
		world,
		0, 0,
		"static"
	)
	self.shape = love.physics.newRectangleShape(self.quad.w * 5, self.quad.h * 5)
	self.fixture = love.physics.newFixture(self.body, self.shape)
	self.fixture:setSensor(true)

	self.sound = love.audio.newSource("res/laser.ogg", "static")
	self.sound:setLooping(true)
	self.overheating_sound = love.audio.newSource("res/overheating.ogg", "static")
end


function Laser:update(dt)
	-- Overheating
	if not self.active then
		if self.overheating > 0 then
			local speed = self.cooling_speed
			if self.overheat then speed = self.overheat_cooling_speed end
			self.overheating = self.overheating - dt * speed
		else
			self.overheat = false
			self.overheating = 0
		end
		ui:setOverheating(self.overheating)
		return
	else
		if self.overheating >= 100 or self.overheat then
			self:onOverheating()
			return
		end
		self.overheating = self.overheating + dt * self.overheating_speed
		ui:setOverheating(self.overheating)
		ui:reduceScore(self.fuel_consumption_rate * dt)
	end

	self.rotation = self.parent.rotation
	if self.prevrotation == self.rotation then
		return
	end
	self.prevrotation = self.rotation
	local pos = self.ship.position
	local cs = math.cos(self.rotation + math.rad(90))
	local sn = math.sin(self.rotation + math.rad(90))
	local o = Vector(self.ox, self.oy) * 5
	local translated = Vector(pos.x - o.x, pos.y - o.y)
	self.position = pos

	--self.position.x = translated.x * cs - translated.y * sn + o.x
	--self.position.y = translated.x * sn + translated.y * cs + o.y
	--self.position.y = translated.y * cs - translated.x * sn + o.y

	local bodypos = Vector()
	bodypos.x = pos.x + cs * 120
	bodypos.y = pos.y + sn * 120

	--self.position.x = pos.x - o.x * (cs - sn) - o.y * (cs - sn)
	--self.position.y = pos.y - o.x * (sn + cs) - o.y * (sn + cs)

	self.body:setPosition(bodypos.x, bodypos.y)
	self.body:setAngle(self.rotation)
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


function Laser:onOverheating()
	self.overheat = true
	self.overheating_sound:play()
end


function Laser:draw()
	if self.active then
		self:drawcall(self.sprite, self.quad)
	end
end


function Laser:onContact(a, b, contact)
	if self.ship.pauseState then
		return
	end
	if a == self.fixture or b == self.fixture then
		--print("Something touched laser!")
		if a == self.fixture then
			self.asteroid_manager:onLaserContact(b)
		else
			self.asteroid_manager:onLaserContact(a)
		end
	end
end


return Laser
