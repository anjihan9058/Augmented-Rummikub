local RunService = game:GetService("RunService")
local U = require(script.Parent.UI)
local T = require(script.Parent.Theme)
local Tile = require(script.Parent.Tile)
local Effects = {}

function Effects.burst(parent, x, y, color, amount, radius)
	if not U.motion then return end
	local group = U.frame(parent, x, y, 0, 0, nil, nil, nil, 4)
	local rng = Random.new()
	for i = 1, amount do
		local angle = math.pi * 2 * (i + rng:NextNumber(-0.25, 0.25)) / amount
		local dir = Vector2.new(math.cos(angle), math.sin(angle))
		local size = rng:NextNumber(5, 11)
		local particle = U.diamond(group, dir.X * 9, dir.Y * 9, size, if i % 3 == 0 then T.white else color)
		local reach = dir * radius * rng:NextNumber(0.61, 1.21)
		U.tween(particle, rng:NextNumber(0.31, 0.58), {
			Position = UDim2.fromOffset(reach.X, reach.Y),
			Rotation = 135,
			Size = UDim2.fromOffset(1, 1),
			BackgroundTransparency = 1,
		}, Enum.EasingStyle.Quad)
	end
	task.delay(0.63, function()
		group:Destroy()
	end)
end

-- Animate a short toss in logical canvas coordinates. A replacement frame
-- invalidates both endpoints and cancels the effect without stale callbacks.
function Effects.toss(a, source, target, tile)
	if not U.motion or not source or not target or not source.Parent or not target.Parent then return end
	local layer = a.fx
	local base = layer.AbsolutePosition
	local start = (source.AbsolutePosition + source.AbsoluteSize / 2 - base) / a.scale
	local goal = (target.AbsolutePosition + target.AbsoluteSize / 2 - base) / a.scale
	if (start - goal).Magnitude < 2 then return end
	local w = source.AbsoluteSize.X / a.scale
	if w < 1 or target.AbsoluteSize.X < 1 then return end
	local finishWidth = target.AbsoluteSize.X / a.scale
	local lift = math.min((start - goal).Magnitude * 0.2, 81)
	local ghost = Tile.draw(layer, tile, start.X, start.Y, w)
	ghost.AnchorPoint = Vector2.new(0.5, 0.5)
	local scale = U.new("UIScale", ghost, { Scale = 1 })
	local duration = 0.205
	local began = os.clock()
	target.Visible = false
	local connection
	connection = RunService.RenderStepped:Connect(function()
		if not ghost.Parent or not target.Parent or not U.motion then
			connection:Disconnect()
			if target.Parent then target.Visible = true end
			ghost:Destroy()
			return
		end
		local t = math.clamp((os.clock() - began) / duration, 0, 1)
		local mix = 1 - (1 - t) ^ 2
		local arc = math.sin(math.pi * t)
		local point = start:Lerp(goal, mix)
		ghost.Position = UDim2.fromOffset(point.X, point.Y - lift * arc)
		ghost.Rotation = math.clamp((goal.X - start.X) * 0.044, -12, 12) * arc
		scale.Scale = 1 + (finishWidth / w - 1) * mix + 0.11 * arc
		if t >= 1 then
			connection:Disconnect()
			target.Visible = true
			ghost:Destroy()
			Effects.burst(layer, goal.X, goal.Y, T.mint, 7, finishWidth * 0.9)
		end
	end)
end

function Effects.shine(parent, width, height, color)
	if not U.motion then return end
	local shine = U.frame(parent, 0, 0, width, height, color, math.min(15, height * 0.3), 0.48, 3)
	U.tween(shine, 0.55, { BackgroundTransparency = 1 })
	task.delay(0.6, function()
		shine:Destroy()
	end)
end

return Effects
