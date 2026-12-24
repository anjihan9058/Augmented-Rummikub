-- Small vector marks, built in a 32-unit square. No marketplace assets.
local U = require(script.Parent.UI)
local T = require(script.Parent.Theme)
local Icons = {}

function Icons.draw(parent, key, x, y, size, color)
	local f = U.fit(parent, x, y, size, size, 32, 32)
	f.Name = tostring(key)
	local c = color or T.white
	local function l(x1, y1, x2, y2, weight)
		U.line(f, x1, y1, x2, y2, c, weight or 2.6)
	end
	local function path(coords, weight)
		for i = 1, #coords - 3, 2 do
			l(coords[i], coords[i + 1], coords[i + 2], coords[i + 3], weight)
		end
	end
	local function dot(a, b, d)
		U.dot(f, a, b, d, c)
	end
	local function ring(a, b, d, t)
		U.ring(f, a, b, d, c, 0, t or 2)
	end
	local function star(a, b, d)
		U.spark(f, a, b, d, c)
	end
	local function rays(count, inner, outer, width)
		for n = 1, count do
			local angle = math.pi * n * 2 / count
			local dx, dy = math.sin(angle), math.cos(angle)
			l(16 + inner * dx, 16 + inner * dy, 16 + outer * dx, 16 + outer * dy, width)
		end
	end
	if key == 1 or key == "sun" then
		dot(16, 16, 14)
		rays(8, 10, 15, 2.8)
	elseif key == 2 or key == "wave" then
		for i = 0, 1 do
			local a = i * 8
			path({ 2, 14 + a, 8, 8 + a, 16, 14 + a, 24, 8 + a, 30, 14 + a }, 3.5)
		end
	elseif key == 3 or key == "bloom" then
		for i = 1, 4 do
			local theta = i * math.pi / 2
			local p = U.frame(f, 16 + math.cos(theta) * 8, 16 + math.sin(theta) * 8, 12, 10, c, 5)
			p.AnchorPoint = Vector2.new(0.5, 0.5)
			p.Rotation = i * 90
		end
		dot(16, 16, 5)
	elseif key == 4 or key == "moon" then
		path({ 17, 3, 10, 5, 5, 11, 4, 18, 7, 24, 14, 28, 22, 27, 28, 21, 21, 22, 15, 19, 12, 14, 13, 8, 17, 3 }, 3)
		path({ 11, 7, 8, 15, 10, 21, 16, 25, 23, 24 }, 3.5)
		star(24, 10, 10)
	elseif key == "play" then
		path({ 8, 4, 27, 16, 8, 28, 8, 4 }, 3)
		path({ 12, 10, 21, 16, 12, 22, 12, 10 }, 3)
	elseif key == "group" then
		ring(12, 10, 10, 2.6)
		path({ 2, 27, 3, 22, 8, 19, 16, 19, 21, 22, 22, 27 }, 2.8)
		path({ 21, 6, 25, 8, 26, 12, 23, 15 }, 2.6)
		path({ 24, 19, 29, 22, 30, 27 }, 2.5)
	elseif key == "user" then
		ring(16, 9, 11, 2.6)
		path({ 4, 28, 6, 23, 12, 19, 20, 19, 26, 23, 28, 28 }, 3)
	elseif key == "settings" then
		ring(16, 16, 21, 3)
		ring(16, 16, 8, 2.5)
		rays(8, 11, 15, 3.2)
	elseif key == "guide" then
		path({ 16, 9, 10, 6, 2, 6, 2, 24, 10, 24, 16, 27, 22, 24, 30, 24, 30, 6, 22, 6, 16, 9, 16, 27 }, 2.4)
	elseif key == "close" then
		l(7, 7, 25, 25, 3)
		l(25, 7, 7, 25, 3)
	elseif key == "back" then
		path({ 14, 6, 4, 16, 14, 26 }, 3)
		l(5, 16, 28, 16, 3)
	elseif key == "check" then
		path({ 4, 16, 12, 24, 28, 7 }, 3.4)
	elseif key == "plus" then
		l(5, 16, 27, 16, 3)
		l(16, 5, 16, 27, 3)
	elseif key == "minus" then
		l(5, 16, 27, 16, 3)
	elseif key == "swap" then
		path({ 3, 10, 27, 10, 21, 4 }, 2.8)
		path({ 29, 22, 5, 22, 11, 28 }, 2.8)
	elseif key == "sort" then
		l(4, 7, 20, 7)
		l(4, 15, 16, 15)
		l(4, 23, 12, 23)
		l(24, 6, 24, 26)
		path({ 18, 20, 24, 26, 30, 20 })
	elseif key == "history" then
		path({ 3, 4, 3, 12, 11, 12 })
		path({ 3, 12, 8, 6, 15, 4, 22, 5, 27, 10, 29, 17, 26, 24, 20, 28, 12, 28, 6, 24, 4, 20 })
		path({ 16, 10, 16, 17, 21, 20 })
	elseif key == "lock" then
		U.frame(f, 5, 13, 22, 16, c, 4)
		path({ 9, 14, 9, 9, 11, 5, 16, 3, 21, 5, 23, 9, 23, 14 }, 3)
	elseif key == "cup" then
		path({ 7, 4, 25, 4, 24, 14, 21, 19, 16, 21, 11, 19, 8, 14, 7, 4 }, 2.6)
		path({ 7, 7, 2, 7, 3, 13, 9, 16 }, 2)
		path({ 25, 7, 30, 7, 29, 13, 23, 16 }, 2)
		l(16, 21, 16, 28, 3)
		l(9, 29, 23, 29, 3)
		star(16, 11, 8)
	elseif key == "bot" then
		local a = U.frame(f, 4, 8, 24, 19, nil, 6)
		U.stroke(a, c, 0, 2.5)
		dot(12, 17, 4)
		dot(20, 17, 4)
		l(16, 8, 16, 3)
		dot(16, 3, 4)
		l(1, 15, 1, 20)
		l(31, 15, 31, 20)
	elseif key == "pulse" then
		path({ 1, 17, 8, 17, 13, 5, 19, 28, 24, 13, 27, 17, 31, 17 }, 2.6)
	elseif key == "prism" then
		path({ 2, 27, 16, 4, 30, 27, 2, 27 }, 2.6)
		path({ 9, 27, 16, 14, 23, 27 }, 2.4)
	elseif key == "target" then
		ring(16, 16, 23)
		ring(16, 16, 12)
		dot(16, 16, 4)
		rays(4, 11, 16, 2.2)
	elseif key == "stack" then
		path({ 2, 10, 16, 3, 30, 10, 16, 17, 2, 10 })
		path({ 2, 16, 16, 23, 30, 16 })
		path({ 2, 22, 16, 29, 30, 22 })
	elseif key == "comet" then
		star(22, 10, 20)
		l(2, 22, 12, 12)
		l(7, 26, 17, 16)
		l(13, 30, 22, 21)
	elseif key == "orbit" then
		local band = U.frame(f, 1, 10, 30, 12, nil, 8)
		band.Rotation = -34
		U.stroke(band, c, 0, 2)
		dot(16, 16, 13)
		dot(26, 8, 5)
	elseif key == "twin" then
		star(10, 20, 20)
		star(23, 10, 17)
		dot(25, 24, 3)
		dot(6, 6, 3)
	elseif key == "crest" then
		path({ 2, 12, 10, 18, 16, 5, 22, 18, 30, 12, 26, 25, 6, 25, 2, 12 })
		l(7, 29, 25, 29)
		star(16, 18, 7)
	elseif key == "diamond" then
		path({ 2, 16, 16, 2, 30, 16, 16, 30, 2, 16 }, 2.2)
		star(16, 16, 16)
	elseif key == "compass" then
		ring(16, 16, 23, 2)
		path({ 6, 26, 12, 12, 26, 6, 20, 20, 6, 26 })
	elseif key == "info" then
		ring(16, 16, 25, 2.6)
		l(16, 14, 16, 23, 3)
		dot(16, 9, 3.6)
	else
		star(16, 16, 30)
		if key == "star" then
			l(6, 6, 26, 26, 1.6)
			l(6, 26, 26, 6, 1.6)
		end
	end
	return f
end

function Icons.paint(key)
	return function(parent, x, y, size, color)
		return Icons.draw(parent, key, x, y, size, color)
	end
end

function Icons.button(parent, key, x, y, size, callback, color, title)
	local f = U.frame(parent, x, y, size, size)
	local b = U.frame(f, 0, 0, size, size, T.deep, size * 0.34, 0.1)
	local edge = U.stroke(b, T.edge, 0.55)
	Icons.draw(b, key, size * 0.245, size * 0.245, size * 0.51, color or T.white)
	local hit = U.hit(f, -2, -2, size + 4, size + 4, callback, title or tostring(key))
	U.feedback(hit, b, 0, 0, edge)
	return f
end

return Icons
