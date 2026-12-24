-- Paper-cut mountains and an illuminated observatory. The sky spans the
-- whole device, independently of the safe-area layout for controls.
local U = require(script.Parent.UI)
local T = require(script.Parent.Theme)
local Tile = require(script.Parent.Tile)
local Icons = require(script.Parent.Icons)
local Artwork = require(script.Parent.Artwork)
local Sky = {}
local hex = Color3.fromHex

local function slope(parent, x, y, w, h, color, right)
	local f = U.frame(parent, x, y, w, h, color)
	U.new("UIGradient", f, {
		Rotation = if right then 45 else 135,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.498, 1),
			NumberSequenceKeypoint.new(0.502, 0),
			NumberSequenceKeypoint.new(1, 0),
		}),
	})
end

local function peaks(parent, positions, floor, bright, shade)
	for _, p in ipairs(positions) do
		local x, y, w = p[1], p[2], p[3]
		local split = math.floor(w * (p[4] or 0.46))
		slope(parent, x - split, y, split + 1, floor - y, bright, true)
		slope(parent, x, y, w - split, floor - y, shade, false)
	end
end

local function tower(parent, x, y, scale)
	local f = U.fit(parent, x, y, 188 * scale, 165 * scale, 188, 165)
	local wall, shadow, light = hex("1A2953"), hex("101C42"), T.gold
	U.frame(f, 27, 120, 137, 45, shadow)
	U.frame(f, 38, 98, 110, 25, wall)
	U.frame(f, 53, 51, 78, 77, wall)
	U.dot(f, 92, 53, 79, wall)
	U.frame(f, 92, 56, 39, 58, shadow)
	U.line(f, 87, 51, 135, 14, shadow, 14)
	U.line(f, 120, 27, 146, 7, wall, 19)
	U.line(f, 138, 1, 152, 19, shadow, 5)
	U.frame(f, 49, 51, 86, 5, shadow, 2)
	U.frame(f, 47, 95, 90, 6, shadow, 2)
	U.line(f, 55, 49, 62, 32, T.lilac, 2, 0.64)
	for i = 0, 4 do
		U.frame(f, 59 + i * 14, 66, 5, 13, light, 2, if i == 3 then 0.7 else 0.1)
	end
	for i = 0, 10 do
		U.frame(f, 39 + i * 11, 133, 3, 7, light, 1, if i % 3 == 0 then 0.8 else 0.28)
	end
	U.halo(f, 67, 74, 67, T.gold, 0.36)
	U.line(f, 22, 87, 22, 155, shadow, 4)
	U.dot(f, 22, 87, 5, T.rose)
	U.halo(f, 22, 87, 18, T.rose, 1)
end

