local Players = game:GetService("Players")
local T = require(script.Parent.Theme)
local U = require(script.Parent.UI)
local Icon = require(script.Parent.Icons)
local Catalog = require(game:GetService("ReplicatedStorage").Lumen.Catalog)
local Common = {}
local portraits, pending = {}, {}
local colors = { T.mint, T.gold, T.lilac, T.rose }

function Common.avatar(parent, member, x, y, size, index)
	local c = colors[index or 1] or T.blue
	local f = U.frame(parent, x, y, size, size, T.midnight, size / 2)
	U.stroke(f, c, 0.25, 1.6)
	Icon.draw(f, if member.bot then "bot" else "user", size * 0.21, size * 0.21, size * 0.58, c)
	if member.bot or member.uid <= 0 then return f end
	local image = U.new("ImageLabel", f, {
		Name = "Avatar",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = T.panel,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = "",
		Visible = false,
	})
	U.corner(image, size / 2)
	local uid = member.uid
	local function apply(url)
		if not image.Parent or not url then return end
		image.Image = url
		image.BackgroundTransparency = 0
		image.Visible = true
	end
	if portraits[uid] then
		apply(portraits[uid])
	elseif pending[uid] then
		table.insert(pending[uid], apply)
	else
		pending[uid] = { apply }
		task.spawn(function()
			local ok, url = pcall(function()
				return Players:GetUserThumbnailAsync(uid, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
			end)
			if ok then portraits[uid] = url end
			for _, callback in ipairs(pending[uid]) do
				callback(portraits[uid])
			end
			pending[uid] = nil
		end)
	end
	return f
end

function Common.getMember(m, uid)
	for i, v in ipairs(m.seats) do
		if v.uid == uid then return v, i end
	end
end

function Common.ranked(m)
	local sorted = table.clone(m.seats)
	table.sort(sorted, function(a, b)
		if a.score == b.score then return a.uid > b.uid end
		return a.score > b.score
	end)
	return sorted
end

function Common.caption(parent, text, x, y, width, color)
	U.diamond(parent, x + 5, y + 11, 7, color or T.mint)
	return U.left(parent, text, x + 18, y, width - 18, 22, 14, color or T.mint, T.bold)
end

function Common.brand(parent, x, y, w, h)
	local f = U.fit(parent, x, y, w, h, 452, 127)
	Icon.draw(f, "diamond", 0, 3, 36, T.gold)
	U.left(f, "별빛 조합전", 48, 3, 282, 34, 22, T.gold, T.bold)
	U.line(f, 198, 20, 430, 20, T.gold, 1, 0.45)
	U.diamond(f, 432, 20, 6, T.gold)
	local label = U.left(f, "LUMEN", 0, 29, 452, 104, 98, T.white, T.display)
	U.gradient(label, T.white, T.foam, 76)
	return f
end

function Common.timer(a, parent, x, y, w, h, inDialog)
	local m = a.data.match
	local f = U.frame(parent, x, y, w, h, T.ink, 12, 0.36)
	local label = U.label(f, "", 0, -2, w, h, math.min(21, h * 0.56), T.white, T.bold)
	local bar = U.frame(f, 6, h - 5, w - 12, 3, T.mint, 2)
	local function update()
		if m.deadline == 0 then
			label.Text = "자유"
			label.TextColor3 = T.mint
			bar.Visible = false
			return
		end
		local remain = math.max(0, m.deadline - workspace:GetServerTimeNow())
		local seconds = math.ceil(remain)
		label.Text = string.format("%02d초", seconds)
		local duration = if m.phase == "draft"
			then Catalog.DRAFT_SECONDS
			elseif m.phase == "reveal" then Catalog.REVEAL_SECONDS
			else Catalog.TURN_SECONDS
		local c = if seconds <= 7 and m.phase ~= "reveal" then T.rose else T.mint
		label.TextColor3, bar.BackgroundColor3 = c, c
		bar.Size = UDim2.fromOffset(math.max(0, (w - 12) * math.clamp(remain / duration, 0, 1)), 3)
	end
	update()
	if inDialog then
		a.popupClock = update
	else
		a.clockUpdate = update
	end
	return f
end

function Common.header(a, title, back, right, hint)
	local w = a.w
	local d = if a.short then 42 else 49
	local y = if a.short then 6 else 13
	local p = a.page
	Icon.button(p, "back", 12, y, d, back, T.white, "돌아가기")
	U.left(
		p,
		title,
		d + 27,
		y,
		if a.tall then w - 196 else 370,
		d,
		if a.short or a.tall then 24 else 31,
		T.white,
		T.heavy
	)
	if hint and not a.tall and not a.short then U.label(p, hint, w * 0.33, y, w * 0.34, d, 17, T.muted, T.font) end
	for i, key in ipairs(right or {}) do
		Icon.button(p, key, w - 12 - i * (d + 10) + 10, y, d, function()
			a:open(key)
		end)
	end
end

function Common.goal(parent, goalId, x, y, w, h, hit)
	local goal = Catalog.GOALS[goalId]
	local color = if hit then T.mint else T.gold
	local f = U.frame(parent, x, y, w, h, color, 13, 0.91)
	U.stroke(f, color, 0.64)
	local s = math.min(26, h * 0.59)
	Icon.draw(f, if hit then "check" else goal.suit or "target", 12, (h - s) / 2, s, color)
	U.left(f, goal.text, s + 21, 0, w - s - 79, h, if w < 294 then 14 else 16, T.white, T.bold)
	U.right(f, "+" .. Catalog.GOAL_POINTS, w - 54, 0, 40, h, 19, color, T.heavy)
	return f
end

function Common.details(result)
	local parts = {}
	for _, item in ipairs(result.parts) do
		table.insert(parts, item.name .. (if item.value > 0 then " +" else " ") .. item.value)
	end
	return table.concat(parts, "    ")
end

function Common.medal(parent, key, x, y, d, color)
	local ring = U.frame(parent, x, y, d, d, T.ink, d / 2, 0.24)
	U.stroke(ring, color, 0.48, 1.4)
	U.ring(ring, d / 2, d / 2, d * 0.86, color, 0.74, 1)
	U.halo(ring, d / 2, d / 2, d * 0.95, color, 0.85)
	Icon.draw(ring, key, d * 0.24, d * 0.24, d * 0.52, color)
	return ring
end

function Common.draftColor(key)
	for i, pool in ipairs(Catalog.POOLS) do
		if table.find(pool, key) then
			return ({ T.gold, T.mint, T.lilac })[i], ({ "조합 강화", "득점 강화", "특수 능력" })[i]
		end
	end
	return T.blue, "증강"
end

function Common.tag(parent, key, x, y, w, h, brief)
	local data = Catalog.AUGMENTS[key]
	local c = Common.draftColor(key)
	local f = U.frame(parent, x, y, w, h, c, 11, 0.89)
	U.stroke(f, c, 0.65)
	local d = math.min(25, h * 0.64)
	Icon.draw(f, data.icon, 9, (h - d) / 2, d, c)
	U.left(f, if brief then data.short else data.name, d + 16, 0, w - d - 22, h, if w < 172 then 14 else 16, c, T.bold)
	return f
end

return Common
