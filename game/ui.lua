Object = require "classic"
Vector = require "vector"
local UI = Object:extend()

goal = 10000
scoreMultiplier = 0.3
countdownTime = 10

gameName = "Zero Velocity"
author = "Theogen Ratkin"
press2Start = "Press Fire to start"
press2Restart = "Press Fire to restart"

rulesDesc1 = "Mine " .. goal .. " fuel to escape the Black Hole!"
rulesDesc2 = "The hotter the lasers are, the more damage they deal."
rulesDesc3 = "But be careful to avoid overheating!"

winMessage1 = "Congratulations!"
winMessage2 = "You have escaped the Black Hole and you are save now."
winMessage3 = "... or are you?"

gameJam = "This game was made for Weekly Game Jam #144 in less than 48 hours."
madeByMeWithLove = "Made by " .. author .. " with LÖVE"
madeWithLove = "Made with LÖVE"
musicUsed = "Music by Eric Skiff"
fontUsed = "Font PressStart2P by CodeMan38"
laserSoundEffect = "Laser sound effect by sharesynth"

thanksForPlaying = "Thanks for playing!"


function UI:new()
	self.state = "title"
	self.font = love.graphics.setNewFont(
		"res/PressStart2P-Regular.ttf", 18, "mono"
	)
	self.heat = 0
	self.overheat = false
	self:resetScore()
	self.winCountdown = countdownTime
	self.gameWon = false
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
end


function UI:resize(w, h)
	self.center.x = w / 2
	self.center.y = h / 2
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
		self.gameWon = true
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


function UI:setWinCallback(func)
	self.winCallback = func
end


function UI:setState(state)
	self.state = state
	
	if state == "game" then
		self.timer = 0
	end
end


function UI:onGameOver()
	self.gameWon = false
	self.winCountdown = countdownTime
	self.displayTimer = self.timer
end


function UI:toggleFPS()
	self.showFPS = not self.showFPS
end


function UI:update(dt)
	self.timer = self.timer + dt
	if self.gameWon then
		self.winCountdown = self.winCountdown - 1 * dt;
	end
	if self.gameWon and self.winCountdown <= 1 then
		self:onGameOver()
		print("Game won!")
		if self.winCallback ~= nil then
			self.winCallback()
		end
	end
end


function UI:print(text, x, y)
	love.graphics.print(text, x, y, 0, self.scale, self.scale)
end


function UI:printAtCenter(text, height)
	local width = self.font:getWidth(text) / 2 * self.scale
	self:print(text, self.center.x - width, self.center.y + height)
end


function UI:alignCenter(text)
	return self.center.x - self.font:getWidth(text) / 2 * self.scale
end


function UI:alignLeft(text)
	return self.center.x - self.font:getWidth(text) * self.scale
end


function UI:alignRight(text)
	return self.center.x + self.font:getWidth(text) * self.scale
end


function UI:draw()
	if self.state == "title" then
		local titleOffset = -300
		self:printAtCenter(gameName, titleOffset)
		self:printAtCenter("by " .. author, titleOffset + self.fontHeight)

		self:printAtCenter(press2Start, -150)

		local descOffset = -45
		self:printAtCenter(rulesDesc1, descOffset)
		self:printAtCenter(rulesDesc2, descOffset + self.fontHeight)
		self:printAtCenter(rulesDesc3, descOffset + self.fontHeight * 2)

		local creditsOffset = 50
		self:printAtCenter(madeWithLove, creditsOffset + self.fontHeight * 2)
		self:printAtCenter(musicUsed, creditsOffset + self.fontHeight * 3)
		self:printAtCenter(fontUsed, creditsOffset + self.fontHeight * 4)
		self:printAtCenter(laserSoundEffect, creditsOffset + self.fontHeight * 5)
		self:printAtCenter(gameJam, creditsOffset + self.fontHeight * 8)
	end

	local score = math.floor(self.score)
	local scorePerc = math.floor(self.score / goal * 100)

	if self.state == "game" then
		love.graphics.setColor(1, 1, 1, self.hudTransparency)
		local scoreText =  "F " .. score .. " " ..  scorePerc .. "%"
		self:print(
			scoreText,
			self:alignLeft(scoreText) - 150,
			self.center.y
		)

		if self.overheat then
			love.graphics.setColor(1, 0, 0, 1)
		end

		local heat = math.floor(self.heat) .. "%"
		self:print(
			heat,
			self:alignLeft(heat) + 200,
			self.center.y
		)
		love.graphics.setColor(1, 1, 1, self.hudTransparency)

		if self.gameWon then
			love.graphics.setColor(1, 1, 0, 1)
			local floored = math.floor(self.winCountdown)
			local charging = "Hyperdrive charging"
			local fraction = self.winCountdown - floored
			if fraction > 0.5 then
				self:print(
					floored,
					self:alignCenter(floored),
					love.graphics.getHeight() - self.fontHeight * 3
				)
				self:print(
					charging,
					self:alignCenter(charging),
					love.graphics.getHeight() - self.fontHeight * 2
				)
			end
		end
		love.graphics.setColor(1, 1, 1, 1)
	end

	if self.state == "gameover" then
		local scoreText =  "Fuel: " .. score .. " (" ..  scorePerc .. "%)"
		self:printAtCenter("Game Over", -100)
		local statsOffset = -40
		self:printAtCenter(scoreText, statsOffset)
		self:printAtCenter(
			"Time: " .. math.floor(self.displayTimer) .. "s",
			statsOffset + self.fontHeight
		)
		self:printAtCenter(press2Restart, 50)
	end

	if self.state == "win" then
		local msgOffset = 0
		self:printAtCenter(winMessage1, msgOffset + self.fontHeight * -3)
		self:printAtCenter(winMessage2, msgOffset + self.fontHeight * -2)
		self:printAtCenter(winMessage3, msgOffset + self.fontHeight * -1)

		love.graphics.setColor(0, 1, 1, 1)
		self:printAtCenter(thanksForPlaying, 100)
		love.graphics.setColor(1, 1, 1, 1)
	end

	if self.showFPS then
		love.graphics.setColor(1, 1, 1, self.hudTransparency)
		self:print(love.timer.getFPS(), 5, 5)
		love.graphics.setColor(1, 1, 1, 1)
	end
end


return UI