function Sky.paint(root)
	root:ClearAllChildren()
	local backdrop = U.full(root, Color3.new(1, 1, 1))
	U.new("UIGradient", backdrop, {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, hex("070F2B")),
			ColorSequenceKeypoint.new(0.38, hex("192E61")),
			ColorSequenceKeypoint.new(0.61, hex("484F93")),
			ColorSequenceKeypoint.new(0.76, hex("B17EA3")),
			ColorSequenceKeypoint.new(0.84, hex("EBAD99")),
			ColorSequenceKeypoint.new(1, hex("182243")),
		}),
	})
	local painted = Artwork.sky(root)
	local space = U.full(root)
	local layer = U.frame(space, 0, 0, 1920, 1000)
	layer.AnchorPoint = Vector2.new(0.5, 0.5)
	layer.Position = UDim2.fromScale(0.5, 0.5)
	local scale = U.new("UIScale", layer, { Scale = 1 })
	local function size()
		local dims = space.AbsoluteSize
		scale.Scale = math.max(0.1, dims.X / 1920, dims.Y / 1000)
	end
	size()
	space:GetPropertyChangedSignal("AbsoluteSize"):Connect(size)
	local rng = Random.new(3924)
	U.halo(layer, 1350, 340, 900, hex("4FB7C7"), 0.62)
	U.halo(layer, 860, 660, 850, hex("AF78E7"), 0.45)
	for i = 1, (if painted then 55 else 136) do
		local x, y = rng:NextInteger(10, 1910), rng:NextInteger(0, 726)
		local c = if i % 7 == 0 then T.gold elseif i % 5 == 0 then T.mint else T.white
		if i % 8 == 0 then
			local s = U.spark(layer, x, y, rng:NextInteger(7, 15), c, 0.23)
			if i % 16 == 0 then
				local k = U.new("UIScale", s, { Scale = 0.75 })
				s.AnchorPoint = Vector2.new(0.5, 0.5)
				U.tween(
					k,
					1.55 + i * 0.009,
					{ Scale = 1.18 },
					Enum.EasingStyle.Sine,
					Enum.EasingDirection.InOut,
					-1,
					true
				)
			end
		else
			U.dot(layer, x, y, rng:NextInteger(12, 35) * 0.1, c, rng:NextNumber(0.08, 0.68))
		end
	end
	for _, chain in ipairs({
		{ { 90, 176 }, { 162, 229 }, { 228, 128 }, { 304, 148 }, { 409, 69 } },
		{ { 689, 199 }, { 816, 153 }, { 891, 224 }, { 962, 177 }, { 1112, 246 } },
		{ { 1457, 128 }, { 1543, 54 }, { 1641, 133 }, { 1771, 92 }, { 1810, 180 } },
	}) do
		for i, p in ipairs(chain) do
			if i > 1 then
				local a = chain[i - 1]
				U.line(layer, a[1], a[2], p[1], p[2], T.blue, 1, 0.77)
			end
			U.dot(layer, p[1], p[2], 4, T.white, 0.1)
		end
	end
	for i = 1, 3 do
		local streak = U.frame(layer, 360 + i * 418, 58 + i * 38, 1, 1)
		local tail = U.frame(streak, 0, 0, 140, 2, T.white)
		tail.Rotation = -28
		U.fade(tail, 0.16, 1, 0)
		U.spark(streak, 8, 32, 9, T.white)
		U.tween(
			streak,
			15 + i * 2,
			{ Position = streak.Position - UDim2.fromOffset(780, -415) },
			Enum.EasingStyle.Linear,
			Enum.EasingDirection.InOut,
			-1,
			false,
			2 * i
		)
	end

	if painted then
		local mask = U.full(root, T.ink)
		U.fade(mask, 0.55, 0.98, 0)
		return
	end
	peaks(layer, {
		{ 125, 570, 710 },
		{ 420, 690, 740 },
		{ 620, 565, 650 },
		{ 845, 704, 570 },
		{ 1115, 610, 773 },
		{ 1480, 665, 751 },
		{ 1700, 550, 790 },
		{ 1910, 634, 590 },
	}, 1000, hex("575386"), hex("45477B"))
	peaks(layer, {
		{ 88, 621, 630 },
		{ 310, 723, 710 },
		{ 599, 742, 750 },
		{ 1024, 703, 920 },
		{ 1410, 772, 780 },
		{ 1733, 632, 840 },
		{ 1903, 690, 570 },
	}, 1000, hex("394577"), hex("303960"))
	for i = 1, 36 do
		local line = U.frame(
			layer,
			rng:NextInteger(-50, 1850),
			rng:NextInteger(635, 785),
			rng:NextInteger(60, 310),
			rng:NextInteger(1, 4),
			T.rose,
			4,
			0.69
		)
		U.fade(line, 0.22, 1, 0)
	end
	tower(layer, 1540, 601, 1.15)
	peaks(layer, {
		{ -35, 680, 1130 },
		{ 287, 834, 780 },
		{ 640, 868, 840 },
		{ 903, 847, 660 },
		{ 1290, 833, 777 },
		{ 1648, 769, 866 },
		{ 1909, 662, 796 },
	}, 1000, hex("1A2A53"), hex("121F46"))
	peaks(layer, {
		{ 107, 806, 1100 },
		{ 517, 903, 830 },
		{ 861, 926, 740 },
		{ 1243, 890, 987 },
		{ 1591, 863, 710 },
		{ 1910, 742, 700 },
	}, 1000, T.midnight, T.ink)
	local foot = U.frame(root, 0, 0, 0, 0, T.ink)
	foot.Position = UDim2.fromScale(0, 0.78)
	foot.Size = UDim2.fromScale(1, 0.22)
	U.fade(foot, 1, 0)
	local mask = U.full(root, T.ink)
	U.fade(mask, 0.24, 0.83, 0)
