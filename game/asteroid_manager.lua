Object   = require "classic"
Asteroid = require "asteroid"
local AsteroidManager = Object:extend()


asteroidsMultiplier = 2


local Milestones = {
	{ time = 0,   min = 1, max = 1,  reached = false},
	{ time = 3,   min = 2, max = 2,  reached = false},
	{ time = 5,   min = 2, max = 3,  reached = false},
	{ time = 10,  min = 2, max = 4,  reached = false},
	{ time = 20,  min = 3, max = 6,  reached = false},
	{ time = 40,  min = 4, max = 8,  reached = false},
	{ time = 60,  min = 5, max = 10, reached = false},
}

local AsteroidScores = {
	asteroid1 = 50,
	asteroid2 = 100,
	asteroid3 = 150,
	asteroid4 = 300,
	asteroid5 = 200,
	asteroid6 = 150,
	asteroid7 = 130,
	asteroid8 = 120,
	asteroid9 = 120,
}


function AsteroidManager:new(sprites, ship, world, session)
	self.sprites = sprites
	self.ship = ship
	self.timepassed = 0
	self.world = world
	self.asteroids = {}
	self.asteroidsMultiplier = asteroidsMultiplier
	self.pauseState = true 
	self.sound = love.audio.newSource("res/asteroid_explosion.ogg", "static")
end


function AsteroidManager:addAsteroids(count)
	msg = "Creating " .. count .. " asteroid"
	if count == 1 then msg = msg .. "." else msg = msg .. "s." end
	print(msg)
	for i = 0, count do
		asteroid = Asteroid(self.sprites, self.ship, world, self)
		table.insert(self.asteroids, asteroid)
	end
end


function AsteroidManager:setAsteroidsMultiplier(val)
	self.asteroidsMultiplier = val
end


function AsteroidManager:update(dt)
	if self.pauseState then
		return
	end
	self.timepassed = self.timepassed + dt
	for i, milestone in pairs(Milestones) do
		if  milestone.time < self.timepassed and
		    milestone.reached == false
		then
			milestone.reached = true
			count = love.math.random(milestone.min, milestone.max)
			print("Milestone #" .. i .. " reached.")
			self:addAsteroids(count * self.asteroidsMultiplier)
		end
	end
	for i, asteroid in pairs(self.asteroids) do
		asteroid:update(dt)
	end
end


function AsteroidManager:draw()
	for i, asteroid in pairs(self.asteroids) do
		asteroid:draw()
	end
end


function AsteroidManager:laserBeginContact(node)
	if node:is(Asteroid) then
		node.damage = node.damage + 1
	end
end

function AsteroidManager:laserEndContact(node)
	if node:is(Asteroid) then
		if node.damage > 0 then
			node.damage = node.damage - 1
		end
	end
end


function AsteroidManager:onAsteroidDestroy(asteroid)
	local score = AsteroidScores[asteroid.name]
	session:addScore(score)
	asteroid:reset()
	self.sound:play()
end


function AsteroidManager:onGameOver()
	self:pause(true)
end


function AsteroidManager:pause(state)
	self.pauseState = state
	for i, asteroid in pairs(self.asteroids) do
		asteroid:pause(state)
	end
end


function AsteroidManager:reset()
	for i, asteroid in pairs(self.asteroids) do
		asteroid:destroy()
		self.asteroids[i] = nil
	end
	for i, milestone in pairs(Milestones) do
		milestone.reached = false
	end
	self.timepassed = 0
end


return AsteroidManager
