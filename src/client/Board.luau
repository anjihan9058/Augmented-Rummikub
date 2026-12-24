local Shared = game:GetService("ReplicatedStorage").Lumen
local Catalog = require(Shared.Catalog)
local Rules = require(Shared.Rules)
local Planner = require(Shared.Planner)
local Exchange = require(Shared.Exchange)
local U = require(script.Parent.UI)
local T = require(script.Parent.Theme)
local I = require(script.Parent.Icons)
local C = require(script.Parent.Common)
local Tile = require(script.Parent.Tile)
local Training = require(script.Parent.Training)
local Effects = require(script.Parent.Effects)
local Board = {}
local xy = UDim2.fromOffset
local sorts = { "문양순", "숫자순", "뽑은 순" }

local function sortedHand(hand, mode)
	local cards = table.clone(hand)
	table.sort(cards, function(l, r)
		if mode == 3 then return l.id < r.id end
		if l.s == 0 and r.s ~= 0 then return false end
		if l.s ~= 0 and r.s == 0 then return true end
		if mode == 1 then
			if l.s ~= r.s then return l.s < r.s end
			if l.r ~= r.r then return l.r < r.r end
		else
			if l.r ~= r.r then return l.r < r.r end
			if l.s ~= r.s then return l.s < r.s end
		end
		return l.id < r.id
	end)
	return cards
end

