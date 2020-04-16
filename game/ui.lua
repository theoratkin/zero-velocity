Object = require "classic"
Vector = require "vector"
local UI = Object:extend()


gameName = "Asteroids"
author = "by Theogen Ratkin"
press2Start = "Press Fire to start"
press2Restart = "Press Fire to restart"

task = 10000
taskDesc = "Mine " .. task .. " fuel to escape the Black Hole!"

winMessage1 = "Congratulations!"
winMessage2 = "You have escaped the Black Hole and you are save now."
winMessage3 = "... or are you?"

gameJam = "This game was made for Weekly Game Jam #144 in less than 48 hours."
madeWithLove = "Made with LÖVE: love2d.org"
fontUsed = "Font used: PressStart2P by CodeMan38"


function UI:new()
	self.state = "title"
	self.font = love.graphics.setNewFont(
		"res/PressStart2P-Regular.ttf", 18, "mono"
	)
	self.overheating = 0
	self:resetScore()
	self.countdownTime = 10
	self.winCountdown = self.countdownTime
	self.gameWon = false
	self.fontHeight = self.font:getHeight()
	self.scale = 1.0
	self.center = Vector(
		love.graphics:getWidth() / 2,
		love.graphics:getHeight() / 2
	)
end


function UI:resize(w, h)
	self.center.x = w / 2
	self.center.y = h / 2
end


function UI:getState()
	return self.state
end


function UI:setOverheating(val)
	self.overheating = val
end


function UI:addScore(score)
	self.score = self.score + score
	if self.score >= task then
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
end


function UI:onGameOver()
	self.gameWon = false
	self.winCountdown = self.countdownTime
end


function UI:update(dt)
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


function UI:print_at_center(text, height)
	local width = self.font:getWidth(text) / 2 * self.scale
	self:print(text, self.center.x - width, self.center.y + height)
end


function UI:getCenterPos(text)
	return self.center.x - self.font:getWidth(text) / 2 * self.scale
end


function UI:draw()
	local width = 0
	if self.state == "title" then
		self:print_at_center(gameName, -100)
		self:print_at_center(author, -50)
		self:print_at_center(taskDesc, 50)
		self:print_at_center(press2Start, 100)
	end

	local score = math.floor(self.score)
	local scorePerc = math.floor(self.score / task * 100)

	if self.state == "game" then
		local scoreText =  "F " .. score .. " " ..  scorePerc .. "%"
		self:print(scoreText,self:getCenterPos(scoreText), 5)

		local overheating = "Heat " .. math.floor(self.overheating) .. "%"
		self:print(
			overheating,
			self:getCenterPos(overheating),
			5 + self.fontHeight
		)

		if self.gameWon then
			love.graphics.setColor(1, 1, 0, 1)
			local floored = math.floor(self.winCountdown)
			local charging = "Hyperdrive charging"
			local fraction = self.winCountdown - floored
			if fraction > 0.5 then
				self:print(
					floored,
					self:getCenterPos(floored),
					love.graphics.getHeight() - self.fontHeight * 3
				)
				self:print(
					charging,
					self:getCenterPos(charging),
					love.graphics.getHeight() - self.fontHeight * 2
				)
			end
			love.graphics.setColor(1, 1, 1, 1)
		end
	end

	if self.state == "gameover" then
		local scoreText =  "Fuel: " .. score .. " (" ..  scorePerc .. "%)"
		self:print_at_center("Game Over", -100)
		self:print_at_center(scoreText, -50)
		self:print_at_center(press2Restart, 50)
	end

	if self.state == "win" then
		self:print_at_center(winMessage1, -200)
		self:print_at_center(winMessage2, -150)
		self:print_at_center(winMessage3, -100)

		self:print_at_center(gameJam, 100)
		self:print_at_center(madeWithLove, 150)
		self:print_at_center(fontUsed, 200)
	end
end


return UI
