local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage").Lumen
local Catalog = require(Shared.Catalog)
local Exchange = require(Shared.Exchange)
local Rules = require(Shared.Rules)
local T = require(script.Parent.Theme)
local U = require(script.Parent.UI)
local I = require(script.Parent.Icons)
local C = require(script.Parent.Common)
local Tile = require(script.Parent.Tile)
local Dialogs = {}

local function dialog(a, title, width, height)
	local w = math.min(width, a.w - 24)
	local h = math.min(height, a.h - 18)
	local f = U.panel(a.overlay, (a.w - w) / 2, (a.h - h) / 2, w, h, 23, T.deep, T.line)
	f.ZIndex = 3
	local block = U.hit(f, 0, 0, w, h, function() end, "Dialog", 0)
	block.Selectable = false
	local timed = a.data.match and a.data.match.deadline > 0
	if timed then C.timer(a, f, w - 143, 12, 75, 42, true) end
	U.left(
		f,
		title,
		23,
		8,
		w - (if timed then 173 else 104),
		50,
		if a.short or timed and a.tall then 21 else 25,
		T.white,
		T.heavy
	)
	I.button(f, "close", w - 57, 11, 43, function()
		a:close()
	end, T.muted, "닫기")
	U.frame(f, 20, 63, w - 40, 1, T.edge, nil, 0.68)
	if a.animatePopup then U.rise(f, 0, 16) end
	return f, w, h
end

function Dialogs.practice(a)
	local f, w, h = dialog(a, "AI 연습전", 514, 457)
	local intro = if a.short then 36 else 58
	U.left(
		f,
		"시간 제한 없이 8라운드 동안 실력을 겨뤄 보세요.",
		22,
		66,
		w - 42,
		intro,
		16,
		T.muted,
		T.font,
		true
	)
	local y0 = 69 + intro
	local rowH = (h - y0 - 35) / 3
	local levels = {
		{ "입문", "다양한 조합을 시도하는 상대", T.mint, "moon" },
		{ "보통", "교환을 활용해 좋은 패를 찾는 상대", T.blue, "orbit" },
		{ "도전", "매번 가장 높은 점수를 노리는 상대", T.gold, "sun" },
	}
	for i, level in ipairs(levels) do
		local y = y0 + (i - 1) * (rowH + 7)
		local row = U.frame(f, 20, y, w - 40, rowH)
		local plate = U.frame(row, 0, 0, w - 40, rowH, T.panel, 16)
		local border = U.stroke(plate, T.edge, 0.55)
		C.medal(plate, level[4], 12, (rowH - 51) / 2, 51, level[3])
		U.left(plate, level[1], 78, rowH / 2 - 28, w - 157, 28, 20, level[3], T.bold)
		U.left(plate, level[2], 78, rowH / 2 + 3, w - 157, 22, if a.tall then 13 else 15, T.white, T.font)
		I.draw(plate, "play", w - 83, (rowH - 22) / 2, 22, level[3])
		local hit = U.hit(row, 0, 0, w - 40, rowH, function()
			a:send("practice", i)
		end, level[1])
		U.feedback(hit, plate, 0, 0, border, level[3])
	end
end

