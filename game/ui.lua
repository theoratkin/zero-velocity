Object = require "classic"
Vector = require "vector"
Menu = require "menu"
Event = require "event"
local UI = Object:extend()

gameName = "ZERO VELOCITY"
author = "Theogen Ratkin"

press2Start = "Press Fire to start"

rulesDesc1 = "Mine %s fuel to escape the Black Hole!"
rulesDesc2 = "The hotter the lasers are, the more damage they deal."
rulesDesc3 = "But be careful to avoid overheating!"

winMessage1 = "Congratulations!"
winMessage2 = "You have escaped the Black Hole and you are save now."
winMessage3 = "... or are you?"

madeWithLove = "Made with LÖVE"
musicUsed = "Music by Eric Skiff"
fontUsed = "Font Press Start 2P by CodeMan38"
laserSoundEffect = "Laser sound effect by sharesynth"

endlessMode = "Continue to Endless Mode"

thanksForPlaying = "Thanks for playing!"


function UI:new()
	self.font = love.graphics.setNewFont(
		"res/PressStart2P-Regular.ttf", 16, "mono"
	)
	self.font:setFilter("nearest", "nearest")
	self.center = Vector(love.graphics.getDimensions())
	self.showFPS = false
	session.onWin:add(function()
		self.menus.hudFuel.active = false
		self.menus.hudHeat.active = false
	end, self)

	self.menus = {}
	self:createMenus()

	self.startGameCallback = Event()
	session.onGameOver:add(self.onGameOver, self)
	session.onFinalAnimEnd:add(self.onGameWin, self)
end


