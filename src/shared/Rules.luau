-- Both the table preview and the authoritative server use these rules.
local Catalog = require(script.Parent.Catalog)
local Rules = {}

local function classify(tiles)
	local ranks, suits, seen = {}, {}, {}
	local nRanks, nSuits, low, high, sum = 0, 0, 10, 0, 0
	for _, tile in ipairs(tiles) do
		local s, r = tile.s, tile.r
		local key = s * 10 + r
		if seen[key] then return nil end
		seen[key] = true
		if not suits[s] then
			nSuits += 1
		end
		if not ranks[r] then
			nRanks += 1
		end
		suits[s] = true
		ranks[r] = (ranks[r] or 0) + 1
		low, high, sum = math.min(low, r), math.max(high, r), sum + r
	end
	local pattern, base
	if nSuits == 1 and high - low + 1 == #tiles then
		pattern, base = "line", 14 + 8 * (#tiles - 3)
	elseif nRanks == 1 then
		pattern, base = "star", if #tiles == 4 then 27 else 16
	elseif #tiles == 4 and nRanks == 2 and ranks[low] == 2 then
		pattern, base = "twin", 12
	else
		return nil
	end
	return {
		pattern = pattern,
		base = base,
		suits = suits,
		ranks = ranks,
		nSuits = nSuits,
		low = low,
		high = high,
		sum = sum,
	}
end

local function score(tiles, ctx, wild)
	local data = classify(tiles)
	if not data then return nil end
	local pattern = data.pattern
	local goal = Catalog.GOALS[ctx.goal]
	local hit = goal
		and (
			(goal.suit and data.suits[goal.suit])
			or (goal.rank and data.ranks[goal.rank])
			or (goal.minSize and #tiles >= goal.minSize)
			or (goal.total and data.sum >= goal.total)
			or (goal.low and data.low <= 3)
			or (goal.high and data.high >= 7)
			or (goal.pure and not wild)
		)
	local points = data.base
	local parts = { { name = Catalog.PATTERNS[pattern].name, value = points } }
	local function bonus(name, value)
		points += value
		table.insert(parts, { name = name, value = value })
	end
	if wild then bonus("만능", -2) end
	if hit then bonus("목표", Catalog.GOAL_POINTS) end
	local aug = ctx.aug or {}
	local function award(id, check, value)
		if aug[id] and check then bonus(Catalog.AUGMENTS[id].name, value) end
	end
	award("trail", pattern == "line", 7)
	award("nova", pattern == "star", 8)
	award("mirror", pattern == "twin", 6)
	award("zenith", #tiles >= 5, 13)
	award("eclipse", data.low == 1 or data.high == 9, 5)
	award("spectrum", data.nSuits >= 3, 6)
	award("pulse", ctx.previous and pattern ~= ctx.previous, 6)
	award("gravity", #tiles == 4, 5)
	award("focus", (ctx.used or 0) == 0, 4)
	award("compass", hit, 6)
	award("shift", (ctx.used or 0) > 0, 3)
	award("flare", true, 2)
	return { pattern = pattern, points = points, parts = parts, hit = hit == true, wild = wild }
end

-- Only ranks missing from a run, or present in a set, can complete it.
local function wildOptions(naturals)
	local options, ranks, suits = {}, {}, {}
	local low, high, suit = 10, 0, naturals[1].s
	local allSame = true
	for _, tile in ipairs(naturals) do
		if tile.s ~= suit then allSame = false end
		local r = tile.r
		low, high = math.min(low, r), math.max(high, r)
		ranks[r] = (ranks[r] or 0) + 1
		suits[r * 10 + tile.s] = true
	end
	if allSame and high - low <= #naturals then
		for r = math.max(1, high - #naturals), math.min(9, low + #naturals) do
			if not ranks[r] then table.insert(options, { s = suit, r = r }) end
		end
	end
	if low == high or (#naturals == 3 and (ranks[low] == 2 or ranks[high] == 2)) then
		local r = if ranks[low] == 2 and low ~= high then high else low
		for s = 1, 4 do
			if not suits[r * 10 + s] then table.insert(options, { s = s, r = r }) end
		end
	end
	return options
end

function Rules.evaluate(tiles, ctx)
	if #tiles < 3 then return nil, "타일을 3장 이상 선택하세요" end
	if #tiles > Catalog.MAX_PLAY then return nil, "한 번에 6장까지 낼 수 있어요" end
	local wild
	local seen = {}
	for i, t in ipairs(tiles) do
		if t.s == 0 then
			if wild then return nil, "만능 타일은 한 번에 한 장만 쓸 수 있어요" end
			wild = i
		else
			local face = t.s * 10 + t.r
			if seen[face] then return nil, "숫자와 문양이 똑같은 타일은 한 장만 쓸 수 있어요" end
			seen[face] = true
		end
	end
	if not wild then
		local result = score(tiles, ctx)
		if result then return result end
		if #tiles >= 5 then return nil, "5장부터는 같은 문양의 연속된 숫자만 낼 수 있어요" end
		local suit = tiles[1].s
		for _, t in ipairs(tiles) do
			if t.s ~= suit then return nil, "궤도, 성단 또는 쌍성을 완성하세요" end
		end
		return nil, "같은 문양은 숫자가 끊기지 않게 이으세요"
	end
	local copy = table.clone(tiles)
	table.remove(copy, wild)
	local best
	for _, choice in ipairs(wildOptions(copy)) do
		copy[#tiles] = choice
		local result = score(copy, ctx, choice)
		if result and (not best or result.points > best.points) then best = result end
	end
	if best then return best end
	return nil, "만능 타일로도 완성할 수 없는 조합이에요"
end

function Rules.ordered(tiles, result)
	local out = {}
	for _, t in ipairs(tiles) do
		if t.s == 0 and result and result.wild then
			table.insert(out, { id = t.id, s = result.wild.s, r = result.wild.r, wild = true })
		else
			table.insert(out, t)
		end
	end
	table.sort(out, function(a, b)
		if a.r == b.r then return a.s < b.s end
		return a.r < b.r
	end)
	return out
end

return Rules
