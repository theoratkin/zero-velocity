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
	self.font = love.graphics.setNewFont("res/PressStart2P-Regular.ttf", 20)
	self.overheating = 0
	self:resetScore()
end


function UI:getCenter()
	return Vector(
		love.graphics:getWidth() / 2,
		love.graphics:getHeight() / 2
	)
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
		print("Game won!")
		if self.winCallback ~= nil then
			self.winCallback()
		end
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


function UI:update(dt)
end


function UI:print_at_center(text, height)
	local center = self:getCenter()
	local width = self.font:getWidth(text) / 2
		love.graphics.print(text, center.x - width, center.y + height)
end


function UI:draw()
	local center = self:getCenter()
	local width = 0
	if self.state == "title" then
		self:print_at_center(gameName, -100)
		self:print_at_center(author, -50)
		self:print_at_center(taskDesc, 50)
		self:print_at_center(press2Start, 100)
	end
	
	local score = "Fuel: " .. math.floor(self.score) .. " (" .. math.floor(self.score/task*100) .. "%)"
	if self.state == "game" then
		love.graphics.print(score, 5, 5)
		local overheating = "Overheating: " .. math.floor(self.overheating) .. "%"
		love.graphics.print(overheating, 5, 5 + self.font:getHeight())
	end

	if self.state == "gameover" then
		self:print_at_center("Game Over", -100)
		self:print_at_center(score, -50)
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
