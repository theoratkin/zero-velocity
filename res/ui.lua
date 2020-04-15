Object = require "classic"
Vector = require "vector"
local UI = Object:extend()


gameName = "Asteroids"
author = "by Theogen Ratkin"
press2Start = "Press Fire to start"
press2Restart = "Press Fire to restart"


function UI:new()
	self.state = "title"
	self.score = 0
	self.font = love.graphics.setNewFont("PressStart2P-Regular.ttf", 20)
	self.overheating = 0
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
end


function UI:resetScore()
	self.score = 0
end


function UI:setState(state)
	self.state = state
end


function UI:update(dt)
end


function UI:draw()
	local center = self:getCenter()
	local width = 0
	if self.state == "title" then
		width = self.font:getWidth(gameName) / 2
		love.graphics.print(gameName, center.x - width, center.y - 100)
		width = self.font:getWidth(author) / 2
		love.graphics.print(author, center.x - width, center.y - 50)
		width = self.font:getWidth(press2Start) / 2
		love.graphics.print(press2Start, center.x - width, center.y + 50)
	end
	
	if self.state == "game" then
		love.graphics.print("Score: " .. self.score, 5, 5)
		love.graphics.print("Overheating: " .. math.floor(self.overheating), 5, 5 + self.font:getHeight())
	end

	if self.state == "gameover" then
		width = self.font:getWidth("Game Over") / 2
		love.graphics.print("Game Over", center.x - width, center.y - 100)
		local score = "Score: " .. self.score
		width = self.font:getWidth(score) / 2
		love.graphics.print(score, center.x - width, center.y - 50)
		width = self.font:getWidth(press2Restart) / 2
		love.graphics.print(press2Restart, center.x - width, center.y + 50)
	end
end


return UI
