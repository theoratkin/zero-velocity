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

	root = Node(nil)

	sprites = Sprite("sprites.png")

	sprites:addQuad("ship", 1, 1, 12, 20, 6, 7)
	sprites:addQuad("laser1", 15, 1, 1, 16)
	sprites:addQuad("laser2", 15, 1, 1, 16)
	sprites:addQuad("asteroid1", 1, 23, 13, 5, 6, 2.5)
	sprites:addQuad("asteroid2", 1, 30, 10, 10, 5, 5)
	sprites:addQuad("asteroid3", 1, 42, 14, 23, 7, 11)

	ship = Ship("ship", sprites)
	laser1 = Laser("laser1", sprites, ship)
	laser2 = Laser("laser2", sprites, ship)
	root:add(ship)
	ship:add(laser1)
	ship:add(laser2)

	asteroids = AsteroidManager(root, sprites, ship)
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
	asteroids:update(dt)
	root:update(dt)
end


function love.draw()
	root:draw()
end