function UI:createMenus()
	local title = Menu(input, self.font)
	title.alignment = "center"
	title:add({
		text = gameName,
		color = {1, 1, 1, 1},
		scale = 3.0,
		lineHeight = self.font:getHeight() * 3.2
	})
	title:add({text = "by "..author, color = {1, 1, 1, .5}})
	title:add()
	title:add()
	title:add({
		select = true;
		text = press2Start;
		onenter = function()
			-- Title screen is never displayed again
			self.menus.title = nil
			self.menus.main.active = true
			self.menus.main.focused = true
		end
	})
	title.active = true
	title.focused = true

	local main = Menu(input, self.font)
	main.alignment = "left"
	main:add({
		select = true;
		text = "Play";
		onenter = function()
			self.menus.main.active = false
			self.menus.play.active = true
			self.menus.play._selection = #self.menus.play.entries - 1
			ship.angle = 0
			ship.preview = true
		end
	})
	main:add({
		select = true;
		text = "Options";
		onselection = function(state)
			self.menus.options.active = state
		end;
		onenter = function()
			self.menus.main.focused = false
			self.menus.pause.focused = false
			self.menus.options.focused = true
		end;
	})
	main:add({
		select = true;
		text = "Credits";
		onselection = function(state)
			self.menus.credits.active = state
		end;
	})
	main:add({
		select = true;
		text = "Exit";
		onenter = function()
			love.event.quit()
		end
	})
	main.outlineSelection = true

	local play = Menu(input, self.font)
	play.alignment = "right"
	play.focused = true
	play.offset = 150
	play:add({
		select = true;
		text = ship:get().displayName;
		onselection = function(state)
			self.menus.shipInfo.active = state
			self:updateShipInfo()
		end;
		onenter = function()
			if not self.shipSelect then
				return
			end
			self.shipSelect()
			self:updateShipInfo()
			self.menus.play.entries[1].text = ship:get().displayName
		end
	})
	play:add({
		select = true;
		text = gameModes[config.values.gamemode] .. " Mode";
		onselection = function(state)
		end;
		onenter = function()
			if not self.selectMode then
				return
			end
			local mode = self.selectMode()
			self.menus.play.entries[2].text = mode .. " Mode"
		end
	})
	play:add({ text = "---" })
	play:add({
		select = true;
		text = "Start";
		onenter = function()
			ship.preview = false
			self.startGameCallback:invoke()
			self.menus.play.active = false
			self.menus.hudFuel.active = true
			self.menus.hudHeat.active = true
		end
	})
	play:add({
		select = true;
		text = "Back";
		onenter = function()
			ship.preview = false
			self.menus.main.active = true
			self.menus.play.active = false
		end
	})

	local shipInfo = Menu(input, self.font)
	shipInfo.alignment = "left"
	shipInfo.offset = 150
	shipInfo:add()
	shipInfo:add()
	shipInfo:add()
	shipInfo:add()
	shipInfo:add()
	shipInfo:add()

	local options = Menu(input, self.font)
	options.alignment = "right"
	options:add({
		select = true;
		text = "Music -- " .. config.values.music .. "%";
		onenter = function()
			if not self.changeMusicVolumeCallback then
				return
			end
			local newvol = self.changeMusicVolumeCallback()
			self.menus.options.entries[1].text = "Music -- "..newvol.."%"
		end
	})
	options:add({
		select = true;
		text = "Sound -- " .. config.values.sound .. "%";
		onenter = function()
			if not self.changeSoundVolumeCallback then
				return
			end
			local newvol = self.changeSoundVolumeCallback()
			self.menus.options.entries[2].text = "Sound -- "..newvol.."%"
		end
	})
	options:add({
		select = true;
		text = "MSAA -- " .. config.values.msaa;
		onenter = function()
			if not self.changeMSAACallback then
				return
			end
			local newval = self.changeMSAACallback()
			self.menus.options.entries[3].text = "MSAA -- " .. newval
		end
	})
	options:add({
		select = true;
		text = "Bloom -- " .. config.values.bloom;
		onenter = function()
			if not self.changeBloom then
				return
			end
			self.changeBloom()
			local text = "Bloom -- " .. config.values.bloom
			self.menus.options.entries[4].text = text
		end
	})
	options:add({
		select = true;
		text = "Scanlines -- " .. (config.values.scanlines and "Yes" or "No");
		onenter = function()
			if not self.toggleScanlines then
				return
			end
			self.toggleScanlines()
			local text = "Scanlines -- " .. (config.values.scanlines and "Yes" or "No")
			self.menus.options.entries[5].text = text
		end
	})
	options:add({
		select = true;
		text = "CRT -- " .. config.values.crt;
		onenter = function()
			if not self.changeCRT then
				return
			end
			self.changeCRT()
			self.menus.options.entries[6].text = "CRT -- " .. config.values.crt
		end
	})
	options:add({
		select = true;
		text = "Pixel -- " .. config.values.pixel;
		onenter = function()
			if not self.changePixel then
				return
			end
			self.changePixel()
			self.menus.options.entries[7].text = "Pixel -- " .. config.values.pixel
		end
	})
	options.onback = function()
		self.menus.options.focused = false
		self.menus.main.focused = true
		self.menus.pause.focused = true
	end
	options.onleft = options.onback

	local credits = Menu(input, self.font)
	credits.alignment = "right"
	credits:add({text = "Author: "..author})
	credits:add({text = madeWithLove})
	credits:add({text = musicUsed})
	credits:add({text = fontUsed})
	credits:add({text = laserSoundEffect})

	local hudFuel = Menu(input, self.font)
	hudFuel.offset = 150
	hudFuel.trueTransparency = true
	hudFuel.alignment = "left"
	hudFuel:add()
	hudFuel.beforedraw = function()
		local score = math.floor(session.score)
		local scorePerc = math.floor(score / session.goal * 100)

		if not session.goalReached then
			self.menus.hudFuel.visible = true
			self.menus.hudFuel.entries[1].color = {1, 1, 1, 0.2}
			local scoreText =  "F " .. score
			if not session.endlessMode then
				scoreText = scoreText .. " " ..  scorePerc .. "%"
			end
			self.menus.hudFuel.entries[1].text = scoreText
		else
			self.menus.hudFuel.entries[1].color = {1, 1, 0, 1}
			local floored = math.floor(session.winCountdown)
			local fraction = session.winCountdown - floored
			self.menus.hudFuel.entries[1].text = "Charging... " .. floored
			self.menus.hudFuel.visible = fraction > 0.5
		end
	end
	hudFuel.focused = true
	hudFuel.onback = function() self:onPause() end

	local hudHeat = Menu(input, self.font)
	hudHeat.offset = -200
	hudHeat.trueTransparency = true
	hudHeat.alignment = "left"
	hudHeat:add()
	hudHeat.beforedraw = function()
		if laser.overheat then
			self.menus.hudHeat.entries[1].color = {1, 0, 0, 1}
		else
			self.menus.hudHeat.entries[1].color = {1, 1, 1, 0.2}
		end

		local heat = math.floor(laser.heat) .. "%"
		self.menus.hudHeat.entries[1].text = heat
	end

	local pause = Menu(input, self.font)
	pause.alignment = "left"
	pause.offset = hudFuel.offset
	pause:add({
		select = true;
		text = "Resume";
		onenter = function()
			session:pause(false)
			self.menus.hudFuel.active = true
			self.menus.hudHeat.active = true
			self.menus.options.active = false
			self.menus.pause.active = false
		end
	})
	-- Options menu.
	pause:add(main.entries[2])
	pause:add({
		select = true;
		text = "Exit";
		onenter = function()
			session:pause(false)
			self.menus.pause.active = false
			self.menus.main.active = true
			self.menus.options.offset = self.menus.main.offset
			session:reset()
		end;
	})
	pause.outlineSelection = true
	pause.focused = true
	pause.onback = pause.entries[1].onenter


	local gameover = Menu(input, self.font)
	gameover:add({
		select = true;
		text = "Retry";
		onenter = function()
			self.startGameCallback:invoke()
			self.menus.gameover.active = false
			self.menus.stats.active = false
			self.menus.hudFuel.active = true
			self.menus.hudHeat.active = true
		end
	})
	gameover:add({
		select = true;
		text = "Back";
		onenter = function()
			self.menus.gameover:selectFirst()
			self.menus.gameover.active = false
			self.menus.stats.active = false
			self.menus.main.active = true
			self.menus.options.offset = self.menus.main.offset
		end
	})

	local stats = Menu(input, self.font)
	stats.alignment = "right"
	stats:add({})
	stats:add({})


	local gamewon = Menu(input, self.font)
	gamewon.alignment = "center"
	gamewon:add({text = winMessage1})
	gamewon:add({text = winMessage2})
	gamewon:add({text = winMessage3})
	gamewon:add()
	gamewon:add({
		select = true;
		text = endlessMode;
		onenter = function()
			self.startGameCallback:invoke(true)
			self.menus.gamewon.active = false
			self.menus.hudFuel.active = true
			self.menus.hudHeat.active = true
		end
	})
	gamewon:add({
		select = true;
		text = "Back";
		onenter = function()
			self.menus.gamewon:selectFirst()
			self.menus.gamewon.active = false
			self.menus.main.active = true
		end
	})


	self.menus.title = title
	self.menus.main = main
	self.menus.play = play
	self.menus.shipInfo = shipInfo
	self.menus.options = options
	self.menus.credits = credits
	self.menus.pause = pause
	self.menus.hudFuel = hudFuel
	self.menus.hudHeat = hudHeat
	self.menus.gameover = gameover
	self.menus.stats = stats
	self.menus.gamewon = gamewon