end

function Sky.orrery(parent, x, y, w, h)
	local f = U.fit(parent, x, y, w, h, 600, 556)
	f.Name = "별의 궤도"
	U.halo(f, 300, 267, 596, T.blue, 1.2)
	U.halo(f, 340, 278, 390, T.mint, 0.75)
	U.ring(f, 300, 267, 490, T.foam, 0.7, 1.2)
	U.ring(f, 300, 267, 464, T.foam, 0.83, 1)
	U.ring(f, 300, 267, 358, T.foam, 0.75, 1.3)
	local orbit = U.frame(f, 300, 267, 490, 490)
	orbit.AnchorPoint = Vector2.new(0.5, 0.5)
	for i = 0, 31 do
		local angle = math.pi * i / 16
		local px, py = 245 + 245 * math.cos(angle), 245 + 245 * math.sin(angle)
		if i % 8 == 0 then
			U.diamond(orbit, px, py, 12, T.gold)
			U.diamond(orbit, px, py, 6, T.midnight)
		else
			U.dot(orbit, px, py, if i % 4 == 0 then 7 else 3, T.foam, 0.2)
		end
	end
	U.tween(orbit, 105, { Rotation = 360 }, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1)
	for i, pos in ipairs({ { 70, 170 }, { 163, 483 }, { 517, 91 }, { 503, 411 }, { 330, 26 } }) do
		local color = if i % 2 == 0 then T.gold else T.foam
		U.halo(f, pos[1], pos[2], 60, color, 0.95)
		U.spark(f, pos[1], pos[2], if i == 3 then 42 else 27, color)
	end
	local emblem = if U.skin == 1 then Artwork.place(f, 21, -5, 558) else nil
	if emblem then
		U.float(emblem, 10, 3.5)
		U.spark(f, 213, 165, 27, T.white)
		U.spark(f, 487, 309, 20, T.foam)
		return f
	end
	local rear = U.frame(f, 31, 193, 538, 161, nil, 84)
	rear.Rotation = -18
	U.stroke(rear, T.gold, 0.33, 1.75)
	local a = Tile.draw(f, { r = 6, s = 2 }, 91, 178, 161, { rotation = -20, hero = true })
	local b = Tile.draw(f, { r = 8, s = 2 }, 341, 151, 161, { rotation = 19, hero = true })
	local c = Tile.draw(f, { r = 7, s = 2 }, 202, 118, 180, { rotation = -4, hero = true })
	U.float(a, 12, 3.1)
	U.float(b, 17, 3.6)
	U.float(c, 15, 2.5)
	local charm = U.frame(f, 289, 331, 91, 91, T.ink, 47, 0.12)
	U.stroke(charm, T.gold, 0, 2.2)
	U.ring(charm, 45.5, 45.5, 78, T.gold, 0.54, 1.4)
	U.halo(charm, 45, 45, 85, T.gold, 0.67)
	Icons.draw(charm, "diamond", 17, 17, 57, T.gold)
	U.float(charm, 10, 2.5)
	U.spark(f, 220, 139, 47, T.white)
	U.spark(f, 516, 291, 31, T.foam)
	U.spark(f, 73, 362, 37, T.gold)
	return f
end

return Sky
