Sprite   = require "sprite"
Node     = require "node"
Ship     = require "ship"
Laser    = require "laser"
AsteroidManager = require "asteroid_manager"


function love.load()
	love.window.setMode(
		1366, 768,
		{
			fullscreen = false,
			resizable = false,
			vsync = false,
			msaa = 8,
			minwidth = 800,
			minheight = 600
		}
	)
	love.graphics.setBackgroundColor(0, 0, 0)

	love.physics.setMeter(20)
	world = love.physics.newWorld(0, 0, true)
	world:setCallbacks(beginContact)

	root = Node(nil)

	sprites = Sprite("sprites.png")

	sprites:addQuad("ship", 1, 1, 12, 20, 6, 7)
	sprites:addQuad("laser", 15, 1, 12, 15)
	sprites:addQuad("asteroid1", 1, 23, 13, 5, 6, 2.5)
	sprites:addQuad("asteroid2", 1, 30, 10, 10, 5, 5)
	sprites:addQuad("asteroid3", 1, 42, 14, 23, 7, 11)

	ship = Ship("ship", sprites, world)
	asteroids = AsteroidManager(sprites, ship, world)
	laser = Laser("laser", sprites, ship, asteroids)
	root:add(ship)
	ship:add(laser)

	ship:setGameOverCallback(onGameOver)
end


function onGameOver()
	asteroids:reset()
	print("Game over!")
end


function beginContact(a, b, contact)
	ship:onContact(a, b, contact)
	laser:onContact(a, b, contact)
end


function love.resize(w, h)
end


function love.keypressed(key, scancode, isrepeat)
	-- Exit when Escape or Q is pressed.
	if scancode == "escape" or scancode == "q" then
		love.event.quit()
		return
	end
	root:keypressed(key, scancode, isrepeat)
end


function love.update(dt)
	world:update(dt)
	asteroids:update(dt)
	root:update(dt)
end


function love.draw()
	root:draw()
	asteroids:draw()
end
