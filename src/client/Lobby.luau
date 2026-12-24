local Players = game:GetService("Players")
local SocialService = game:GetService("SocialService")
local RunService = game:GetService("RunService")
local T = require(script.Parent.Theme)
local U = require(script.Parent.UI)
local I = require(script.Parent.Icons)
local C = require(script.Parent.Common)
local Sky = require(script.Parent.Sky)
local Lobby = {}

local function promptInvite(a)
	if a.invitePending then return end
	local key = a.data.code
	a.invitePending = true
	local player = Players.LocalPlayer
	local ok, allowed = pcall(function()
		return SocialService:CanSendGameInviteAsync(player)
	end)
	a.invitePending = false
	if a.data.screen ~= "room" or key ~= a.data.code then return end
	if ok and allowed then
		local options = Instance.new("ExperienceInviteOptions")
		options.PromptMessage = "같이 플레이할 친구를 선택하세요"
		options.LaunchData = "lumen/" .. key
		local shown = pcall(function()
			SocialService:PromptGameInvite(player, options)
		end)
		if shown then return end
	end
	a:toast("친구 초대를 열 수 없어요. 같은 서버에서 방 코드를 사용하세요", T.gold)
end

local function profile(a, x, y, w, h)
	local player = Players.LocalPlayer
	local p = a.data.profile
	local box = U.frame(a.page, x, y, w, h, T.ink, math.floor(h / 2), 0.35)
	U.stroke(box, T.edge, 0.62)
	C.avatar(box, { uid = player.UserId }, 5, 5, h - 10)
	U.left(box, player.DisplayName, h + 7, 3, w - h - 21, h * 0.5, if h < 54 then 15 else 17, T.white, T.bold)
	U.left(
		box,
		if p.loading then "기록 불러오는 중" else "최고 " .. p.high .. "점   ·   " .. p.won .. "승",
		h + 7,
		h * 0.45,
		w - h - 18,
		h * 0.47,
		if h < 54 then 12 else 14,
		T.muted,
		T.font
	)
	U.hit(box, 0, 0, w, h, function()
		a:open("profile")
	end, "내 기록")
end

local function mainActions(a, parent, x, y, w, h)
	local small = h < 218
	local gap = if small then 11 else 15
	local mainH = if small then 60 else 74
	local buttonH = if small then 50 else 60
	local size = if small then 17 else 20
	local primary = U.button(parent, "AI 연습전", x, y, w, mainH, "primary", function()
		a:open("practice")
	end, { icon = I.paint("play"), iconSize = 26, arrow = true, size = size + 3 })
	local second = U.button(parent, "멀티플레이", x, y + mainH + gap, w, buttonH, "soft", function()
		a:open("rooms")
	end, { icon = I.paint("group"), iconSize = 24, arrow = true, size = size })
	local thirdY = y + mainH + buttonH + gap * 2
	local third = U.button(parent, "4단계 튜토리얼", x, thirdY, w, buttonH - 4, "glass", function()
		a:tutorial()
	end, { icon = I.paint("guide"), iconSize = 22, size = size - 1, arrow = true })
	if a.animate then
		U.rise(primary, 0.04, 12)
		U.rise(second, 0.09, 12)
		U.rise(third, 0.14, 12)
	end
end

