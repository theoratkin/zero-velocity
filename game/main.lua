Sprite  = require "sprite"
Ship = require "ship"
Laser = require "laser"
AsteroidManager = require "asteroid_manager"
UI = require "ui"
Input = require "input"
FrameAnim = require "frameanim"
Session = require "session"
Config = require "config"
local moonshine = require "moonshine"


function love.load()
	love.graphics.setBackgroundColor(0, 0, 0)

	love.physics.setMeter(20)
	world = love.physics.newWorld(0, 0, true)
	world:setCallbacks(beginContact, endContact)

	config = Config()
	input = Input()
	session = Session()

	sprites = Sprite("res/sprites.png")

	sprites:addQuad("ship1", 1, 1, 12, 20, 6, 7)
	sprites:addQuad("ship2", 17, 1, 14, 20, 9, 10)

	asteroids = AsteroidManager()
	laser = Laser(asteroids)
	ship = Ship()
	ship:set(config.values.ship)

	ship.onGameOver:add(session.gameOver, session)

	music = love.audio.newSource("res/music.ogg", "stream")
	music:setLooping(true)
	music:setVolume(config.values.music / 100)
	music:play()

	setSoundVolume(config.values.sound)

	explosion = Sprite("res/explosion.png")
	explosionAnim = FrameAnim(explosion, 40, 5, 5, 11)
	explosionAnim.onAnimEnd:add(session.finalAnimEnd, session)

	gameModes = {
		"Escape",
		"Endless"
	}
	setGameMode(config.values.gamemode)

	ui = UI()
	ui.startGameCallback:add(session.start, session)
	ui.changeMusicVolumeCallback = changeMusicVolume
	ui.changeSoundVolumeCallback = changeSoundVolume
	ui.changeMSAACallback = changeMSAA
	ui.changeBloom = changeBloom
	ui.shipSelect = shipSelect
	ui.selectMode = selectMode

	-- Post-processing.
	effect = moonshine(moonshine.effects.glow)
	effect.glow.min_luma = 0
	effect.glow.strength = config.values.bloom
	if config.values.bloom == 0 then
		effect.disable("glow")
	end
end


function love.keypressed(key, scancode, isrepeat)
	if scancode == "f2" then
		ui:toggleFPS()
	end
end


function love.update(dt)
	input:update(dt)
	if not session._paused then
		world:update(dt)
	end
	asteroids:update(dt)
	ship:update(dt)
	explosionAnim:update(dt)
	session:update(dt)
	ui:update(dt)
end


function love.draw()
	effect(function()
		asteroids:draw()
		ship:draw()
		explosionAnim:draw()
	end)
	ui:draw()
end


function love.resize(w, h)
	effect.resize(w, h)
	ship:resize(w, h)
	ui:resize(w, h)
end


function love.joystickadded(joystick)
	input:joystickadded(joystick)
end


function love.joystickremoved(joystick)
	input:joystickremoved(joystick)
end


function love.quit()
	config:save()
end


function beginContact(a, b, contact)
	ship:onContact(a:getUserData(), b:getUserData())
	laser:beginContact(a:getUserData(), b:getUserData())
end


function endContact(a, b, contact)
	laser:endContact(a:getUserData(), b:getUserData())
end


function changeMusicVolume()
	config.values.music = config.values.music + 10
	if config.values.music > 100 then
		config.values.music = 0
	end
	local vol = config.values.music
	music:setVolume(vol / 100)
	return vol
end


function changeSoundVolume()
	config.values.sound = config.values.sound + 10
	if config.values.sound > 100 then
		config.values.sound = 0
	end
	local vol = config.values.sound
	setSoundVolume(vol)
	return vol
end


function setSoundVolume(vol)
	asteroids.sound:setVolume(vol / 100)
	ship.sound:setVolume(vol / 100)
	laser.sound:setVolume(vol / 100)
	laser.overheatingSound:setVolume(vol / 100)
end


function changeMSAA()
	local msaa = config.values.msaa
	msaa = msaa * 2
	if msaa == 0 then msaa = 1 end
	if msaa > 2^3 then msaa = 0 end
	love.window.setMode(
		love.graphics.getWidth(),
		love.graphics.getHeight(),
		{ msaa = msaa }
	)
	config.values.msaa = msaa
	return msaa
end


function shipSelect()
	config.values.ship = config.values.ship + 1
	if config.values.ship > 2 then config.values.ship = 1 end
	local shipid = config.values.ship
	ship:set(shipid)
	return shipid
end


function selectMode()
	config.values.gamemode = config.values.gamemode + 1
	if config.values.gamemode > #gameModes then
		config.values.gamemode = 1
	end
	return setGameMode(config.values.gamemode)
end


function setGameMode(mode)
	local name = gameModes[mode]
	if name == "Endless" then
		session.endlessMode = true
	else
		session.endlessMode = false
	end
	return name
end


function changeBloom()
	config.values.bloom = config.values.bloom + 1
	if config.values.bloom > 10 then
		config.values.bloom = 0
	end
	effect.glow.strength = config.values.bloom
	if config.values.bloom == 0 then
		effect.disable("glow")
	elseif config.values.bloom == 1 then
		effect.enable("glow")
	end
	return config.values.bloom
end
