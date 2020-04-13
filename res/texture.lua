Object = require "classic"
local Texture = Object:extend()


function Texture:new(path)
	self.image = love.graphics.newImage(path)
	self.quads = {}

	-- It's a pixel art game, so we're never going to use linear filtering.
	self.image:setFilter("nearest", "nearest")

	-- Adding a fullsize quad as a shortcut.
	self:addQuad("fullsize", 0, 0, self.image:getWidth(), self.image:getHeight())
end


function Texture:getImage()
	return self.image
end


function Texture:addQuad(name, x, y, h, w)
	self.quads[name] = love.graphics.newQuad(
		x, y, h, w, self.image:getWidth(), self.image:getHeight()
	)
end


function Texture:getQuad(name)
	return self.quads[name]
end


return Texture