function Lobby.home(a)
	local p, w, h = a.page, a.w, a.h
	local compact = a.short
	local tall = a.tall
	local d = if compact then 44 else 50
	local x0 = if tall then 14 elseif compact then 24 else 52
	local y0 = if compact then 6 else 14
	profile(a, x0, y0, if tall then 212 elseif compact then 208 else 244, d + 4)
	I.button(p, "guide", w - x0 - 2 * d - 12, y0 + 1, d, function()
		a:open("guide")
	end, T.white, "조합 도감")
	I.button(p, "settings", w - x0 - d, y0 + 1, d, function()
		a:open("settings")
	end, T.white, "설정")
	if tall then
		local heroSize = math.min(w * 0.83, h * 0.394)
		local top = 69
		Sky.orrery(p, (w - heroSize) / 2, top, heroSize, heroSize * 0.93)
		local logoW = math.min(342, w - 68)
		local logoY = top + heroSize * 0.91
		C.brand(p, (w - logoW) / 2, logoY, logoW, logoW * 0.28)
		U.label(
			p,
			"타일을 잇고, 증강으로 나만의 전략을 만드세요",
			10,
			logoY + logoW * 0.28 + 5,
			w - 20,
			29,
			16,
			T.white,
			T.font
		)
		local bw = math.min(w - 54, 410)
		mainActions(a, p, (w - bw) / 2, h - 252, bw, 226)
	elseif compact then
		local x = math.floor(w * 0.084)
		local bw = math.min(342, w * 0.36)
		Sky.orrery(p, w * 0.48, 36, w * 0.49, h - 52)
		local y = (h - 330) / 2 + 17
		C.brand(p, x, y, bw, 90)
		U.left(p, "타일을 잇고, 증강으로 전략을 만드세요", x, y + 95, bw, 26, 16, T.white, T.font)
		mainActions(a, p, x, y + 138, bw, 185)
	else
		local x = math.floor(w * 0.113)
		local bw = math.min(428, w * 0.34)
		local y = (h - 502) / 2 + 4
		Sky.orrery(p, w * 0.455, h * 0.105, w * 0.52, h * 0.81)
		C.brand(p, x, y, bw, bw * 0.28)
		U.left(
			p,
			"타일을 잇고, 증강으로 나만의 전략을 만드세요",
			x + 2,
			y + 140,
			bw + 52,
			36,
			20,
			T.white,
			T.font
		)
		U.left(p, "2~4인    /    8라운드    /    동시 플레이", x + 2, y + 182, bw, 30, 16, T.muted, T.bold)
		mainActions(a, p, x, y + 250, bw, 240)
		local bottom = U.frame(p, 52, h - 47, w - 104, 1, T.edge, 0, 0.6)
		U.left(bottom, "L U M E N     /     별빛 조합전", 0, 7, 360, 30, 13, T.faint, T.bold)
		U.right(bottom, "시즌 01     ·     천문대의 밤", w - 504, 7, 400, 30, 14, T.muted, T.font)
	end
end

