local Catalog = require(game:GetService("ReplicatedStorage").Lumen.Catalog)
local Training = {}

-- The tutorial is local. No scores, room changes or profile writes are sent.
local lessons = {
	{
		title = "궤도",
		task = "파란 물결 4, 5, 6을 선택하세요",
		goal = 2,
		target = "line",
		cards = { 24, 25, 26, 12, 18, 33, 42, 49 },
	},
	{
		title = "성단",
		task = "문양이 다른 숫자 8을 3장 선택하세요",
		goal = 1,
		target = "star",
		cards = { 18, 38, 48, 13, 27, 35, 41, 24 },
	},
	{
		title = "쌍성",
		task = "숫자 3과 7을 두 장씩 선택하세요",
		goal = 5,
		target = "twin",
		cards = { 13, 23, 37, 47, 19, 36, 25, 42 },
	},
	{
		title = "만능 타일",
		task = "달 6, 달 8, 만능으로 궤도를 완성하세요",
		goal = 4,
		target = "line",
		cards = { 46, 48, 0, 12, 14, 23, 29, 35 },
		key = "trail",
	},
}

function Training.load(a, index, score)
	local spec = lessons[index]
	local hand, aug, picks = {}, {}, {}
	for id, num in ipairs(spec.cards) do
		hand[id] = { id = id, s = math.floor(num / 10), r = num % 10 }
	end
	if spec.key then
		aug[spec.key] = true
		table.insert(picks, spec.key)
	end
	local m = {
		phase = "play",
		stage = index,
		serial = -1,
		round = index,
		deadline = 0,
		solo = true,
		hand = hand,
		ctx = { goal = spec.goal, aug = aug, used = 0 },
		history = {},
		seats = { { uid = a.uid, name = "나", score = score or 0, picks = picks } },
		lesson = spec,
		total = #lessons,
	}
	a.training = true
	a.data = { screen = "game", match = m }
	a.selection = {}

	a:close()
	a:render(true)
end

function Training.correct(m, tiles, result)
	if not result or result.pattern ~= m.lesson.target then return false end
	for _, tile in ipairs(tiles) do
		if tile.id > 3 and not (m.stage == 3 and tile.id == 4) then return false end
	end
	return true
end

function Training.next(a, tiles, result)
	local m = a.data.match
	if not Training.correct(m, tiles, result) then
		a:toast(m.lesson.task)
		return
	end
	local score = m.seats[1].score + result.points
	if m.stage == #lessons then
		a:homeFromTraining()
		a:open("practice")
		a:toast("연습 완료!   " .. score .. "점   •   AI와 겨뤄 보세요")
	else
		Training.load(a, m.stage + 1, score)
		a:toast(Catalog.PATTERNS[result.pattern].name .. " 완성!   +" .. result.points .. "점")
	end
end

return Training