local function roomRows(a, holder, w, h)
	holder:ClearAllChildren()
	local list = a.data.rooms or {}
	if #list == 0 then
		U.label(
			holder,
			"아직 공개 방이 없어요. 새 방을 만들어 보세요.",
			4,
			0,
			w - 8,
			h,
			15,
			T.muted,
			T.font,
			nil,
			true
		)
		return
	end
	local scroll = U.scroll(holder, 0, 0, w, h, #list * 60)
	for index, room in ipairs(list) do
		local row = U.frame(scroll, 0, (index - 1) * 60, w - 8, 53, T.panel, 11)
		U.left(row, room.host, 14, 0, w - 192, 53, 16, T.white, T.bold)
		U.right(row, room.count .. " / 4", w - 176, 0, 58, 53, 15, T.muted, T.font)
		U.button(row, "참가", w - 104, 6, 86, 38, "soft", function()
			a:send("join", room.code)
		end, { size = 15 })
	end
end

function Dialogs.rooms(a)
	local f, w, h = dialog(a, "멀티플레이", 604, 592)
	local pad = 20
	local wide = w - 2 * pad
	local short = a.short
	local fieldY = if short then 106 else 124
	local fieldH = if short then 45 else 55
	U.left(
		f,
		"이 Roblox 서버 안에서만 방을 찾을 수 있어요.",
		pad,
		67,
		wide,
		fieldY - 70,
		if a.tall then 15 else 16,
		T.muted,
		T.font,
		true
	)
	local input = U.new("TextBox", f, {
		Name = "방 코드",
		Position = UDim2.fromOffset(pad, fieldY),
		Size = UDim2.fromOffset(wide - 114, fieldH),
		BackgroundColor3 = T.ink,
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		PlaceholderText = "방 코드 5자리",
		PlaceholderColor3 = T.faint,
		TextColor3 = T.white,
		TextSize = 19,
		Font = T.bold,
		Text = a.roomCode or "",
		MultiLine = false,
		AutoLocalize = false,
	})
	U.corner(input, 12)
	U.stroke(input, T.edge, 0.53)
	input:GetPropertyChangedSignal("Text"):Connect(function()
		local code = string.sub(input.Text:upper():gsub("[^A-Z0-9]", ""), 1, 5)
		a.roomCode = code
		if input.Text ~= code then input.Text = code end
	end)
	local function join()
		if #input.Text ~= 5 then
			a:toast("방 코드 5자리를 입력하세요", T.gold)
			return
		end
		a:send("join", input.Text)
	end
	input.FocusLost:Connect(function(enter)
		if enter then join() end
	end)
	U.button(f, "코드 입장", w - pad - 103, fieldY, 103, fieldH, "soft", join, { size = 16 })
	local barY = fieldY + fieldH + (if short then 9 else 18)
	C.caption(f, "공개 방", pad, barY + 6, wide - 130, T.mint)
	U.button(f, "빠른 참가", w - pad - 103, barY, 103, 34, "soft", function()
		a:send("quick")
	end, { size = 14 })
	local by = h - (if short then 64 else 78)
	local top = barY + 44
	local sh = by - top - 12
	local holder = U.frame(f, pad, top, wide, sh)
	a.roomRefresh = function()
		roomRows(a, holder, wide, sh)
	end
	a.roomRefresh()
	local half = (wide - 12) / 2
	U.button(f, "비공개 방 만들기", pad, by, half, h - by - 20, "soft", function()
		a:send("create", true)
	end, { size = if a.tall then 15 else 17 })
	U.button(f, "공개 방 만들기", pad + half + 12, by, half, h - by - 20, "primary", function()
		a:send("create", false)
	end, { size = if a.tall then 15 else 17 })
end

function Dialogs.guide(a)
	local f, w, h = dialog(a, "조합 도감", 615, 681)
	local narrow = w < 505
	local stride = if narrow then 158 else 123
	local y0 = 90
	local ending = y0 + stride * 3
	local body = U.scroll(f, 15, 73, w - 30, h - 90, ending + 598)
	local bw = w - 38
	U.left(
		body,
		"8라운드 동안 가장 많은 점수를 모으면 승리해요.",
		7,
		0,
		bw - 14,
		43,
		17,
		T.white,
		T.bold,
		true
	)
	U.left(
		body,
		"한 라운드에 한 조합만 내요. 상대와 동시에 선택해요.",
		7,
		40,
		bw - 14,
		42,
		15,
		T.muted,
		T.font,
		true
	)
	local rows = {
		{ "line", { { s = 2, r = 4 }, { s = 2, r = 5 }, { s = 2, r = 6 } }, T.blue },
		{ "star", { { s = 1, r = 8 }, { s = 3, r = 8 }, { s = 4, r = 8 } }, T.gold },
		{ "twin", { { s = 4, r = 3 }, { s = 2, r = 3 }, { s = 1, r = 7 }, { s = 3, r = 7 } }, T.rose },
	}
	for i, item in ipairs(rows) do
		local p = Catalog.PATTERNS[item[1]]
		local card = U.frame(body, 2, y0 + (i - 1) * stride, bw - 4, stride - 10, T.panel, 16)
		local sx = if narrow then 13 else 237
		local descW = bw - sx - 16
		if narrow then
			Tile.row(card, item[2], 140, 10, bw - 160, 41, 6)
			U.left(card, p.name, 14, 15, 116, 44, 23, item[3], T.bold)
		else
			Tile.row(card, item[2], 5, 24, 218, 46, 5)
			U.left(card, p.name, sx, 7, descW, 28, 20, item[3], T.bold)
		end
		U.left(card, p.help, sx, if narrow then 66 else 34, descW, 46, 16, T.white, T.font, true)
		U.left(card, p.score, sx, if narrow then 108 else 78, descW, 28, 15, item[3], T.bold)
	end
	local tips = {
		{
			"만능 타일",
			"한 번에 1장까지 쓸 수 있어요. 가장 높은 점수의 타일로 바뀌고 2점이 차감돼요.",
		},
		{
			"목표와 증강",
			"목표 달성 시 5점을 더 받아요. 1·4·7라운드에 증강을 하나씩 골라 효과를 누적하세요.",
		},
		{
			"교환과 시간",
			"선택한 타일을 최대 3장까지 바꿀 수 있어요. 시간이 다 되면 서버가 조합을 고릅니다.",
		},
		{
			"상대 타일 가져오기",
			"손패에서 1장만 골라 교환하면 직전에 상대가 낸 타일을 복사할 수 있어요. 만능은 공개된 숫자와 문양으로 가져와요.",
		},
		{
			"선택과 정렬",
			"손패를 누르거나 위로 끌어 선택해요. 다시 누르면 빠져요. 추천을 여러 번 누르면 다른 조합도 볼 수 있어요.",
		},
		{
			"키보드",
			"1~0, -, =, [, ] 순서로 타일을 골라요. H 추천  ·  S 정렬  ·  X 교환  ·  Enter 제출  ·  Backspace 선택 해제",
		},
	}
	for i, tip in ipairs(tips) do
		local y = ending + 94 * (i - 1)
		C.caption(body, tip[1], 8, y + 3, bw - 18, T.mint)
		U.left(body, tip[2], 8, y + 24, bw - 18, 62, 15, T.muted, T.font, true)
	end
end

function Dialogs.profile(a)
	local f, w, h = dialog(a, "내 기록", 516, 443)
	local p = a.data.profile
	local rows = {
		{ "플레이", p.played .. "회" },
		{ "승리", p.won .. "회" },
		{ "최고 점수", p.high .. "점" },
		{ "최고 조합", p.peak .. "점" },
	}
	local cw = (w - 52) / 2
	local ch = (h - 175) / 2
	for i, row in ipairs(rows) do
		local card =
			U.frame(f, 20 + (i - 1) % 2 * (cw + 12), 79 + math.floor((i - 1) / 2) * (ch + 10), cw, ch, T.panel, 15)
		U.label(card, row[1], 4, 8, cw - 8, ch * 0.38, 16, T.muted, T.bold)
		U.label(card, row[2], 4, ch * 0.38, cw - 8, ch * 0.52, 30, if i > 2 then T.gold else T.white, T.heavy)
	end
	U.label(f, "달성한 라운드 목표   " .. p.goals .. "개", 10, h - 73, w - 20, 26, 16, T.mint, T.bold)
	local hint = if p.loading
		then "기록을 불러오는 중이에요"
		elseif p.localOnly then "현재 서버에 있는 동안만 기록이 유지돼요"
		elseif p.saving then "플레이 기록 저장 중"
		else "연습전과 멀티플레이 기록이 함께 표시돼요"
	U.label(f, hint, 12, h - 43, w - 24, 24, 14, T.muted, T.font)
end

function Dialogs.settings(a)
	local f, w, h = dialog(a, "설정", 574, 615)
	local short = a.short
	local start = if short then 171 else 258
	local pad = 20
	local gap = if a.tall then 7 else 11
	local sw = (w - pad * 2 - gap * 3) / 4
	local ch = if short then 87 else 133
	if not short then C.caption(f, "타일과 테이블", pad, 74, w - 40, T.mint) end
	for i, skin in ipairs(T.skins) do
		local selected = U.skin == i
		local x = pad + (i - 1) * (sw + gap)
		local chip = U.frame(f, x, if short then 75 else 107, sw, ch, skin.felt, 14)
		U.stroke(chip, if selected then T.mint else T.edge, if selected then 0.1 else 0.64, if selected then 2 else 1)
		local tileW = if short then 39 else 60
		Tile.draw(chip, { s = 2, r = 7 }, (sw - tileW) / 2, if short then 5 else 10, tileW, { skin = i, rotation = -7 })
		U.label(
			chip,
			skin.name,
			0,
			ch - 30,
			sw,
			26,
			if a.tall then 14 else 16,
			if selected then T.mint else T.white,
			T.bold
		)
		if selected then
			U.dot(chip, sw - 12, 13, 21, T.mint)
			I.draw(chip, "check", sw - 19, 6, 14, T.ink)
		end
		U.hit(chip, 0, 0, sw, ch, function()
			a.settings.skin = i
			a:applySettings("skin")
		end, skin.name)
	end
	local list = {
		{ "motion", "화면 효과", "타일 움직임과 밤하늘 애니메이션" },
		{ "contrast", "선명한 타일", "숫자와 타일 바탕의 명암 차이 확대" },
		{ "hints", "조합 추천", "내 손패에서 높은 점수의 조합 찾기" },
	}
	local stride = (h - start - 46) / 3
	for i, row in ipairs(list) do
		local y = start + (i - 1) * stride
		local enabled = a.settings[row[1]]
		U.left(f, row[2], 22, y + 4, w - 142, 26, 18, T.white, T.bold)
		U.left(
			f,
			row[3],
			22,
			y + 30,
			w - 142,
			if short then 30 else 36,
			if a.tall then 14 else 15,
			T.muted,
			T.font,
			true
		)
		U.button(
			f,
			if enabled then "켜짐" else "꺼짐",
			w - 113,
			y + (stride - 46) / 2,
			91,
			44,
			if enabled then "primary" else "soft",
			function()
				a.settings[row[1]] = not enabled
				a:applySettings(row[1])
			end,
			{ size = 16 }
		)
	end
	local profile = a.data.profile or (a.resume and a.resume.profile)
	local note = if not profile or profile.localOnly
		then "설정은 이번 접속 동안 유지돼요."
		elseif profile.loading then "저장된 설정을 불러오고 있어요."
		else "테마와 조작 설정은 자동으로 저장돼요."
	U.label(f, note, 12, h - 43, w - 24, 28, 14, T.muted, T.font)
end

function Dialogs.copy(a)
	local m = a.data.match
	local id = a.selection[1]
	local give = a.board.byId[id]
	if not give then
		a:close()
		return
	end
	local f, w, h = dialog(a, "타일 교환", 625, 678)
	local narrow = w < 515
	local short = a.short
	local sources = Exchange.sources(m.history[m.round - 1], a.uid)
	local wide = w - 40
	local by = h - (if short then 62 else 74)
	local previewH = if short then 67 else 91
	local previewY = by - previewH - 11
	local headerH = if short then 65 else 85
	local top = 69 + headerH
	local tw = if short then 39 else 51
	Tile.draw(f, give, 21, 70, tw)
	U.left(
		f,
		"어떤 타일로 바꿀까요?",
		tw + 36,
		71,
		w - tw - 58,
		28,
		if narrow then 17 else 19,
		T.white,
		T.bold
	)
	U.left(
		f,
		"직전 라운드의 상대 타일을 복사할 수 있어요.",
		tw + 36,
		97,
		w - tw - 52,
		if short then 26 else 43,
		if narrow then 14 else 15,
		T.muted,
		T.font,
		true
	)
	local stride = if narrow then 117 elseif short then 79 else 108
	local list = U.scroll(f, 17, top, w - 34, previewY - top - 7, stride * #sources)
	local rw = w - 49
	local preview = U.frame(f, 20, previewY, wide, previewH, T.ink, 12, 0.25)
	local buttons = U.frame(f, 20, by, wide, h - by - 18)
	local highlights = {}
	local selected
	local function paint()
		preview:ClearAllChildren()
		buttons:ClearAllChildren()
		for tag, mark in pairs(highlights) do
			mark.Visible = selected ~= nil and tag == selected.tag
		end
		if selected then
			local move = Exchange.preview(m.hand, m.ctx, id, selected.tile)
			local title = if not move
				then "교환 후 만들 수 있는 조합이 없어요"
				else "교환 후 최고 조합"
			if move then
				U.left(preview, title, 12, previewH / 2 - 25, 135, 22, 14, T.muted, T.bold)
				U.left(preview, "+" .. move.result.points .. "점", 12, previewH / 2 - 1, 124, 28, 21, T.mint, T.heavy)
				local tileW = math.min(if short then 36 else 49, (wide - 161) / 6)
				Tile.row(
					preview,
					Rules.ordered(move.tiles, move.result),
					132,
					(previewH - tileW * Tile.RATIO) / 2,
					wide - 143,
					tileW,
					4,
					{ flat = true }
				)
			else
				U.label(preview, title, 8, 0, wide - 16, previewH, 16, T.gold, T.bold, nil, true)
			end
		else
			U.label(
				preview,
				"타일을 누르면 교환 후 예상 점수를 볼 수 있어요.",
				10,
				0,
				wide - 20,
				previewH,
				15,
				T.muted,
				T.font,
				nil,
				true
			)
		end
		local half = (wide - 13) / 2
		U.button(buttons, "무작위 교환", 0, 0, half, h - by - 18, "soft", function()
			a:send("exchange", { id })
		end, { size = if narrow then 15 else 17 })
		U.button(
			buttons,
			"이 타일 가져오기",
			half + 13,
			0,
			half,
			h - by - 18,
			if selected then "primary" else "off",
			function()
				if selected then a:send("copy", { id = id, owner = selected.owner, index = selected.index }) end
			end,
			{ size = if narrow then 15 else 17 }
		)
	end
	for i, play in ipairs(sources) do
		local who = C.getMember(m, play.uid)
		local row = U.frame(list, 3, (i - 1) * stride + 2, rw, stride - 9, T.panel, 13)
		local tileW = if narrow then math.min(47, (rw - 49) / 6) elseif short then 43 else 58
		local left = if narrow then 10 else 153
		U.left(
			row,
			who.name,
			13,
			if narrow then 3 else 0,
			if narrow then rw - 26 else 131,
			if narrow then 28 else stride - 9,
			16,
			T.white,
			T.bold
		)
		local y = if narrow then 34 else (stride - 9 - tileW * Tile.RATIO) / 2
		for j, tile in ipairs(play.tiles) do
			local x = left + (j - 1) * (tileW + 7)
			local tag = i * 10 + j
			highlights[tag] = U.frame(row, x - 3, y - 3, tileW + 6, tileW * Tile.RATIO + 6, T.mint, 10)
			Tile.draw(row, { s = tile.s, r = tile.r }, x, y, tileW, { flat = true })
			U.hit(row, x - 3, y - 3, tileW + 6, tileW * Tile.RATIO + 6, function()
				selected = { owner = play.uid, index = j, tile = tile, tag = tag }
				paint()
			end, "가져오기 " .. tostring(tile.r))
		end
	end
	paint()
end

function Dialogs.breakdown(a)
	local score = a.scoring.result
	local tiles = a.scoring.tiles
	local short = a.short
	local count = #score.parts
	local desired = if short then 398 else 335 + count * 48
	local f, w, h = dialog(a, "점수 상세", 524, desired)
	local top = if short then 145 else 209
	local bottom = if short then 64 else 91
	local stride = (h - top - bottom) / math.max(count, 1)
	local tw = if short then 43 else math.min((w - 83) / 6, 76)
	Tile.row(f, tiles, 15, if short then 74 else 85, w - 30, tw, 7)
	for i, item in ipairs(score.parts) do
		local y = top + (i - 1) * stride
		local color = if item.value < 0 then T.rose elseif i == 1 then T.white else T.mint
		U.left(f, item.name, 30, y, w - 160, stride, if short then 16 else 18, color, T.bold)
		U.right(
			f,
			(if item.value > 0 then "+" else "") .. item.value .. "점",
			w - 125,
			y,
			95,
			stride,
			if short then 17 else 20,
			color,
			T.bold
		)
		if i ~= count then U.frame(f, 25, y + stride - 1, w - 50, 1, T.edge, 0, 0.78) end
	end
	local total = U.frame(f, 16, h - bottom + 4, w - 32, bottom - 19, T.mint, 13, 0.87)
	U.left(total, "합계", 16, 0, w - 176, bottom - 19, if short then 18 else 21, T.mint, T.bold)
	U.right(total, score.points .. "점", w - 177, 0, 126, bottom - 19, if short then 24 else 29, T.mint, T.heavy)
end

function Dialogs.history(a)
	local f, w, h = dialog(a, "라운드 기록", 625, 676)
	local m = a.data.match
	if #m.history == 0 then
		U.label(
			f,
			"첫 조합이 공개되면 기록이 여기에 표시돼요.",
			20,
			76,
			w - 40,
			h - 105,
			17,
			T.muted,
			T.font,
			nil,
			true
		)
		return
	end
	local narrow = w < 500
	local rowH = if narrow then 101 else 76
	local stride = rowH * #m.seats + 64
	local body = U.scroll(f, 14, 73, w - 28, h - 90, stride * #m.history + 4)
	local bw = w - 39
	for ix = #m.history, 1, -1 do
		local entry = m.history[ix]
		local y = (#m.history - ix) * stride
		C.caption(body, "라운드 " .. ix, 8, y + 10, 123, T.mint)
		U.right(body, Catalog.GOALS[entry.goal].text, 133, y + 7, bw - 145, 28, 15, T.gold, T.bold)
		for j, play in ipairs(entry.results) do
			local member = C.getMember(m, play.uid)
			local row = U.frame(body, 3, y + 44 + (j - 1) * rowH, bw - 6, rowH - 7, T.panel, 12)
			local c = if play.uid == Players.LocalPlayer.UserId then T.mint else T.white
			U.left(row, member.name, 12, if narrow then 3 else 6, if narrow then bw - 135 else 158, 25, 16, c, T.bold)
			local desc = if play.pattern then Catalog.PATTERNS[play.pattern].name else "패스"
			U.left(
				row,
				desc .. (if play.hit then "  •  목표" else ""),
				12,
				if narrow then 34 else 33,
				107,
				24,
				14,
				T.muted,
				T.font
			)
			Tile.row(
				row,
				play.tiles,
				if narrow then 100 else 165,
				if narrow then 35 else 9,
				bw - (if narrow then 125 else 264),
				if narrow then 36 else 37,
				4,
				{ flat = true }
			)
			U.right(row, "+" .. play.points, bw - 98, if narrow then 2 else 17, 77, 29, 19, T.gold, T.heavy)
			if play.pattern then
				I.draw(row, "info", bw - 117, if narrow then 7 else 22, 18, T.muted)
				U.hit(row, 0, 0, bw - 6, rowH - 7, function()
					a:breakdown(play, play.tiles)
				end, "점수 상세")
			end
		end
	end
end

function Dialogs.augments(a)
	local f, w, h = dialog(a, "증강 현황", 590, 612)
	local m = a.data.match
	local body = U.scroll(f, 15, 73, w - 30, h - 90, #m.seats * 247)
	local bw = w - 43
	for i, p in ipairs(m.seats) do
		local y = (i - 1) * 247
		C.avatar(body, p, 6, y + 2, 37, i)
		U.left(body, p.name, 55, y, bw - 145, 40, 18, if p.uid == a.uid then T.mint else T.white, T.bold)
		U.right(body, p.score .. "점", bw - 91, y, 88, 40, 17, T.gold, T.bold)
		if #p.picks == 0 then
			U.left(body, "아직 선택한 증강이 없어요", 13, y + 55, bw - 28, 38, 16, T.muted)
		end
		for j, key in ipairs(p.picks) do
			local row = U.frame(body, 4, y + 48 + (j - 1) * 63, bw, 58, T.panel, 12)
			local data = Catalog.AUGMENTS[key]
			local color = C.draftColor(key)
			I.draw(row, data.icon, 11, 15, 28, color)
			U.left(row, data.name, 52, 3, bw - 62, 23, 16, color, T.bold)
			U.left(row, data.text, 52, 23, bw - 62, 33, if a.tall then 13 else 14, T.white, T.font, true)
		end
	end
end

local function confirm(a, title, detail, ok, warn, callback)
	local f, w, h = dialog(a, title, 490, 274)
	U.label(f, detail, 25, 70, w - 50, 105, 18, T.white, T.font, nil, true)
	local bw = (w - 54) / 2
	U.button(f, "취소", 20, h - 78, bw, 53, "soft", function()
		a:close()
	end)
	U.button(f, ok, 34 + bw, h - 78, bw, 53, if warn then "warn" else "primary", function()
		a:close()
		callback()
	end)
end

function Dialogs.exit(a)
	local m = a.data.match
	local msg = if m.solo
		then "연습을 종료하면 현재 경기는 기록에 남지 않아요."
		else "나가면 AI가 남은 경기를 이어받아요.\n진행 중인 경기에는 다시 참가할 수 없어요."
	confirm(a, "경기에서 나갈까요?", msg, "나가기", true, function()
		a:send("leave", a.data.code)
	end)
end

function Dialogs.pass(a)
	confirm(
		a,
		"이번 라운드를 넘길까요?",
		"손패는 유지되고 이번 라운드는 0점으로 기록돼요.",
		"패스하기",
		false,
		function()
			a:send("pass")
		end
	)
end

return Dialogs