function Lobby.room(a)
	local p, w, h = a.page, a.w, a.h
	local members = a.data.members
	local mine = Players.LocalPlayer.UserId
	local host = mine == members[1].uid
	local ready, bots, canStart = false, 0, #members >= 2
	for i, v in ipairs(members) do
		if v.uid == mine then ready = v.ready end
		if v.bot then
			bots += 1
		end
		if i > 1 and not v.ready then canStart = false end
	end
	local compact, tall = a.short, a.tall
	C.header(a, "대기실", function()
		a:send("leave", a.data.code)
	end, { "guide", "settings" }, "같은 서버의 친구에게 방 코드를 알려 주세요")
	local areaW = if tall then w - 28 else math.min(w - 68, 1030)
	local areaH = if tall then 654 elseif compact then 350 else 548
	local area = U.frame(p, (w - areaW) / 2, math.floor((h - areaH) / 2) + (if compact then 23 else 32), areaW, areaH)
	local firstW = if tall then areaW else areaW * 0.395
	local firstH = if tall then 175 else areaH
	local secondW = if tall then areaW else areaW - firstW - 22
	local secondH = if tall then areaH - firstH - 15 else areaH
	local card = U.panel(area, 0, 0, firstW, firstH, 22, T.deep)
	local roomTitle = if a.data.private then "비공개 방" else "공개 방"
	if tall then
		C.caption(card, roomTitle, 18, 14, 166, T.mint)
		U.left(card, a.data.code, 18, 42, 213, 52, 43, T.white, T.heavy)
		U.left(card, "같은 서버에서만 입장할 수 있어요", 18, 95, firstW - 36, 28, 15, T.muted, T.font)
		U.left(card, "8라운드   •   40초   •   최대 4인", 18, 131, firstW - 32, 26, 15, T.gold, T.bold)
		if host then
			U.button(card, "공개 설정", firstW - 143, 30, 123, 46, "soft", function()
				a:send("visibility")
			end, { size = 15 })
		end
	else
		local start = if compact then 17 else 38
		local d = if compact then 65 else 111
		C.medal(card, if a.data.private then "lock" else "group", (firstW - d) / 2, start, d, T.mint)
		U.label(card, roomTitle, 0, start + d + 12, firstW, 27, 17, T.mint, T.bold)
		U.label(card, a.data.code, 5, start + d + 43, firstW - 10, 65, if compact then 45 else 55, T.white, T.heavy)
		U.label(
			card,
			"8라운드   •   40초   •   최대 4인",
			4,
			start + d + 112,
			firstW - 8,
			26,
			16,
			T.gold,
			T.bold
		)
		U.label(
			card,
			"같은 서버의 친구에게\n위 코드를 알려 주세요",
			12,
			firstH - (if compact then 121 else 179),
			firstW - 24,
			54,
			if compact then 15 else 18,
			T.muted,
			T.font,
			nil,
			true
		)
		if host then
			U.button(
				card,
				"공개 설정 변경",
				24,
				firstH - (if compact then 64 else 86),
				firstW - 48,
				if compact then 44 else 55,
				"soft",
				function()
					a:send("visibility")
				end
			)
		end
	end

	local seats = U.panel(area, if tall then 0 else firstW + 22, if tall then firstH + 15 else 0, secondW, secondH, 22)
	local pad = if compact or tall then 16 else 27
	local rowH = if compact then 47 elseif tall then 66 else 75
	local top = if compact then 50 else 64
	U.left(
		seats,
		"참가자   " .. #members .. " / 4",
		pad,
		8,
		secondW - 2 * pad,
		top - 15,
		if compact then 18 else 21,
		T.white,
		T.bold
	)
	if not RunService:IsStudio() and game.GameId > 0 and #members < 4 then
		U.button(
			seats,
			"친구 초대",
			secondW - pad - 125,
			if compact then 5 else 10,
			125,
			if compact then 35 else 41,
			"soft",
			function()
				promptInvite(a)
			end,
			{ size = 15, icon = I.paint("group"), iconSize = 19 }
		)
	end
	local stride = rowH + (if compact then 6 else 10)
	for i = 1, 4 do
		local m = members[i]
		local y = top + (i - 1) * stride
		local rw = secondW - 2 * pad
		local row = U.frame(seats, pad, y, rw, rowH, if m then T.card else T.ink, 13, if m then 0.2 else 0.48)
		if m then
			local d = rowH * 0.67
			C.avatar(row, m, 13, (rowH - d) / 2, d, i)
			U.left(
				row,
				m.name .. (if m.uid == mine then "  (나)" else ""),
				d + 25,
				0,
				rw - d - 132,
				rowH,
				if compact then 16 else 18,
				T.white,
				T.bold
			)
			local status = if i == 1 then "방장" elseif m.bot then "AI" elseif m.ready then "준비" else "대기"
			U.pill(
				row,
				status,
				rw - 92,
				(rowH - 30) / 2,
				78,
				30,
				if i == 1 then T.gold elseif m.ready then T.mint else T.muted
			)
		else
			U.label(row, "빈자리", 0, 0, rw, rowH, 16, T.faint, T.font)
		end
	end
	local bh = if compact then 45 else 55
	local by = secondH - pad - bh
	if host then
		U.button(seats, "AI +", pad, by, 68, bh, if #members < 4 then "soft" else "off", function()
			a:send("addBot")
		end, { size = 16 })
		U.button(seats, "AI −", pad + 77, by, 68, bh, if bots > 0 then "soft" else "off", function()
			a:send("removeBot")
		end, { size = 16 })
		U.button(
			seats,
			if canStart then "시작하기" else "준비 대기",
			pad + 155,
			by,
			secondW - 2 * pad - 155,
			bh,
			if canStart then "primary" else "off",
			function()
				a:send("start")
			end
		)
	else
		U.button(
			seats,
			if ready then "준비 취소" else "준비 완료",
			pad,
			by,
			secondW - pad * 2,
			bh,
			if ready then "soft" else "primary",
			function()
				a:send("ready")
			end
		)
	end
end

return Lobby
