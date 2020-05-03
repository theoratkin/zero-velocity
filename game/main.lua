Sprite  = require "sprite"
Node = require "node"
Ship = require "ship"
Laser = require "laser"
AsteroidManager = require "asteroid_manager"
UI = require "ui"
Input = require "input"
FrameAnim = require "frameanim"


function love.load()
	love.graphics.setBackgroundColor(0, 0, 0)

	love.physics.setMeter(20)
	world = love.physics.newWorld(0, 0, true)
	world:setCallbacks(beginContact, endContact)

	input = Input()
	ui = UI(input)
	ui:setWinCallback(onWin)

	root = Node(nil)

	sprites = Sprite("res/sprites.png")

	sprites:addQuad("ship", 1, 1, 12, 20, 6, 7)
	sprites:addQuad("laser", 15, 1, 12, 15)
	sprites:addQuad("asteroid1", 1, 23, 13, 5, 6, 2.5)
	sprites:addQuad("asteroid2", 1, 30, 10, 10, 5, 5)
	sprites:addQuad("asteroid3", 1, 42, 14, 23, 7, 11)
	sprites:addQuad("asteroid4", 59, 1, 33, 34, 16, 17)
	sprites:addQuad("asteroid5", 55, 42, 36, 25, 18, 12)
	sprites:addQuad("asteroid6", 16, 23, 17, 16, 8, 8)
	sprites:addQuad("asteroid7", 17, 42, 16, 14, 8, 7)
	sprites:addQuad("asteroid8", 36, 23, 20, 13, 10, 6)
	sprites:addQuad("asteroid9", 38, 42, 12, 25, 6, 12)

	ship = Ship("ship", sprites, world, input)
	asteroids = AsteroidManager(sprites, ship, world, ui)
	laser = Laser("laser", sprites, ship, asteroids, ui)
	asteroids.laser = laser
	root:add(ship)
	ship:add(laser)

	ship:setGameOverCallback(onGameOver)

	gameOver = false
	gameOverTimer = 0
	gameWon = false

	music = love.audio.newSource("res/music.ogg", "stream")
	music:setLooping(true)
	music:setVolume(0.7)
	music:play()

	explosion = Sprite("res/explosion.png")
	explosionAnim = FrameAnim(explosion, 40, 5, 5, 11)
	explosionAnim:setOnAnimEndCallback(onExplosionAnimEnd)
end


function onGameOver()
	ui:onGameOver()
	asteroids:onGameOver()
	gameOver = true
	print("Game over!")
end


function onExplosionAnimEnd()
	asteroids:setAsteroidsMultiplier(0.5)
	asteroids:reset()
	ui:setState("win")
end


function onWin()
	gameWon = true
	asteroids:pause()
	ship:setActive(false)
	explosionAnim:play()
end


function beginContact(a, b, contact)
	ship:onContact(a:getUserData(), b:getUserData())
	laser:beginContact(a:getUserData(), b:getUserData())
end


function endContact(a, b, contact)
	laser:endContact(a:getUserData(), b:getUserData())
end


function love.resize(w, h)
	ship:resize(w, h)
	ui:resize(w, h)
end


function love.joystickadded(joystick)
	input:joystickadded(joystick)
end


function love.joystickremoved(joystick)
	input:joystickremoved(joystick)
end


function love.keypressed(key, scancode, isrepeat)
	-- Exit when Escape or Q is pressed.
	if scancode == "escape" or scancode == "q" then
		love.event.quit()
		return
	end
	if scancode == "m" then
		if music:isPlaying() then
			music:pause()
		else
			music:play()
		end
	end
	if scancode == "f2" then
		ui:toggleFPS()
	end
	root:keypressed(key, scancode, isrepeat)
end


function love.update(dt)
	input:update(dt)
	if gameOver then
		gameOverTimer = gameOverTimer + dt
	end
	if gameOver and gameOverTimer >= 1.0 then
		gameOver = false
		gameOverTimer = 0
		ui:setState("gameover")
		ship:setActive(false)
		laser:reset()
		asteroids:reset()
	end
	if input:down("fire") and
	   (ui:getState() == "title" or ui:getState() == "gameover")
	then
		ui:resetScore()
		ui:setState("game")
		ship.ignorefirebutton = true
		ship:pause(false)
		ship:setActive(true)
		asteroids:pause(false)
		return
	end

	world:update(dt)
	asteroids:update(dt)
	root:update(dt)
	ui:update(dt)
	explosionAnim:update(dt)
end


function love.draw()
	if gameWon then
		love.graphics.setColor(0.7, 0.7, 0.7, 1)
	end
	asteroids:draw()
	root:draw()
	if gameWon then
		love.graphics.setColor(1, 1, 1, 1)
	end
	ui:draw()
	explosionAnim:draw()
end
