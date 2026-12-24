local TweenService = game:GetService("TweenService")
local T = require(script.Parent.Theme)
local UI = { motion = true, contrast = false, skin = 1 }
local xy = UDim2.fromOffset
local center = Vector2.new(0.5, 0.5)

function UI.new(class, parent, props)
	local obj = Instance.new(class)
	for k, v in pairs(props) do
		obj[k] = v
	end
	obj.Parent = parent
	return obj
end

function UI.corner(obj, radius)
	return UI.new("UICorner", obj, { CornerRadius = UDim.new(0, radius) })
end

function UI.stroke(obj, color, transparency, width)
	return UI.new("UIStroke", obj, {
		Color = color,
		Transparency = transparency or 0,
		Thickness = width or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
	})
end

function UI.gradient(obj, top, bottom, angle)
	return UI.new("UIGradient", obj, {
		Color = ColorSequence.new(top, bottom),
		Rotation = angle or 90,
	})
end

function UI.fade(obj, left, right, angle)
	return UI.new("UIGradient", obj, {
		Transparency = NumberSequence.new(left, right),
		Rotation = angle or 90,
	})
end

function UI.frame(parent, x, y, w, h, color, radius, alpha, z)
	local f = UI.new("Frame", parent, {
		Name = "Layer",
		BorderSizePixel = 0,
		BackgroundColor3 = color or T.white,
		BackgroundTransparency = if color then alpha or 0 else 1,
		Position = xy(x, y),
		Size = xy(w, h),
		ZIndex = z or 1,
	})
	if radius and radius > 0 then UI.corner(f, radius) end
	return f
end

function UI.full(parent, color, alpha, z)
	local f = UI.frame(parent, 0, 0, 0, 0, color, 0, alpha, z)
	f.Size = UDim2.fromScale(1, 1)
	return f
end

function UI.fit(parent, x, y, w, h, nativeW, nativeH, cover)
	local f = UI.frame(parent, x + w / 2, y + h / 2, nativeW, nativeH)
	f.AnchorPoint = center
	local ratio = if cover then math.max(w / nativeW, h / nativeH) else math.min(w / nativeW, h / nativeH)
	UI.new("UIScale", f, { Scale = ratio })
	return f
end

function UI.label(parent, text, x, y, w, h, size, color, font, align, wrap)
	local obj = UI.new("TextLabel", parent, {
		Name = "Text",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = xy(x, y),
		Size = xy(w, h),
		Font = font or T.font,
		TextSize = size,
		Text = tostring(text),
		TextColor3 = color or T.white,
		TextXAlignment = align or Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextWrapped = wrap or false,
		TextTruncate = if wrap then Enum.TextTruncate.None else Enum.TextTruncate.AtEnd,
		AutoLocalize = false,
		RichText = false,
	})
	return obj
end

function UI.left(parent, text, x, y, w, h, size, color, font, wrap)
	return UI.label(parent, text, x, y, w, h, size, color, font, Enum.TextXAlignment.Left, wrap)
end

function UI.right(parent, text, x, y, w, h, size, color, font)
	return UI.label(parent, text, x, y, w, h, size, color, font, Enum.TextXAlignment.Right)
end

function UI.line(parent, x1, y1, x2, y2, color, thickness, alpha)
	local dx, dy = x2 - x1, y2 - y1
	local obj = UI.frame(
		parent,
		(x1 + x2) / 2,
		(y1 + y2) / 2,
		math.sqrt(dx * dx + dy * dy),
		thickness or 1,
		color,
		thickness or 1,
		alpha
	)
	obj.AnchorPoint = center
	obj.Rotation = math.deg(math.atan2(dy, dx))
	return obj
end

function UI.dot(parent, x, y, diameter, color, alpha)
	return UI.frame(parent, x - diameter / 2, y - diameter / 2, diameter, diameter, color, diameter, alpha)
end

function UI.ring(parent, x, y, diameter, color, alpha, thickness)
	local f = UI.frame(parent, x - diameter / 2, y - diameter / 2, diameter, diameter, nil, diameter)
	UI.stroke(f, color, alpha, thickness)
	return f
end

function UI.diamond(parent, x, y, size, color, alpha)
	local f = UI.frame(parent, x - size / 2, y - size / 2, size, size, color, size / 8, alpha)
	f.Rotation = 45
	return f
end

function UI.spark(parent, x, y, size, color, alpha)
	local f = UI.frame(parent, x - size / 2, y - size / 2, size, size)
	local m = size / 2
	UI.diamond(f, m, m, size * 0.38, color, alpha)
	UI.frame(f, m - size * 0.056, 0, size * 0.112, size, color, m, alpha)
	UI.frame(f, 0, m - size * 0.056, size, size * 0.112, color, m, alpha)
	return f
end

function UI.halo(parent, x, y, diameter, color, strength)
	local f = UI.frame(parent, x - diameter / 2, y - diameter / 2, diameter, diameter)
	for i = 1, 9 do
		UI.dot(
			f,
			diameter / 2,
			diameter / 2,
			diameter * (1 - (i - 1) * 0.105),
			color,
			1 - math.min(1, (strength or 1) * (0.012 + i * i / 650))
		)
	end
	return f
end

function UI.tween(obj, time, props, style, direction, repeats, reverse, delay)
	if not UI.motion then
		if not repeats then
			for k, v in pairs(props) do
				obj[k] = v
			end
		end
		return
	end
	local tween = TweenService:Create(
		obj,
		TweenInfo.new(
			time,
			style or Enum.EasingStyle.Quad,
			direction or Enum.EasingDirection.Out,
			repeats or 0,
			reverse or false,
			delay or 0
		),
		props
	)
	tween:Play()
	return tween
