-- Public game data. Suits and ranks are resolved on the server.
local Catalog = {
	ROUNDS = 8,
	HAND = 12,
	MAX_PLAY = 6,
	TURN_SECONDS = 40,
	DRAFT_SECONDS = 25,
	REVEAL_SECONDS = 7,
	MAX_SEATS = 4,
	DRAFT_AT = { [1] = 1, [4] = 2, [7] = 3 },
	SUITS = { "태양", "물결", "꽃잎", "달" },
	PATTERNS = {
		line = {
			name = "궤도",
			help = "같은 문양의 연속된 숫자 3~6개",
			score = "14점부터 · 한 장마다 +8",
		},
		star = { name = "성단", help = "문양이 다른 같은 숫자 3~4개", score = "3장 16점 · 4장 27점" },
		twin = {
			name = "쌍성",
			help = "숫자가 다른 두 쌍 · 각 쌍은 서로 다른 문양",
			score = "4장 12점",
		},
	},
	-- Each draft has one specialist, one flexible scoring effect and one utility.
	AUGMENTS = {
		trail = { name = "유성우", icon = "comet", text = "궤도를 만들면 7점 추가", short = "궤도 +7" },
		nova = { name = "초신성", icon = "star", text = "성단을 만들면 8점 추가", short = "성단 +8" },
		mirror = { name = "이중성", icon = "twin", text = "쌍성을 만들면 6점 추가", short = "쌍성 +6" },
		zenith = {
			name = "천정의 빛",
			icon = "crest",
			text = "5장 이상으로 조합하면 13점 추가",
			short = "5장 이상 +13",
		},
		eclipse = {
			name = "일식",
			icon = "moon",
			text = "1 또는 9를 포함하면 5점 추가",
			short = "1 또는 9 · +5",
		},
		spectrum = {
			name = "빛의 산란",
			icon = "prism",
			text = "문양을 3종 이상 쓰면 6점 추가",
			short = "3문양 이상 +6",
		},
		pulse = {
			name = "맥동",
			icon = "pulse",
			text = "직전 라운드와 다른 조합을 내면 6점 추가",
			short = "조합 변경 +6",
		},
		gravity = {
			name = "중력장",
			icon = "orbit",
			text = "정확히 4장으로 조합하면 5점 추가",
			short = "4장 +5",
		},
		focus = {
			name = "고요한 밤",
			icon = "target",
			text = "교환 없이 조합하면 4점 추가",
			short = "무교환 +4",
		},
		compass = {
			name = "북극성",
			icon = "compass",
			text = "라운드 목표를 달성하면 6점 더 획득",
			short = "목표 달성 +6",
		},
		cache = {
			name = "별의 창고",
			icon = "stack",
			text = "지금부터 손패를 2장 더 보유",
			short = "손패 +2",
		},
		shift = {
			name = "시간 굴절",
			icon = "swap",
			text = "매 라운드 교환 기회 1회 추가 • 교환 후 조합하면 3점 추가",
			short = "교환 +1회 · +3점",
		},
		prism = {
			name = "프리즘",
			icon = "diamond",
			text = "라운드마다 만능 타일을 최소 1장 보유",
			short = "만능 타일 보장",
		},
		flare = {
			name = "섬광",
			icon = "sun",
			text = "즉시 10점 획득 • 이후 매 조합에 2점 추가",
			short = "즉시 +10 · 매번 +2",
		},
	},
	POOLS = {
		{ "trail", "nova", "mirror", "zenith" },
		{ "eclipse", "spectrum", "pulse", "gravity", "focus", "compass" },
		{ "cache", "shift", "prism", "flare" },
	},
	GOALS = {
		{ name = "한낮", text = "태양을 포함해 조합", suit = 1 },
		{ name = "밀물", text = "물결을 포함해 조합", suit = 2 },
		{ name = "개화", text = "꽃잎을 포함해 조합", suit = 3 },
		{ name = "월광", text = "달을 포함해 조합", suit = 4 },
		{ name = "긴 여정", text = "4장 이상으로 조합", minSize = 4 },
		{ name = "별의 심장", text = "숫자 5를 포함해 조합", rank = 5 },
		{ name = "새벽", text = "숫자 1~3 중 하나 포함", low = true },
		{ name = "황혼", text = "숫자 7~9 중 하나 포함", high = true },
		{ name = "은하수", text = "숫자의 합 20 이상", total = 20 },
		{ name = "순수한 빛", text = "만능 타일 없이 조합", pure = true },
	},
	GOAL_POINTS = 5,
}

return table.freeze(Catalog)
