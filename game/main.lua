Sprite  = require "sprite"
Node = require "node"
Ship = require "ship"
Laser = require "laser"
AsteroidManager = require "asteroid_manager"
UI = require "ui"
Input = require "input"
FrameAnim = require "frameanim"
Session = require "session"


function love.load()
	love.graphics.setBackgroundColor(0, 0, 0)

	love.physics.setMeter(20)
	world = love.physics.newWorld(0, 0, true)
	world:setCallbacks(beginContact, endContact)

	input = Input()
	session = Session()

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
	asteroids = AsteroidManager(sprites, ship, world, session)
	laser = Laser("laser", sprites, ship, asteroids, session)
	asteroids.laser = laser
	root:add(ship)
	ship:add(laser)

	ship.onGameOver:add(session.gameOver, session)

	music = love.audio.newSource("res/music.ogg", "stream")
	music:setLooping(true)
	musicVolume = 50
	music:setVolume(musicVolume / 100)
	music:play()

	soundVolume = 100

	explosion = Sprite("res/explosion.png")
	explosionAnim = FrameAnim(explosion, 40, 5, 5, 11)
	explosionAnim.onAnimEnd:add(session.finalAnimEnd, session)

	session.ship = ship
	session.asteroids = asteroids
	session.laser = laser
	session.explosionAnim = explosionAnim

	ui = UI(input, session)
	ui.startGameCallback:add(session.start, session)
	ui.changeMusicVolumeCallback = changeMusicVolume
	ui.changeSoundVolumeCallback = changeSoundVolume
end


function love.keypressed(key, scancode, isrepeat)
	if scancode == "f2" then
		ui:toggleFPS()
	end
	root:keypressed(key, scancode, isrepeat)
end


function love.update(dt)
	input:update(dt)
	if not session._paused then
		world:update(dt)
	end
	asteroids:update(dt)
	root:update(dt)
	explosionAnim:update(dt)
	session:update(dt)
	ui:update(dt)
end


function love.draw()
	asteroids:draw()
	root:draw()
	explosionAnim:draw()
	ui:draw()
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


function beginContact(a, b, contact)
	ship:onContact(a:getUserData(), b:getUserData())
	laser:beginContact(a:getUserData(), b:getUserData())
end


function endContact(a, b, contact)
	laser:endContact(a:getUserData(), b:getUserData())
end


function changeMusicVolume()
	musicVolume = musicVolume + 10
	if musicVolume > 100 then musicVolume = 0 end
	music:setVolume(musicVolume / 100)
	return musicVolume
end


function changeSoundVolume()
	soundVolume = soundVolume + 10
	if soundVolume > 100 then soundVolume = 0 end
	asteroids.sound:setVolume(soundVolume / 100)
	ship.sound:setVolume(soundVolume / 100)
	laser.sound:setVolume(soundVolume / 100)
	laser.overheatingSound:setVolume(soundVolume / 100)
	return soundVolume
end