end

function UI.rise(obj, delay, distance)
	if not UI.motion then return end
	local pos = obj.Position
	obj.Position = pos + xy(0, distance or 18)
	UI.tween(obj, 0.36, { Position = pos }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, nil, nil, delay)
end

function UI.float(obj, amplitude, seconds)
	UI.tween(
		obj,
		seconds or 3,
		{ Position = obj.Position - xy(0, amplitude) },
		Enum.EasingStyle.Sine,
		Enum.EasingDirection.InOut,
		-1,
		true
	)
end

function UI.panel(parent, x, y, w, h, radius, tone, edge, alpha)
	local r = radius or 22
	local f = UI.frame(parent, x, y, w, h)
	f.Name = "Panel"
	UI.frame(f, 0, 6, w, h, T.shadow, r, 0.59, 0)
	local plate = UI.frame(f, 0, 0, w, h, Color3.new(1, 1, 1), r, alpha or 0.03, 0)
	UI.gradient(plate, tone or T.panel, (tone or T.panel):Lerp(T.ink, 0.38), 72)
	UI.stroke(plate, edge or T.edge, if edge then 0.25 else 0.56, 1.2)
	return f, plate
end

function UI.hit(parent, x, y, w, h, fn, name, z)
	local b = UI.new("TextButton", parent, {
		Name = name or "Action",
		Text = "",
		AutoButtonColor = false,
		AutoLocalize = false,
		BackgroundTransparency = 1,
		Position = xy(x, y),
		Size = xy(w, h),
		Selectable = true,
		Active = true,
		ZIndex = z or 5,
	})
	b.Activated:Connect(function()
		if b.Active and b.Parent then fn() end
	end)
	return b
end

function UI.feedback(b, surface, x, y, edge, accent)
	local function hover(on)
		if not surface.Parent then return end
		UI.tween(surface, 0.12, { Position = xy(x, y + (if on then -3 else 0)) })
		if edge then
			UI.tween(edge, 0.14, {
				Transparency = if on then 0.08 else 0.55,
				Color = if on then accent or T.mint else T.edge,
			})
		end
	end
	b.MouseEnter:Connect(function()
		hover(true)
	end)
	b.MouseLeave:Connect(function()
		hover(false)
	end)
	b.SelectionGained:Connect(function()
		hover(true)
	end)
	b.SelectionLost:Connect(function()
		hover(false)
	end)
	b.MouseButton1Down:Connect(function()
		UI.tween(surface, 0.065, { Position = xy(x, y + 2) })
	end)
	b.MouseButton1Up:Connect(function()
		hover(false)
	end)
end

local styles = {
	primary = { T.foam, T.mint, T.ink, T.teal },
	gold = { T.gold, T.honey, T.ink, T.print[1] },
	soft = { T.card, T.panel, T.white, T.ink },
	glass = { T.deep, T.midnight, T.white, T.shadow },
	warn = { T.rose, T.rose:Lerp(T.print[3], 0.2), T.ink, T.print[3] },
	off = { T.panel, T.deep, T.faint, T.ink },
}

function UI.button(parent, title, x, y, w, h, style, fn, opts)
	opts = opts or {}
	local palette = styles[style] or styles.soft
	local radius = opts.radius or math.min(15, h * 0.33)
	local f = UI.frame(parent, x, y, w, h)
	f.Name = title
	UI.frame(f, 0, 3, w, h, palette[4], radius, 0.1)
	local surface = UI.frame(f, 0, 0, w, h)
	local plate = UI.frame(surface, 0, 0, w, h, Color3.new(1, 1, 1), radius)
	UI.gradient(plate, palette[1], palette[2], 80)
	local edge = UI.stroke(plate, T.white, if style == "primary" then 0.38 else 0.76)
	local color = opts.color or palette[3]
	local start = if opts.icon then (opts.iconSize or 22) + 20 else 0
	local tail = if opts.arrow then 35 else 0
	if opts.icon then
		local s = opts.iconSize or 22
		opts.icon(surface, 14, (h - s) / 2, s, color)
	end
	local label = UI.label(
		surface,
		title,
		start + (if opts.left then 8 else 0),
		0,
		w - start - tail,
		h,
		opts.size or 17,
		color,
		T.bold,
		if opts.left then Enum.TextXAlignment.Left else nil
	)
	if opts.arrow then
		UI.line(surface, w - 28, h / 2 - 5, w - 22, h / 2, color, 2.5)
		UI.line(surface, w - 22, h / 2, w - 28, h / 2 + 5, color, 2.5)
	end
	local b
	if fn and style ~= "off" then
		b = UI.hit(f, 0, -2, w, h + 6, fn, title)
		UI.feedback(b, surface, 0, 0, if style == "soft" or style == "glass" then edge else nil)
	end
	return f, label, b
end

function UI.pill(parent, text, x, y, w, h, color, size)
	local f = UI.frame(parent, x, y, w, h, color, h / 2, 0.87)
	UI.stroke(f, color, 0.63)
	local label = UI.label(f, text, 2, 0, w - 4, h, size or 14, color, T.bold)
	return f, label
end

function UI.scroll(parent, x, y, w, h, length, horizontal)
	return UI.new("ScrollingFrame", parent, {
		Name = "Scroll",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = xy(x, y),
		Size = xy(w, h),
		CanvasSize = if horizontal then xy(length, 0) else xy(0, length),
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = T.edge,
		ScrollBarImageTransparency = 0.18,
		ScrollingDirection = if horizontal then Enum.ScrollingDirection.X else Enum.ScrollingDirection.Y,
		Active = true,
		ClipsDescendants = true,
		ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
	})
end

return UI