local function ranking(a, parent, x, y, w, h)
	local m = a.data.match
	local players = C.ranked(m)
	local tall, short = a.tall, a.short
	if tall then
		local gap = 6
		local rw = (w - (#players - 1) * gap) / #players
		for i, p in ipairs(players) do
			local me = p.uid == a.uid
			local f = U.frame(parent, x + (i - 1) * (rw + gap), y, rw, h, if me then T.card else T.deep, 13, 0.08)
			U.stroke(f, if me then T.mint else T.line, if me then 0.28 else 0.5)
			local pad = if rw >= 180 then 58 else 5
			if rw >= 180 then C.avatar(f, p, 10, h / 2 - 19, 38, i) end
			U.left(
				f,
				p.name,
				pad,
				4,
				rw - pad - 7,
				23,
				if rw >= 120 then 15 else 13,
				if me then T.mint else T.muted,
				T.bold
			)
			U.left(
				f,
				tostring(p.score) .. "점",
				pad,
				26,
				rw - pad - 22,
				28,
				if rw >= 120 then 20 else 17,
				T.white,
				T.heavy
			)
			if p.ready then I.draw(f, "check", rw - 25, 31, 18, T.mint) end
		end
		return
	end
	local f = U.panel(parent, x, y, w, h, if short then 16 else 22, T.deep)
	local pad = if short then 10 else 18
	local top = if short then 34 else 62
	C.caption(
		f,
		if a.training then "내 기록" else "현재 순위",
		pad,
		if short then 7 else 19,
		w - 2 * pad,
		T.mint
	)
	local step = math.min(if short then 54 else 87, (h - top - 8) / #players)
	local d = math.min(if short then 31 else 43, step - 9)
	for i, p in ipairs(players) do
		local me = p.uid == a.uid
		local row = U.frame(
			f,
			pad - 3,
			top + (i - 1) * step,
			w - pad * 2 + 6,
			step - 4,
			if me then T.mint else T.panel,
			10,
			if me then 0.9 else 0.62
		)
		local rw = w - pad * 2 + 6
		C.avatar(row, p, 7, (step - 4 - d) / 2, d, i)
		local left = d + 16
		local sh = step - 4
		if short and sh < 43 then
			U.left(row, p.name, left, 0, rw - left - 51, sh, 13, if me then T.mint else T.muted, T.bold)
			U.right(row, tostring(p.score), rw - 48, 0, 41, sh, 16, T.white, T.heavy)
		else
			U.left(
				row,
				p.name,
				left,
				sh / 2 - (if short then 22 else 27),
				rw - left - 8,
				if short then 20 else 25,
				if short then 13 else 16,
				if me then T.mint else T.muted,
				T.bold
			)
			U.left(
				row,
				p.score .. "점",
				left,
				sh / 2 - 3,
				rw - left - 9,
				if short then 22 else 30,
				if short then 16 else 22,
				T.white,
				T.heavy
			)
		end
		if p.ready then
			local mark = U.dot(row, 8 + d * 0.84, sh / 2 + d * 0.35, if short then 14 else 19, T.mint)
			I.draw(mark, "check", 2, 2, if short then 10 else 15, T.ink)
		end
	end
	if not short and #players <= 3 then
		U.left(
			f,
			if m.solo then "시간 제한 없음" else "모두 내면 결과 공개",
			pad,
			h - 53,
			w - pad * 2,
			32,
			15,
			T.faint,
			T.font,
			true
		)
	end
end

local function perks(a, parent, x, y, w, h)
	local m = a.data.match
	local mine = C.getMember(m, a.uid)
	local compact = a.short
	local f = U.panel(parent, x, y, w, h, if compact then 16 else 22, T.deep)
	local pad = if compact then 10 else 17
	local top = if compact then 34 else 62
	C.caption(f, "내 증강", pad, if compact then 7 else 19, w - 2 * pad, T.gold)
	I.draw(f, "info", w - pad - 20, if compact then 8 else 19, 19, T.muted)
	local step = (h - top - pad) / 3
	for i = 1, 3 do
		local key = mine.picks[i]
		local data = Catalog.AUGMENTS[key]
		local color = if key then C.draftColor(key) else T.faint
		local sh = step - (if compact then 5 else 10)
		local rw = w - pad * 2
		local row =
			U.frame(f, pad, top + (i - 1) * step, rw, sh, if key then color else T.ink, 12, if key then 0.88 else 0.54)
		local d = if compact then 25 else 33
		local left = d + (if compact then 15 else 26)
		I.draw(row, if key then data.icon else "lock", if compact then 7 else 13, (sh - d) / 2, d, color)
		if key then
			U.left(
				row,
				data.name,
				left,
				sh / 2 - (if compact then 19 else 27),
				rw - left - 7,
				if compact then 20 else 26,
				if compact then 14 else 18,
				color,
				T.bold
			)
			U.left(
				row,
				data.short,
				left,
				sh / 2 - 1,
				rw - left - 4,
				if compact then 20 else 28,
				if compact then 12 else 14,
				T.white,
				T.font
			)
		else
			local text = if a.training then "연습 중" else ({ "1라운드", "4라운드", "7라운드" })[i]
			U.left(row, text, left, 0, rw - left - 4, sh, if compact then 14 else 16, T.faint, T.font)
		end
	end
	U.hit(f, 0, 0, w, h, function()
		a:open("augments")
	end, "증강 상세")
end

local function layout(a)
	local p, w, h = a.page, a.w, a.h
	local m = a.data.match
	local tall, short = a.tall, a.short
	local pad = if tall then 12 elseif short then 10 else 27
	local d = if tall then 43 elseif short then 42 else 50
	local y = if tall or short then 6 else 14
	local right = w - pad
	local function back()
		if a.training then
			a:homeFromTraining()
		else
			a:open("exit")
		end
	end
	I.button(p, "back", pad, y, d, back, T.white, "나가기")
	local roundTitle = if a.training
		then "연습 " .. m.round .. "/" .. m.total
		elseif tall or short then "R " .. m.round .. " / " .. Catalog.ROUNDS
		else "라운드   " .. m.round .. " / " .. Catalog.ROUNDS
	U.left(
		p,
		roundTitle,
		pad + d + 13,
		y,
		if tall then 100 elseif short then 132 else 181,
		d,
		if tall then 17 elseif short then 19 else 23,
		T.white,
		T.heavy
	)
	for i, key in ipairs({ "settings", "guide", "history" }) do
		if a.training and key == "history" then continue end
		I.button(p, key, right - (d + 9) * i + 9, y, d, function()
			a:open(key)
		end)
	end
	if not a.training then
		C.timer(a, p, right - (d + 9) * 3 - (if tall then 68 else 93), y, if tall then 66 else 84, d)
	end
	local fx, fy, fw, fh
	local bodyW = w - 2 * pad
	local rackH = if tall then math.min(h * 0.46, 385) elseif short then 166 else 244
	local rackY = h - rackH - (if short then 9 else 15)
	local goalFrame
	local scoreLayer = U.frame(p, 0, 0, w, h)
	local function showRanking(x, ry, rw, rh)
		a.refreshSeats = function()
			scoreLayer:ClearAllChildren()
			ranking(a, scoreLayer, x, ry, rw, rh)
		end
		a.refreshSeats()
	end
	local function makeGoal(x, gY, gw, gh)
		goalFrame = U.frame(p, x, gY, gw, gh)
	end
	if tall then
		showRanking(pad, 60, bodyW, 59)
		makeGoal(pad, 130, bodyW - 55, 43)
		I.button(p, "diamond", right - 43, 130, 43, function()
			a:open("augments")
		end, T.gold, "내 증강")
		fx, fy, fw, fh = pad, 185, bodyW, rackY - 198
	else
		local gap = if short then 11 else 18
		local sw = if short then math.floor(w * 0.187) else math.floor(w * 0.192)
		local top = if short then 58 else 88
		local fullH = rackY - top - gap
		showRanking(pad, top, sw, fullH)
		perks(a, p, w - pad - sw, top, sw, fullH)
		fx, fy, fw, fh = pad + sw + gap, top, w - (pad + sw + gap) * 2, fullH
		if short then
			makeGoal(189, 7, math.min(319, w - 478), 41)
		else
			local n = if a.training then m.total else Catalog.ROUNDS
			for i = 1, n do
				local accent = if i <= m.round then T.mint else T.line
				U.frame(p, pad + d + 204 + (i - 1) * 21, y + d / 2 - 3, 15, 6, accent, 3)
				if not a.training and Catalog.DRAFT_AT[i] then
					U.diamond(p, pad + d + 211 + (i - 1) * 21, y + d / 2 - 13, 6, T.gold)
				end
			end
			makeGoal(w / 2 - 162, y, 324, 48)
		end
	end
	local skin = T.skins[U.skin]
	local field = U.panel(p, fx, fy, fw, fh, if short or tall then 20 else 29, skin.felt, T.line)
	local inner = U.frame(field, 7, 7, fw - 14, fh - 14, nil, if tall or short then 15 else 23)
	U.stroke(inner, skin.glow, 0.72, 1.1)
	local orbit = math.min(fh * 0.84, fw * 0.58)
	U.ring(field, fw / 2, fh / 2, orbit, skin.glow, 0.83)
	U.ring(field, fw / 2, fh / 2, orbit * 0.88, skin.glow, 0.88)
	U.halo(field, fw / 2, fh / 2, orbit, skin.glow, 0.42)
	for i = 1, 6 do
		local angle = i * math.pi / 3
		U.diamond(field, fw / 2 + math.cos(angle) * orbit / 2, fh / 2 + math.sin(angle) * orbit / 2, 6, skin.glow, 0.58)
	end
	local rack = U.panel(p, pad, rackY, bodyW, rackH, if tall or short then 20 else 26, T.deep)
	return {
		goal = goalFrame,
		center = U.frame(field, 0, 0, fw, fh),
		fw = fw,
		fh = fh,
		rack = rack,
		rw = bodyW,
		rh = rackH,
		control = U.frame(rack, 0, 0, bodyW, rackH, nil, nil, nil, 3),
	}
end

local function goal(a, ui, hit)
	local m = a.data.match
	local f = ui.goal
	f:ClearAllChildren()
	local w, h = f.Size.X.Offset, f.Size.Y.Offset
	if a.training then
		U.pill(f, m.lesson.title .. " 연습   •   " .. m.round .. " / " .. m.total, 0, 0, w, h, T.mint, 16)
	else
		C.goal(f, m.ctx.goal, 0, 0, w, h, hit)
	end
end

local function arrange(s, tiles, result, reason)
	local a, ui = s.a, s.ui
	local m = a.data.match
	local f, w, h = ui.center, ui.fw, ui.fh
	local compact = a.short or a.tall
	f:ClearAllChildren()
	local waiting = m.ready
	if waiting and m.locked then
		tiles = m.locked.tiles
		result = if m.locked.pattern then m.locked else nil
	end
	local count = #tiles
	local ordered = if waiting then tiles else Rules.ordered(tiles, result)
	local top = if compact then 9 else 27
	local titleH = if compact then 35 else 53
	local caption, accent = "타일을 선택하세요", T.muted
	if result then
		caption = Catalog.PATTERNS[result.pattern].name .. "     +" .. result.points .. "점"
		accent = T.mint
	elseif waiting then
		caption = "패스"
	elseif count > 0 then
		caption = count .. "장 선택"
		accent = if count < 3 then T.blue else T.gold
	end
	if a.training and not Training.correct(m, tiles, result) then
		caption = m.lesson.task
		accent = T.gold
	end
	local size = if a.training then (if compact then 17 else 24) elseif compact then 22 else 32
	U.label(f, caption, 9, top, w - 18, titleH, size, accent, T.heavy)
	if result and not a.training then
		local icon = if compact then 20 else 25
		I.draw(f, "info", w - (if compact then 40 else 59), top + (titleH - icon) / 2, icon, T.mint)
		U.hit(f, 11, top, w - 22, titleH, function()
			a:breakdown(result, ordered)
		end, "점수 자세히 보기")
	end
	local botH = if compact then 51 else 87
	local zone = h - botH - top - titleH
	local gap = if a.tall then 6 elseif compact then 8 else 12
	local tw =
		math.min((w - (if compact then 32 else 72) - gap * 5) / 6, zone / Tile.RATIO, if compact then 75 else 103)
	local rowY = top + titleH + (zone - tw * Tile.RATIO) / 2
	local x0 = (w - tw * 6 - gap * 5) / 2
	for i = 1, 6 do
		Tile.slot(f, x0 + (i - 1) * (tw + gap), rowY, tw)
	end
	local start = math.ceil((6 - count) / 2)
	for i, t in ipairs(ordered) do
		local x = x0 + (start + i - 1) * (tw + gap)
		local card = Tile.draw(f, t, x, rowY, tw)
		if t.id == s.lastId then Effects.toss(a, s.cards[t.id].root, card, s.byId[t.id]) end
		if not waiting then
			local b = U.hit(f, x, rowY, tw, tw * Tile.RATIO, function()
				s:toggle(t.id)
			end, "선택 해제")
			a:dragSource(b, t, true, function()
				s:toggle(t.id, true)
			end)
		end
	end
	local info, detailColor
	if waiting then
		info, detailColor = "제출 완료   •   다른 플레이어를 기다리는 중", T.mint
	elseif result then
		info, detailColor = C.details(result), T.white
	elseif a.training then
		info, detailColor =
			if a.settings.hints
				then "금빛 별이 있는 타일을 찾아 누르세요"
				else "손패를 눌러 선택하고 한 번 더 눌러 빼세요",
			T.muted
	elseif count == 0 then
		info, detailColor = "궤도  ·  성단  ·  쌍성      /      3~6장", T.muted
	elseif
		count == 1
		and m.ctx.used < (if m.ctx.aug.shift then 2 else 1)
		and #Exchange.sources(m.history[m.round - 1], a.uid) > 0
	then
		info, detailColor = "교환을 누르면 상대가 낸 타일을 가져올 수 있어요", T.blue
	elseif s.extensions and #s.extensions > 0 then
		info, detailColor = "금빛 별이 있는 타일로 이어 보세요", T.gold
	elseif count >= 3 then
		info, detailColor = reason, T.gold
	elseif s.extensions and #s.extensions == 0 then
		info, detailColor = "이 선택으로는 조합이 없어요. 타일을 빼거나 바꿔 보세요", T.gold
	elseif count < 3 and m.ctx.used < (if m.ctx.aug.shift then 2 else 1) then
		info, detailColor = "더 고르면 조합을 만들고, 1~3장은 교환할 수 있어요", T.muted
	elseif count < 3 then
		info, detailColor = "조합하려면 " .. (3 - count) .. "장 더 선택하세요", T.muted
	else
		info, detailColor = reason, T.gold
	end
	U.label(
		f,
		info,
		13,
		h - botH + 2,
		w - 26,
		botH - (if compact then 8 else 21),
		if compact then 14 else 17,
		detailColor,
		T.bold,
		nil,
		true
	)
	goal(a, ui, result and result.hit)
end

local function buttons(s, tiles, result)
	local a, ui = s.a, s.ui
	local m = a.data.match
	local tall, short = a.tall, a.short
	local compact = tall or short
	local f, w, h = ui.control, ui.rw, ui.rh
	f:ClearAllChildren()
	local gap = if compact then 9 else 13
	local pad = if compact then 12 else 21
	local bh = if tall then 51 elseif short then 45 else 59
	local y = h - bh - (if short then 12 else 18)
	if m.ready then
		U.pill(f, "제출 완료", w / 2 - 102, y, 204, bh, T.mint, 18)
		return
	end
	local hintEnabled = a.settings.hints
	local actions = {
		{
			sorts[a.sort],
			"sort",
			function()
				s:sort()
			end,
			true,
		},
		{
			if s.hintIndex > 0 then "다른 추천" else "추천",
			"star",
			function()
				s:hint()
			end,
			hintEnabled,
		},
		{
			"해제",
			"close",
			function()
				s:clear()
			end,
			#tiles > 0,
		},
	}
	local firstW = if tall then w - 2 * pad else (w - 2 * pad) * 0.465
	local bw = (firstW - gap * 2) / 3
	local top = if tall then y - bh - gap - 4 else y
	for i, action in ipairs(actions) do
		local opts = { size = if compact then 15 else 17 }
		if bw > 117 or action[1] ~= "다른 추천" and bw > 100 then
			opts.icon = I.paint(action[2])
			opts.iconSize = 18
		end
		U.button(
			f,
			action[1],
			pad + (i - 1) * (bw + gap),
			top,
			bw,
			bh,
			if action[4] then "soft" else "off",
			action[3],
			opts
		)
	end
	local area = if tall then w - 2 * pad else w - firstW - 2 * pad - gap * 1.6
	local x0 = w - pad - area
	local left = (if m.ctx.aug.shift then 2 else 1) - m.ctx.used
	local canExchange = #tiles >= 1 and #tiles <= 3 and left > 0
	local submitName = if a.training
		then (if m.round == m.total then "연습 완료" else "다음 연습")
		elseif result then "제출  +" .. result.points
		else "조합 제출"
	local usable = if a.training then Training.correct(m, tiles, result) else result ~= nil
	local btnX = x0
	if not a.training then
		local exw = area * 0.30
		local skipW = area * 0.218
		U.button(f, "교환 " .. left .. "회", x0, y, exw, bh, if canExchange then "soft" else "off", function()
			s:exchange()
		end, { size = if compact then 15 else 17, icon = if exw > 146 then I.paint("swap") else nil })
		U.button(f, "패스", x0 + exw + gap, y, skipW, bh, "glass", function()
			a:open("pass")
		end, { size = if compact then 15 else 17 })
		btnX = x0 + exw + skipW + gap * 2
	end
	U.button(f, submitName, btnX, y, w - pad - btnX, bh, if usable then "primary" else "off", function()
		s:submit()
	end, { size = if compact then 17 else 21, arrow = not compact })
end

local Selection = {}
Selection.__index = Selection

function Selection:tiles()
	local tiles = {}
	for _, id in ipairs(self.a.selection) do
		local tile = self.byId[id]
		if tile then table.insert(tiles, tile) end
	end
	return tiles
end

function Selection:update()
	local a = self.a
	local m = a.data.match
	local tiles = self:tiles()
	local result, reason = Rules.evaluate(tiles, m.ctx)
	local eligible = {}
	self.extensions = nil
	if a.settings.hints and not m.ready and not a.training and #tiles > 0 and #tiles < Catalog.MAX_PLAY then
		self.moves = self.moves or Planner.moves(m.hand, m.ctx)
		self.extensions, eligible = Planner.extensions(self.moves, tiles)
	end
	for id, entry in pairs(self.cards) do
		local chosen = table.find(a.selection, id) ~= nil
		local tile = self.byId[id]
		local candidate = if a.training then (id <= 3 or m.round == 3 and id == 4) else eligible[tile.s * 10 + tile.r]
		entry.cue.Visible = not chosen and candidate == true and a.settings.hints
		entry.mark.Visible = chosen
		entry.outline.Visible = chosen
		entry.root.ZIndex = if chosen then 2 else 1
		if chosen ~= entry.chosen then
			U.tween(
				entry.root,
				0.15,
				{ Position = xy(entry.x, entry.y - (if chosen then entry.lift else 0)) },
				Enum.EasingStyle.Quart
			)
			entry.chosen = chosen
		end
	end
	arrange(self, tiles, result, reason)
	buttons(self, tiles, result)
	self.lastId = nil
end

function Selection:toggle(id, force)
	local a = self.a
	if a.data.match.ready or a.popup or (not force and a:ignoreClick()) then return end
	local found = table.find(a.selection, id)
	if found then
		table.remove(a.selection, found)
	elseif #a.selection >= Catalog.MAX_PLAY then
		a:toast("6장까지 선택할 수 있어요", T.gold)
		return
	else
		table.insert(a.selection, id)
		self.lastId = id
	end
	self.hintIndex = 0
	self:update()
end

function Selection:clear()
	self.a.selection = {}
	self.hintIndex = 0
	self:update()
end

function Selection:hint()
	local a = self.a
	if not a.settings.hints then return end
	local m = a.data.match
	if a.training then
		a.selection = if m.round == 3 then { 1, 2, 3, 4 } else { 1, 2, 3 }
		self:update()
		return
	end
	if not self.moves then self.moves = Planner.moves(m.hand, m.ctx) end
	if #self.moves == 0 then
		a.selection = Planner.discards(m.hand, nil, 3)
		local left = (if m.ctx.aug.shift then 2 else 1) - m.ctx.used
		a:toast(
			if left > 0
				then "조합이 없어요. 선택한 타일을 교환해 보세요"
				else "가능한 조합이 없어요. 패스할 수 있어요",
			T.gold
		)
	else
		if self.hintIndex == 0 then
			self.hints = if self.extensions and #self.extensions > 0 then self.extensions else self.moves
		end
		self.hintIndex = self.hintIndex % #self.hints + 1
		local choice = self.hints[self.hintIndex]
		a.selection = {}
		for _, t in ipairs(choice.tiles) do
			table.insert(a.selection, t.id)
		end
		if #self.hints > 1 then a:toast("추천 조합   " .. self.hintIndex .. " / " .. #self.hints) end
	end
	self:update()
end

function Selection:sort()
	self.a.sort = self.a.sort % 3 + 1
	self.a:remember("sort", self.a.sort)
	self:drawHand(true)
	self:update()
end

function Selection:exchange()
	if self.a.training then return end
	local ids = self.a.selection
	if #ids < 1 or #ids > 3 then
		self.a:toast("교환할 타일을 1~3장만 선택하세요", T.gold)
		return
	end
	local m = self.a.data.match
	if m.ctx.used >= (if m.ctx.aug.shift then 2 else 1) then
		self.a:toast("교환 기회를 모두 썼어요", T.gold)
	elseif #ids == 1 and #Exchange.sources(m.history[m.round - 1], self.a.uid) > 0 then
		self.a:open("copy")
	else
		self.a:send("exchange", ids)
	end
end

function Selection:submit()
	local a = self.a
	local tiles = self:tiles()
	local result, why = Rules.evaluate(tiles, a.data.match.ctx)
	if not result then
		a:toast(why, T.gold)
		return
	end
	if a.training then
		Training.next(a, tiles, result)
	else
		a:send("submit", a.selection)
	end
end

local keyNames = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "-", "=", "[", "]" }

local function focusCard(a, root, button, tw, th, t, index)
	local tag = if t.s == 0 then "만능" else Catalog.SUITS[t.s] .. " " .. t.r
	button.Name = tag .. " 선택"
	local outline = U.frame(root, -2, -2, tw + 4, th + 4, nil, tw * 0.16, nil, 3)
	U.stroke(outline, T.white, 0.22, 1.4)
	outline.Visible = false
	local note
	local function hide()
		outline.Visible = false
		if note then
			note:Destroy()
			note = nil
		end
	end
	local function show()
		if a.popup or a.drag or not root.Parent then return end
		hide()
		outline.Visible = true
		local middle = (root.AbsolutePosition.X + root.AbsoluteSize.X * 0.5 - a.fx.AbsolutePosition.X) / a.scale
		local top = (root.AbsolutePosition.Y - a.fx.AbsolutePosition.Y) / a.scale
		note = U.frame(a.fx, math.clamp(middle - 54, 4, a.w - 112), top - 43, 108, 34, T.ink, 12, 0.03)
		U.stroke(note, T.edge, 0.35)
		U.left(note, tag, 10, 0, 65, 34, 15, T.suits[t.s] or T.mint, T.bold)
		local key = U.frame(note, 76, 5, 25, 24, T.card, 6)
		U.label(key, keyNames[index], 0, 0, 25, 24, 15, T.white, T.bold)
		U.rise(note, 0, 5)
	end
	button.MouseEnter:Connect(show)
	button.MouseLeave:Connect(hide)
	button.SelectionGained:Connect(show)
	button.SelectionLost:Connect(hide)
	button.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			hide()
		end
	end)
	button.Destroying:Connect(hide)
end

function Selection:drawHand(sorting)
	local a, ui = self.a, self.ui
	local m = a.data.match
	local tall, short = a.tall, a.short
	local cards = sortedHand(m.hand, a.sort)
	local per = if tall then math.ceil(#cards / 2) else #cards
	local gap = if tall then 7 elseif short then 5 else 9
	local hspace = if tall then ui.rh - 149 elseif short then ui.rh - 72 else ui.rh - 102
	local tw = math.min(
		(ui.rw - (if short or tall then 29 else 51) - gap * (per - 1)) / per,
		(if tall then (hspace - 19) / 2 else hspace) / Tile.RATIO,
		if tall then 68 elseif short then 68 else 94
	)
	local th = tw * Tile.RATIO
	local top = if tall then 21 elseif short then 14 else 26
	local lift = if short then 7 elseif tall then 8 else 13
	local old = self.cards
	if sorting then a.fx:ClearAllChildren() end
	self.cards = {}
	self.order = cards
	if ui.hand then ui.hand:Destroy() end
	ui.hand = U.frame(ui.rack, 0, 0, ui.rw, ui.rh)
	for i, t in ipairs(cards) do
		local col = (i - 1) % per
		local row = math.floor((i - 1) / per)
		local num = math.min(#cards - row * per, per)
		local x = (ui.rw - num * tw - (num - 1) * gap) / 2 + col * (tw + gap)
		local y = top + row * (th + 16)
		local root = U.frame(ui.hand, x, y, tw, th)
		local radius = tw * 0.16
		local outline = U.frame(root, -3, -3, tw + 6, th + 6, T.mint, radius)
		outline.Visible = false
		Tile.draw(root, t, 0, 0, tw)
		local markSize = math.clamp(tw * 0.34, 18, 26)
		local mark = U.dot(root, tw - 4, 6, markSize, T.mint)
		U.stroke(mark, T.ink, 0.36, 1.2)
		I.draw(mark, "check", 3, 3, markSize - 6, T.ink)
		mark.Visible = false
		local cue = U.dot(root, tw - 5, 6, markSize, T.ink)
		U.stroke(cue, T.gold, 0.13, 1.4)
		U.spark(cue, markSize / 2, markSize / 2, markSize * 0.72, T.gold)
		cue.Visible = false
		local selected = table.find(a.selection, t.id) ~= nil
		local target = xy(x, y - (if selected then lift else 0))
		root.Position = target
		if sorting and old[t.id] then
			local prev = old[t.id]
			root.Position = xy(prev.x, prev.y)
			U.tween(root, 0.22, { Position = target }, Enum.EasingStyle.Quart)
		elseif a.animate or (a.newTiles and a.newTiles[t.id]) then
			U.rise(root, math.min(0.16, (i - 1) * 0.014), 21)
			if a.newTiles and a.newTiles[t.id] then Effects.shine(root, tw, th, T.mint) end
		end
		self.cards[t.id] =
			{ root = root, mark = mark, cue = cue, outline = outline, x = x, y = y, lift = lift, chosen = selected }
		if not m.ready then
			local b = U.hit(root, -gap * 0.42, -3, tw + gap * 0.84, th + 6, function()
				self:toggle(t.id)
			end, "선택 " .. tostring(t.r))
			if not tall and not short then focusCard(a, root, b, tw, th, t, i) end
			a:dragSource(b, t, false, function()
				if not table.find(a.selection, t.id) then self:toggle(t.id, true) end
			end)
		end
	end
end

function Board.show(a)
	local ui = layout(a)
	local s = setmetatable({ a = a, ui = ui, byId = {}, cards = {}, hintIndex = 0 }, Selection)
	for _, t in ipairs(a.data.match.hand) do
		s.byId[t.id] = t
	end
	a.board = s
	s:drawHand(false)
	s:update()
end

return Board
