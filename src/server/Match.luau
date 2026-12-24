local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Lumen")
local Catalog = require(Shared.Catalog)
local Rules = require(Shared.Rules)
local Planner = require(Shared.Planner)
local Exchange = require(Shared.Exchange)

local Match = {}
Match.__index = Match

local function shuffle(values, rng)
	for i = #values, 2, -1 do
		local j = rng:NextInteger(1, i)
		values[i], values[j] = values[j], values[i]
	end
	return values
end

local function deck(rng)
	local cards = { 0, 0 }
	for _ = 1, 2 do
		for suit = 1, 4 do
			for rank = 1, 9 do
				table.insert(cards, suit * 10 + rank)
			end
		end
	end
	return shuffle(cards, rng)
end

local function draw(p)
	if #p.deck == 0 then p.deck = deck(p.rng) end
	local key = table.remove(p.deck)
	p.serial += 1
	table.insert(p.hand, { id = p.serial, s = math.floor(key / 10), r = key % 10 })
end

local function fill(p)
	local count = Catalog.HAND + (if p.aug.cache then 2 else 0)
	while #p.hand < count do
		draw(p)
	end
	if p.aug.prism then
		for _, t in ipairs(p.hand) do
			if t.s == 0 then return end
		end
		p.serial += 1
		p.hand[#p.hand] = { s = 0, r = 0, id = p.serial }
	end
end

local function recover(p, ids, cap)
	if type(ids) ~= "table" or #ids < 1 or #ids > cap then return nil end
	local byId, selected, seen = {}, {}, {}
	for _, t in ipairs(p.hand) do
		byId[t.id] = t
	end
	for i = 1, #ids do
		local id = ids[i]
		if type(id) ~= "number" or not byId[id] or seen[id] then return nil end
		seen[id] = true
		selected[i] = byId[id]
	end
	return selected
end

local function discard(p, cards)
	local remove = {}
	for _, t in ipairs(cards) do
		remove[t.id] = true
	end
	for i = #p.hand, 1, -1 do
		if remove[p.hand[i].id] then table.remove(p.hand, i) end
	end
end

local function context(self, p)
	return { goal = self.goals[self.round], aug = p.aug, used = p.used, previous = p.previous }
end

function Match.new(members, solo, difficulty, serial)
	local rng = Random.new()
	local self = setmetatable({
		serial = serial,
		solo = solo,
		difficulty = difficulty,
		round = 1,
		stage = 0,
		rng = rng,
		players = {},
		lookup = {},
		goals = {},
		offers = {},
		history = {},
	}, Match)
	local seed = rng:NextInteger(1, 1000000000)
	for _, member in ipairs(members) do
		local p = {
			uid = member.uid,
			name = member.name,
			bot = member.bot,
			hand = {},
			deck = {},
			serial = 0,
			score = 0,
			used = 0,
			rng = Random.new(seed),
			aug = {},
			picks = {},
			goals = 0,
			peak = 0,
			ready = false,
			wins = 0,
		}
		fill(p)
		table.insert(self.players, p)
		self.lookup[p.uid] = p
	end
	for i = 1, #Catalog.GOALS do
		table.insert(self.goals, i)
	end
	shuffle(self.goals, rng)
	for _, pool in ipairs(Catalog.POOLS) do
		local choices = shuffle(table.clone(pool), rng)
		for i = 1, 3 do
			self.offers[i] = self.offers[i] or {}
			table.insert(self.offers[i], choices[i])
		end
	end
	self:beginRound()
	return self
end

function Match:change(phase, seconds)
	self.phase = phase
	self.stage += 1
	local now = workspace:GetServerTimeNow()
	self.deadline = if self.solo then 0 else now + seconds
	for _, p in ipairs(self.players) do
		p.ready = false
		p.thinkAt = now + self.rng:NextNumber(1.2, if phase == "draft" then 2.8 else 4.6)
	end
end

function Match:beginRound()
	local index = Catalog.DRAFT_AT[self.round]
	for _, p in ipairs(self.players) do
		p.used, p.play = 0, nil
		fill(p)
	end
	if index then
		self:change("draft", Catalog.DRAFT_SECONDS)
	else
		self:change("play", Catalog.TURN_SECONDS)
	end
end

function Match:pick(p, key)
	local pool = self.offers[Catalog.DRAFT_AT[self.round]]
	if not table.find(pool, key) then return "이번 증강 목록에서 선택해 주세요" end
	p.aug[key] = true
	table.insert(p.picks, key)
	if key == "flare" then
		p.score += 10
	end
	fill(p)
	p.ready = true
end

function Match:exchange(p, ids)
	local cards = recover(p, ids, 3)
	if not cards then return "교환할 타일을 1~3장 선택하세요" end
	if p.used >= (if p.aug.shift then 2 else 1) then return "이번 라운드의 교환 기회를 모두 썼어요" end
	discard(p, cards)
	p.used += 1
	for _ = 1, #cards do
		draw(p)
	end
end

function Match:copyTile(p, choice)
	if type(choice) ~= "table" then return "교환할 타일을 선택하세요" end
	if p.used >= (if p.aug.shift then 2 else 1) then return "교환 기회가 없어요" end
	local cards = recover(p, { choice.id }, 1)
	local source = Exchange.lookup(self.history[self.round - 1], p.uid, choice.owner, choice.index)
	if not cards or not source then return "직전 라운드에서 공개된 타일을 선택하세요" end
	discard(p, cards)
	p.used += 1
	p.serial += 1
	table.insert(p.hand, { id = p.serial, r = source.r, s = source.s })
end

function Match:lock(p, tiles, result, auto)
	p.play = {
		tiles = Rules.ordered(tiles, result),
		points = if result then result.points else 0,
		pattern = result and result.pattern,
		parts = if result then result.parts else {},
		hit = result and result.hit or false,
		auto = auto or false,
	}
	p.ready = true
end

function Match:action(uid, stage, action, value)
	local p = self.lookup[uid]
	if stage ~= self.stage or not p or p.bot or p.ready then return "이미 다음 단계로 넘어갔어요" end
	if self.phase == "draft" and action == "pick" and type(value) == "string" then
		return self:pick(p, value)
	elseif self.phase == "play" then
		if action == "exchange" then return self:exchange(p, value) end
		if action == "copy" then return self:copyTile(p, value) end
		if action == "pass" then
			self:lock(p, {}, nil, false)
			return
		end
		if action == "submit" then
			local tiles = recover(p, value, Catalog.MAX_PLAY)
			if not tiles then return "내 손패에서 다시 선택해 주세요" end
			local result, reason = Rules.evaluate(tiles, context(self, p))
			if not result then return reason end
			self:lock(p, tiles, result, false)
			return
		end
	elseif self.phase == "reveal" and action == "next" then
		p.ready = true
		return
	end
	return "지금은 할 수 없는 동작이에요"
end

function Match:auto(p)
	if self.phase == "draft" then
		local options = self.offers[Catalog.DRAFT_AT[self.round]]
		local index = self.rng:NextInteger(1, #options)
		if p.bot and self.difficulty == 3 and self.round == 1 then
			index = if options[3] == "prism" or options[3] == "cache" then 3 else 1
		end
		self:pick(p, options[index])
	elseif self.phase == "play" then
		local moves = Planner.moves(p.hand, context(self, p))
		local level = self.difficulty
		while p.used < (if p.aug.shift then 2 else 1) do
			if
				moves[1]
				and (
					not p.bot
					or level == 1
					or p.aug.focus
					or moves[1].result.points >= (if level == 3 then 35 else 20)
				)
			then
				break
			end
			if p.bot and level == 3 then
				local copy = Exchange.bestCopy(self.history[self.round - 1], p, context(self, p))
				if copy and (not moves[1] or copy.points > moves[1].result.points) then
					if self:copyTile(p, copy) then break end
					moves = Planner.moves(p.hand, context(self, p))
					continue
				end
			end
			local ids = Planner.discards(p.hand, moves[1], 3)
			if self:exchange(p, ids) then break end
			moves = Planner.moves(p.hand, context(self, p))
		end
		local index = 1
		if p.bot and #moves > 1 then
			if level == 1 then
				index = self.rng:NextInteger(1, #moves)
			elseif level == 2 then
				index = self.rng:NextInteger(1, math.min(#moves, 3))
			end
		end
		local move = moves[index]
		self:lock(p, if move then move.tiles else {}, move and move.result, not p.bot)
	end
end

function Match:reveal()
	local results = {}
	local top = 0
	for _, p in ipairs(self.players) do
		local play = p.play
		p.score += play.points
		p.previous = play.pattern
		p.peak = math.max(p.peak, play.points)
		if play.hit then
			p.goals += 1
		end
		top = math.max(top, play.points)
		discard(p, play.tiles)
		play.uid, play.total = p.uid, p.score
		table.insert(results, play)
	end
	for _, p in ipairs(self.players) do
		if p.play.points == top and top > 0 then
			p.wins += 1
		end
	end
	table.insert(self.history, { goal = self.goals[self.round], results = results })
	self:change("reveal", Catalog.REVEAL_SECONDS)
end

-- Advance only on the server. A disconnected seat is run by the computer.
function Match:tick()
	if self.phase == "finish" then return false end
	local now = workspace:GetServerTimeNow()
	local timeout = self.deadline > 0 and now >= self.deadline
	local changed, all = false, true
	for _, p in ipairs(self.players) do
		if self.phase == "reveal" and p.bot then p.ready = true end
		if not p.ready and self.phase ~= "reveal" and (timeout or (p.bot and now >= p.thinkAt)) then
			self:auto(p)
			changed = true
		end
		if not p.ready then all = false end
	end
	if all or timeout then
		if self.phase == "draft" then
			self:change("play", Catalog.TURN_SECONDS)
		elseif self.phase == "play" then
			self:reveal()
		elseif self.round == Catalog.ROUNDS then
			self:change("finish", 0)
			self.deadline = 0
		else
			self.round += 1
			self:beginRound()
		end
		return true
	end
	return changed
end

function Match:view(uid)
	local me = self.lookup[uid]
	local seats = {}
	for _, p in ipairs(self.players) do
		local picks = table.clone(p.picks)
		local score = p.score
		if self.phase == "draft" and p.uid ~= uid and p.ready then
			if table.remove(picks) == "flare" then
				score -= 10
			end
		end
		table.insert(seats, {
			uid = p.uid,
			name = p.name,
			bot = p.bot,
			score = score,
			ready = p.ready,
			picks = picks,
			goals = p.goals,
			peak = p.peak,
			wins = p.wins,
		})
	end
	return {
		serial = self.serial,
		phase = self.phase,
		stage = self.stage,
		round = self.round,
		difficulty = self.difficulty,
		deadline = self.deadline,
		solo = self.solo,
		seats = seats,
		hand = me.hand,
		ready = me.ready,
		ctx = context(self, me),
		locked = if self.phase == "play" then me.play else nil,
		offers = self.offers[Catalog.DRAFT_AT[self.round]],
		history = self.history,
	}
end

return Match
