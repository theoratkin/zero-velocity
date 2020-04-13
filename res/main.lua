Sprite  = require "sprite"
Node    = require "node"
Ship    = require "ship"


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
	sprites:addQuad("asteroid_01", 1, 23, 13, 5)
	sprites:addQuad("asteroid_02", 1, 30, 10, 10)

	root:add(Ship("ship", sprites))
end


function love.keypressed(key, scancode, isrepeat)
	-- Exit when Escape or Q is pressed.
	if scancode == "escape" or scancode == "q" then
		love.event.quit()
		return
	end
	root:keypressed(key, scancode, isrepeat);
end


function love.update(dt)
	root:update(dt);
end


function love.draw()
	love.graphics.draw(
		sprites:getImage(),
		sprites:getQuad("asteroid_01").quad,
		0, 0, 0, 5
	)
	root:draw()
end