end


function UI:updateShipInfo()
	local s = ship:get()
	local shipInfo = self.menus.shipInfo
	shipInfo.entries[1].text = string.format("Speed: %3d", s.speed)
	shipInfo.entries[2].text = string.format("Lasers: %3d",  #s.lasers)
	shipInfo.entries[3].text = string.format("Damage: %3d",  s.damage)
	shipInfo.entries[4].text = string.format("Heating: %3d", s.heatingSpeed)
	shipInfo.entries[5].text = string.format("Cooling: %3d", s.coolingSpeed)
	shipInfo.entries[6].text = string.format("Recovery: %3d", s.recoverySpeed)
end


function UI:onPause()
	if session._gameOver then
		return
	end
	session:pause(true)
	self.menus.hudFuel.active = false
	self.menus.hudHeat.active = false
	self.menus.options.offset = self.menus.pause.offset
	self.menus.pause:selectFirst()
	self.menus.pause.active = true
end


function UI:onGameOver()
	local score = math.floor(session.score)
	local scorePerc = math.floor(score / session.goal * 100)
	local scoreText =  "F " .. score
	if not session.endlessMode then
		scoreText = scoreText .. " " ..  scorePerc .. "%"
	end
	self.menus.stats.entries[1].text = scoreText
	self.menus.stats.entries[2].text = math.floor(session.timer) .. "s"
	self.menus.hudFuel.active = false
	self.menus.hudHeat.active = false
	self.menus.gameover.active = true
	self.menus.gameover.focused = true
	self.menus.stats.active = true
end


function UI:onGameWin()
	self.menus.hudFuel.active = false
	self.menus.hudHeat.active = false
	self.menus.gamewon.active = true
	self.menus.gamewon.focused = true
end


function UI:toggleFPS()
	self.showFPS = not self.showFPS
end


function UI:resize(w, h)
	self.center.x = w / 2
	self.center.y = h / 2
	for i, menu in pairs(self.menus) do
		menu:resize(w, h)
	end
end


function UI:update(dt)
	for i, menu in pairs(self.menus) do
		menu:update(dt)
	end
end


function UI:draw()
	love.graphics.setLineWidth(1)
	if self.showFPS then
		love.graphics.setColor(1, 1, 1, 0.2)
		love.graphics.line(
			self.center.x - 10000, self.center.y,
			self.center.x + 10000, self.center.y
		)
		love.graphics.line(
			self.center.x, self.center.y - 10000,
			self.center.x, self.center.y + 10000
		)
		love.graphics.print(love.timer.getFPS(), 5, 5)
		love.graphics.setColor(1, 1, 1, 1)
	end

	for i, menu in pairs(self.menus) do
		menu:draw()
	end

	love.graphics.setColor(1, 1, 1, 1)
end


return UI
