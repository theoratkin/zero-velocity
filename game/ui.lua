Object = require "classic"
Vector = require "vector"
Menu = require "menu"
local UI = Object:extend()

goal = 10000
scoreMultiplier = 0.3
countdownTime = 10

gameName = "Zero Velocity"
author = "Theogen Ratkin"

rulesDesc1 = "Mine " .. goal .. " fuel to escape the Black Hole!"
rulesDesc2 = "The hotter the lasers are, the more damage they deal."
rulesDesc3 = "But be careful to avoid overheating!"

winMessage1 = "Congratulations!"
winMessage2 = "You have escaped the Black Hole and you are save now."
winMessage3 = "... or are you?"

madeWithLove = "Made with LÖVE"
musicUsed = "Music by Eric Skiff"
fontUsed = "Font Press Start 2P by CodeMan38"
laserSoundEffect = "Laser sound effect by sharesynth"

thanksForPlaying = "Thanks for playing!"


function UI:new(input)
	self.state = "title"
	self.font = love.graphics.setNewFont(
		"res/PressStart2P-Regular.ttf", 18, "mono"
	)
	self.heat = 0
	self.overheat = false
	self:resetScore()
	self.winCountdown = countdownTime
	self.goalReached = false
	self.fontHeight = self.font:getHeight() * 1.5
	self.scale = 1.0
	self.center = Vector(
		love.graphics:getWidth() / 2,
		love.graphics:getHeight() / 2
	)
	self.timer = 0
	self.displayTimer = self.timer
	self.hudTransparency = 0.2
	self.showFPS = false
	self.input = input

	self.menus = {}
	self:createMenus()
end


function UI:createMenus()
	local main = Menu(input, self.font)
	main.alignment = "left"
	main:add({
		select = true;
		text = "Start";
		onenter = function()
			self.startGameCallback()
			self.menus.main.active = false
			self.menus.hudFuel.active = true
			self.menus.hudHeat.active = true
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
	main.active = true
	main.focused = true
	main.outlineSelection = true

	local options = Menu(input, self.font)
	options.alignment = "right"
	options:add({
		select = true;
		text = "Music -- 70%";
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
		text = "Sound -- 100%";
		onenter = function()
			if not self.changeSoundVolumeCallback then
				return
			end
			local newvol = self.changeSoundVolumeCallback()
			self.menus.options.entries[2].text = "Sound -- "..newvol.."%"
		end
	})
	options.onback = function()
		self.menus.options.focused = false
		self.menus.main.focused = true
	end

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
		local score = math.floor(self.score)
		local scorePerc = math.floor(self.score / goal * 100)

		if not self.goalReached then
			self.menus.hudFuel.visible = true
			self.menus.hudFuel.entries[1].color = {1, 1, 1, 0.2}
			local scoreText =  "F " .. score .. " " ..  scorePerc .. "%"
			self.menus.hudFuel.entries[1].text = scoreText
		else
			self.menus.hudFuel.entries[1].color = {1, 1, 0, 1}
			local floored = math.floor(self.winCountdown)
			local fraction = self.winCountdown - floored
			self.menus.hudFuel.entries[1].text = "Charging... " .. floored
			self.menus.hudFuel.visible = fraction > 0.5
		end
	end

	local hudHeat = Menu(input, self.font)
	hudHeat.offset = -200
	hudHeat.trueTransparency = true
	hudHeat.alignment = "left"
	hudHeat:add()
	hudHeat.beforedraw = function()
		if self.overheat then
			self.menus.hudHeat.entries[1].color = {1, 0, 0, 1}
		else
			self.menus.hudHeat.entries[1].color = {1, 1, 1, 0.2}
		end

		local heat = math.floor(self.heat) .. "%"
		self.menus.hudHeat.entries[1].text = heat
	end

	local gameover = Menu(input, self.font)
	gameover.alignment = "left"
	gameover:add({})
	gameover:add({})
	gameover:add()
	gameover:add({
		select = true;
		text = "Retry";
		onenter = function()
			self.startGameCallback()
			self.menus.gameover.active = false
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
			self.menus.main.active = true
		end
	})

	local gamewon = Menu(input, self.font)
	gamewon.alignment = "center"
	gamewon:add({text = winMessage1})
	gamewon:add({text = winMessage2})
	gamewon:add({text = winMessage3})
	gamewon:add()
	gamewon:add({
		select = true;
		text = "Continue";
		onenter = function()
			self.startGameCallback()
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


	self.menus.main = main
	self.menus.options = options
	self.menus.credits = credits
	self.menus.hudFuel = hudFuel
	self.menus.hudHeat = hudHeat
	self.menus.gameover = gameover
	self.menus.gamewon = gamewon
end


function UI:getState()
	return self.state
end


function UI:setHeat(val)
	self.heat = val
end


function UI:setOverheat(state)
	self.overheat = state
end


function UI:addScore(score)
	self.score = self.score + score * scoreMultiplier
	if self.score >= goal then
		self.goalReached = true
	end
end


function UI:reduceScore(score)
	self.score = self.score - score
	if self.score < 0 then
		self.score = 0
	end
end


function UI:resetScore()
	self.score = 200
end


function UI:getScore()
	return self.score
end


function UI:setState(state)
	self.state = state
	
	if state == "game" then
		self.timer = 0
	end
	if state == "gameover" then
		local score = math.floor(self.score)
		local scorePerc = math.floor(self.score / goal * 100)
		local scoreText =  "F " .. score .. " " ..  scorePerc .. "%"
		self.menus.gameover.entries[1].text = scoreText
		self.menus.gameover.entries[2].text = math.floor(self.displayTimer) .. "s"

		self.menus.hudFuel.active = false
		self.menus.hudHeat.active = false
		self.menus.gameover.active = true
		self.menus.gameover.focused = true
	end
	if state == "win" then
		self.menus.hudFuel.active = false
		self.menus.hudHeat.active = false
		self.menus.gamewon.active = true
		self.menus.gamewon.focused = true
	end
end


function UI:onGameOver()
	self.goalReached = false
	self.winCountdown = countdownTime
	self.displayTimer = self.timer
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
	self.timer = self.timer + dt
	if self.goalReached then
		self.winCountdown = self.winCountdown - 1 * dt;
	end
	if self.goalReached and self.winCountdown <= 1 then
		self:onGameOver()
		print("Game won!")
		self.menus.hudFuel.active = false
		self.menus.hudHeat.active = false
		if self.winCallback ~= nil then
			self.winCallback()
		end
	end
end


function UI:draw()
	if self.showFPS then
		love.graphics.setColor(1, 1, 1, self.hudTransparency)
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
end


return UI
