local Shared = game:GetService("ReplicatedStorage").Lumen
local Catalog = require(Shared.Catalog)
local T = require(script.Parent.Theme)
local U = require(script.Parent.UI)
local I = require(script.Parent.Icons)
local C = require(script.Parent.Common)
local Tile = require(script.Parent.Tile)
local Effects = require(script.Parent.Effects)
local Rounds = {}

local function draftCard(a, key, x, y, w, h, index)
	local m = a.data.match
	local member = C.getMember(m, a.uid)
	local chosen = m.ready and member.picks[#member.picks] == key
	local color, category = C.draftColor(key)
	local aug = Catalog.AUGMENTS[key]
	local tall, short = a.tall, a.short
	local box = U.frame(a.page, x, y, w, h)
	local function pick()
		if not m.ready then a:send("pick", key) end
	end
	local tone = T.deep:Lerp(color, if chosen then 0.26 else 0.09)
	local f = U.panel(box, 0, 0, w, h, if tall then 19 else 23, tone, if m.ready and not chosen then T.line else color)
	if tall then
		C.medal(f, aug.icon, 14, (h - 70) / 2, 70, color)
		U.left(f, category, 101, 11, w - 126, 23, 14, color, T.bold)
		U.left(f, aug.name, 101, 36, w - 158, 32, 22, T.white, T.heavy)
		U.left(f, aug.text, 101, 69, w - 136, h - 79, 16, T.white, T.font, true)
		if chosen then
			I.draw(f, "check", w - 49, 18, 31, T.mint)
		elseif not m.ready then
			U.line(f, w - 32, 37, w - 26, 43, color, 2.5)
			U.line(f, w - 26, 43, w - 32, 49, color, 2.5)
		end
	else
		local d = if short then 64 else 122
		local top = if short then 13 else 45
		local line = U.frame(f, 22, 12, w - 44, 1, color, nil, 0.71)
		if short then line.Visible = false end
		local medal = C.medal(f, aug.icon, (w - d) / 2, top, d, color)
		if not short then
			U.halo(f, w / 2, top + d / 2, 222, color, 0.55)
			U.spark(f, w * 0.19, top + d * 0.34, 16, color, 0.24)
			U.spark(f, w * 0.77, top + d * 0.91, 11, color, 0.15)
			U.spark(f, w * 0.7, top + d * 0.05, 9, T.white, 0.1)
			U.float(medal, 6, 2.4 + 0.25 * index)
		end
		local tagY = top + d + (if short then 5 else 23)
		U.label(f, category, 6, tagY, w - 12, 22, if short then 14 else 16, color, T.bold)
		local nameY = tagY + (if short then 20 else 32)
		U.label(f, aug.name, 6, nameY, w - 12, if short then 31 else 42, if short then 22 else 30, T.white, T.heavy)
		local textY = nameY + (if short then 31 else 49)
		local by = h - (if short then 53 else 82)
		U.label(f, aug.text, 15, textY, w - 30, by - textY - 3, if short then 15 else 18, T.white, T.font, nil, true)
		local btn = U.frame(
			f,
			if short then 13 else 21,
			by,
			w - (if short then 26 else 42),
			if short then 42 else 57,
			color,
			14,
			if chosen then 0 elseif m.ready then 0.86 else 0.04
		)
		U.label(
			btn,
			if chosen then "선택 완료" elseif m.ready then "대기 중" else "선택하기",
			2,
			0,
			w - (if short then 30 else 46),
			if short then 42 else 57,
			if short then 16 else 18,
			if m.ready and not chosen then T.muted else T.ink,
			T.bold
		)
	end
	if not m.ready then
		local b = U.hit(box, 0, 0, w, h, pick, aug.name)
		U.feedback(b, f, 0, 0)
	elseif not chosen then
		U.frame(box, 0, 0, w, h, T.ink, 20, 0.48, 4)
	end
	if a.animate then U.rise(box, (index - 1) * 0.07, 24) end
end

function Rounds.draft(a)
	local m, p, w, h = a.data.match, a.page, a.w, a.h
	local tall, short = a.tall, a.short
	local d = if short then 42 else 48
	local y = if short then 6 else 12
	I.button(p, "back", 12, y, d, function()
		a:open("exit")
	end, nil, "경기 나가기")
	U.left(
		p,
		"라운드 " .. m.round,
		25 + d,
		y,
		if tall then 114 else 170,
		d,
		if tall then 17 else 21,
		T.muted,
		T.bold
	)
	I.button(p, "guide", w - d - 12, y, d, function()
		a:open("guide")
	end)
	C.timer(a, p, w - d - 110, y, 86, d)
	local title = if m.ready then "모두의 선택을 기다리는 중" else "증강을 선택하세요"
	local objective = Catalog.GOALS[m.ctx.goal].text .. "   +" .. Catalog.GOAL_POINTS .. "점"
	if tall then
		U.label(p, title, 8, 61, w - 16, 38, 26, T.white, T.heavy)
		U.label(p, objective, 8, 99, w - 16, 23, 15, T.gold, T.bold)
	else
		U.label(p, title, w * 0.225, y, w * 0.55, d, if short then 25 else 34, T.white, T.heavy)
		if not short then
			U.label(p, "이번 목표     " .. objective, w * 0.2, 68, w * 0.6, 34, 18, T.gold, T.bold)
		end
	end
	local hand = table.clone(m.hand)
	table.sort(hand, function(l, r)
		if l.s == r.s then return l.r < r.r end
		return l.s < r.s
	end)
	local pad = if tall then 15 elseif short then 26 else math.floor(w * 0.076)
	local handH = if tall then 149 elseif short then 74 else 133
	local handY = h - handH - (if short then 9 else 21)
	if tall then
		local dy = 128
		local gap = 12
		local rh = (handY - dy - 3 * gap) / 3
		for i, key in ipairs(m.offers) do
			draftCard(a, key, pad, dy + (i - 1) * (rh + gap), w - pad * 2, rh, i)
		end
	else
		local gap = if short then 16 else 28
		local dw = (w - pad * 2 - 2 * gap) / 3
		local dy = if short then 58 else 132
		local dh = handY - dy - (if short then 14 else 30)
		for i, key in ipairs(m.offers) do
			draftCard(a, key, pad + (i - 1) * (dw + gap), dy, dw, dh, i)
		end
	end
	local tray = U.panel(p, pad, handY, w - 2 * pad, handH, 19, T.deep)
	local tw = w - pad * 2
	if tall then
		local split = math.ceil(#hand / 2)
		local top, bottom = {}, {}
		for i, t in ipairs(hand) do
			table.insert(if i <= split then top else bottom, t)
		end
		C.caption(tray, "손패", 12, 11, 70, T.mint)
		U.left(tray, #hand .. "장", 14, 38, 61, 27, 16, T.muted, T.bold)
		Tile.row(tray, top, 67, 10, tw - 80, 44, 5)
		Tile.row(tray, bottom, 67, 78, tw - 80, 44, 5)
	else
		local side = if short then 208 else 107
		C.caption(tray, if short then "이번 목표" else "내 손패", 19, handH / 2 - 23, side - 7, T.mint)
		U.left(
			tray,
			if short then objective else #hand .. "장",
			if short then 17 else 37,
			handH / 2 + 1,
			side - 20,
			27,
			if short then 14 else 17,
			if short then T.gold else T.white,
			T.bold
		)
		local width = math.min(if short then 43 else 66, (tw - side - 27 - (#hand - 1) * 7) / #hand)
		Tile.row(tray, hand, side, (handH - width * Tile.RATIO) / 2, tw - side - 18, width, 7)
	end
end

local function resultsRow(a, parent, play, x, y, w, h, rank, best)
	local m = a.data.match
	local player, index = C.getMember(m, play.uid)
	local me = play.uid == a.uid
	local tall, short = a.tall, a.short
	local accent = if me then T.mint elseif best then T.gold else T.muted
	local row = U.frame(parent, x, y, w, h, if me then T.panel:Lerp(T.teal, 0.23) else T.deep, 17, 0.04)
	U.stroke(row, if me then T.mint else T.edge, if me then 0.25 else 0.59, 1.25)
	local r = if short then 38 elseif tall then 35 else 52
	local ty = if tall then 9 else (h - r) / 2
	C.avatar(row, player, if short or tall then 12 else 22, ty, r, index)
	local nameX = r + (if short or tall then 23 else 40)
	local nameW = if tall then w - 192 elseif short then 129 else 189
	U.left(row, player.name, nameX, if tall then 7 else h / 2 - 26, nameW, 26, if short then 16 else 19, accent, T.bold)
	local text = if play.pattern then Catalog.PATTERNS[play.pattern].name else "패스"
	text ..= if play.auto then "   자동" elseif play.hit then "   목표 달성" else ""
	U.left(row, text, nameX, if tall then 30 else h / 2 + 2, nameW, 21, if short then 13 else 14, T.muted, T.font)
	local scoreW = if tall then 100 elseif short then 104 else 155
	U.right(
		row,
		"+" .. play.points,
		w - scoreW - 15,
		if tall then 6 else h / 2 - 31,
		scoreW,
		36,
		if tall or short then 25 else 32,
		if best then T.gold else T.white,
		T.heavy
	)
	U.right(
		row,
		"누적 " .. play.total .. "점",
		w - scoreW - 15,
		if tall then 36 else h / 2 + 6,
		scoreW,
		23,
		if short or tall then 13 else 15,
		T.muted,
		T.bold
	)
	local left = if tall then 5 else nameX + nameW + 8
	local available = if tall then w - 10 else w - left - scoreW - 35
	local maxW = if tall
		then math.min(56, (h - 62) / Tile.RATIO)
		elseif short then math.min(53, (h - 8) / Tile.RATIO)
		else math.min(76, (h - 18) / Tile.RATIO)
	local tileW = math.min(maxW, (available - 36) / 6)
	local tileY = if tall then 54 else (h - tileW * Tile.RATIO) / 2
	local items = Tile.row(row, play.tiles, left, tileY, available, tileW, 6)
	if play.pattern then U.hit(row, 0, 0, w, h, function()
		a:breakdown(play, play.tiles)
	end, "점수 상세") end
	if a.animate then
		U.rise(row, (rank - 1) * 0.04, 12)
		for i, t in ipairs(items) do
			U.rise(t, (rank - 1) * 0.04 + i * 0.032, 10)
		end
		if best then
			task.delay(0.27, function()
				if row.Parent then Effects.burst(row, w - 47, if tall then 19 else h / 2, T.gold, 13, 60) end
			end)
		end
	end
	return row
end

function Rounds.reveal(a)
	local m, p, w, h = a.data.match, a.page, a.w, a.h
	local tall, short = a.tall, a.short
	local entry = m.history[#m.history]
	local all = table.clone(entry.results)
	table.sort(all, function(l, r)
		if l.points == r.points then return l.uid > r.uid end
		return l.points > r.points
	end)
	local best = all[1].points
	local margin = if tall then 15 elseif short then 43 else math.floor(w * 0.093)
	local width = w - 2 * margin
	local top = if short then 60 elseif tall then 100 else 128
	local footer = if short then 85 elseif tall then 134 else 158
	local gap = if short then 7 else 11
	local rowH = math.min(if tall then 166 elseif short then 106 else 164, (h - top - footer - (#all - 1) * gap) / #all)
	local blockH = #all * rowH + (#all - 1) * gap
	local start = top + (h - top - footer - blockH) / 2
	local d = if short then 42 else 48
	local y = if short then 5 else 15
	I.button(p, "history", margin, y, d, function()
		a:open("history")
	end, T.white, "라운드 기록")
	C.timer(a, p, w - margin - 84, y, 84, d)
	U.label(
		p,
		"라운드 " .. m.round .. " 결과",
		margin + d,
		y,
		w - margin * 2 - d - 77,
		d,
		if tall or short then 23 else 32,
		T.white,
		T.heavy
	)
	if not short then
		U.label(p, Catalog.GOALS[entry.goal].text .. "   +5", margin, y + 50, width, 29, 17, T.gold, T.bold)
	end
	local mine
	for i, play in ipairs(all) do
		if play.uid == a.uid then mine = play end
		resultsRow(a, p, play, margin, start + (i - 1) * (rowH + gap), width, rowH, i, best > 0 and play.points == best)
	end
	local detail = if mine.pattern then C.details(mine) else "이번 라운드는 패스했어요"
	U.label(
		p,
		detail,
		margin,
		h - footer + 2,
		width,
		if short then 26 elseif tall then 55 else 59,
		if short or tall then 15 else 19,
		T.mint,
		T.bold,
		nil,
		true
	)
	local bw = math.min(width, if short then 238 else 337)
	local bh = if short then 43 else 56
	local text = if m.ready
		then "다른 플레이어 대기 중"
		elseif m.round == Catalog.ROUNDS then "최종 결과 보기"
		else "다음 라운드"
	U.button(
		p,
		text,
		(w - bw) / 2,
		h - bh - (if short then 9 else 19),
		bw,
		bh,
		if m.ready then "off" else "primary",
		function()
			a:send("next")
		end,
		{ arrow = not m.ready }
	)
end

local function celebration(p, w, h)
	local rng = Random.new(912)
	for i = 1, 28 do
		local x = rng:NextNumber(0.01, 0.99) * w
		local y = rng:NextNumber(0.02, 0.75) * h
		local c = ({ T.mint, T.rose, T.gold, T.lilac })[i % 4 + 1]
		local spot = if i % 3 == 0
			then U.spark(p, x, y, 16, c, 0.17)
			else U.diamond(p, x, y, rng:NextInteger(5, 10), c, 0.17)
		U.tween(
			spot,
			2.1 + i % 4,
			{ Position = spot.Position + UDim2.fromOffset(30, 85), Rotation = 160 },
			Enum.EasingStyle.Sine,
			Enum.EasingDirection.InOut,
			-1,
			true
		)
	end
end

function Rounds.finish(a)
	local m, p, w, h = a.data.match, a.page, a.w, a.h
	local tall, short = a.tall, a.short
	local ranked = C.ranked(m)
	local mine = C.getMember(m, a.uid)
	local won = mine.score == ranked[1].score
	local tie = won and ranked[2].score == mine.score
	if won then celebration(p, w, h) end
	local margin = if tall then 17 elseif short then 46 else math.floor(w * 0.139)
	local width = w - 2 * margin
	local headH = if short then 73 elseif tall then 174 else 202
	local lower = if short then 126 elseif tall then 210 else 214
	local title = if tie then "공동 우승!" elseif won then "승리!" else "경기 종료"
	local d = if short then 54 elseif tall then 79 else 96
	local y = if short then 6 else 14
	local color = if won then T.gold else T.mint
	if short then
		C.medal(p, if won then "cup" else "star", w / 2 - 134, y, d, color)
		U.left(p, title, w / 2 - 60, y, 234, d, 33, T.white, T.heavy)
	else
		local medal = C.medal(p, if won then "cup" else "star", (w - d) / 2, y, d, color)
		U.float(medal, 6, 2.1)
		U.label(p, title, 10, y + d + 7, w - 20, 59, if tall then 37 else 46, T.white, T.heavy)
	end
	I.button(p, "history", w - margin - 48, y + 1, 47, function()
		a:open("history")
	end, nil, "기록 보기")
	I.button(p, "diamond", margin, y + 1, 47, function()
		a:open("augments")
	end, T.gold, "증강 현황")
	local stride = math.min(if short then 72 else 103, (h - headH - lower) / #ranked)
	local sy = headH + (h - headH - lower - stride * #ranked) / 2
	local last, rank = nil, 1
	for i, player in ipairs(ranked) do
		if last ~= player.score then
			rank = i
			last = player.score
		end
		local me = player.uid == a.uid
		local rh = stride - (if short then 6 else 10)
		local box = U.frame(p, margin, sy + (i - 1) * stride, width, rh, if me then T.card else T.deep, 15, 0.04)
		local tint = if rank == 1 then T.gold elseif me then T.mint else T.muted
		U.stroke(box, tint, if me or rank == 1 then 0.23 else 0.65)
		U.label(box, tostring(rank), 4, 0, if tall then 39 else 61, rh, if short then 21 else 25, tint, T.heavy)
		local avatarSize = math.min(51, rh * 0.7)
		local ax = if tall then 46 else 69
		C.avatar(box, player, ax, (rh - avatarSize) / 2, avatarSize, i)
		local tx = ax + avatarSize + 14
		U.left(
			box,
			player.name .. (if me then "  (나)" else ""),
			tx,
			0,
			width - tx - (if tall then 112 else 353),
			rh,
			if tall or short then 17 else 21,
			T.white,
			T.bold
		)
		if not tall then
			U.right(
				box,
				"라운드 1위  " .. player.wins .. "회     목표  " .. player.goals .. "회",
				width - 403,
				0,
				258,
				rh,
				if short then 14 else 16,
				T.muted,
				T.font
			)
		end
		U.right(box, player.score .. "점", width - 127, 0, 110, rh, if tall or short then 23 else 29, tint, T.heavy)
		if a.animate then U.rise(box, 0.065 * i, 16) end
	end
	local label = "내 최고 조합  "
		.. mine.peak
		.. "점     •     목표  "
		.. mine.goals
		.. "회     •     라운드 1위  "
		.. mine.wins
		.. "회"
	U.label(
		p,
		label,
		margin,
		h - lower,
		width,
		if short then 42 elseif tall then 77 else 68,
		if tall then 15 elseif short then 17 else 21,
		T.mint,
		T.bold,
		nil,
		true
	)
	local replay = "다시 하기"
	if not m.solo then
		local yes, total = 0, 0
		for _, v in ipairs(m.seats) do
			if not v.bot then
				total += 1
				if v.ready then
					yes += 1
				end
			end
		end
		replay = (if mine.ready then "준비 취소" else "재대결") .. "  " .. yes .. "/" .. total
	end
	local bh = if short then 47 else 59
	local bottom = if short then 15 elseif tall then 54 else 59
	local bw = math.min((width - 15) / 2, 279)
	U.button(p, "로비로", w / 2 - bw - 7, h - bh - bottom, bw, bh, "soft", function()
		a:send("leave", a.data.code)
	end)
	U.button(p, replay, w / 2 + 7, h - bh - bottom, bw, bh, if mine.ready then "soft" else "primary", function()
		a:send("replay")
	end)
	if not short then
		U.label(
			p,
			if m.solo
				then "같은 난이도로 새 경기를 시작해요"
				else "모두 준비하면 재대결이 시작돼요",
			10,
			h - 42,
			w - 20,
			28,
			15,
			T.muted,
			T.font
		)
	end
end

return Rounds
