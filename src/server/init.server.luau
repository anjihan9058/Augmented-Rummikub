local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Lumen")
local Catalog = require(Shared.Catalog)
local Match = require(script.Match)
local Profiles = require(script.Profiles)

Players.CharacterAutoLoads = false
local wire = Instance.new("RemoteEvent")
wire.Name = "TableEvent"

local rooms, joined, clients, limits = {}, {}, {}, {}
local invitations = {}
local sequence, serial = 0, 0
local rng = Random.new()
local alphabet = "23456789ABCDEFGHJKLMNPQRSTUVWXYZ"
local botNames = { "루나", "솔", "아리" }

local function code()
	local key
	repeat
		key = ""
		for _ = 1, 5 do
			local index = rng:NextInteger(1, #alphabet)
			key ..= string.sub(alphabet, index, index)
		end
	until not rooms[key]
	return key
end

local function publicRooms()
	local list = {}
	for _, room in pairs(rooms) do
		if not room.private and not room.match and #room.members < Catalog.MAX_SEATS then
			table.insert(list, {
				code = room.code,
				host = room.members[1].name,
				count = #room.members,
				order = room.order,
			})
		end
	end
	table.sort(list, function(a, b)
		return a.order < b.order
	end)
	return list
end

local function send(player)
	if not player or not player.Parent or not clients[player] then return end
	local room = joined[player]
	local msg = { profile = Profiles.view(player), screen = "home" }
	if room then
		msg.code = room.code
		msg.private = room.private
		if room.match then
			msg.screen = "game"
			msg.match = room.match:view(player.UserId)
		else
			msg.screen = "room"
			msg.members = room.members
		end
	else
		msg.rooms = publicRooms()
		local invite = invitations[player]
		if invite then
			local target = rooms[invite]
			if target and not target.match and #target.members < Catalog.MAX_SEATS then
				msg.invite = { code = invite, host = target.members[1].name }
			else
				msg.expiredInvite = true
			end
			invitations[player] = nil
		end
	end
	wire:FireClient(player, "state", msg)
end

local function broadcast(room)
	for player, current in pairs(joined) do
		if current == room then send(player) end
	end
end

local function updateLobby()
	for player in pairs(clients) do
		if not joined[player] then send(player) end
	end
end

local function reject(player, reason)
	if player.Parent then wire:FireClient(player, "error", reason) end
end

local function takeSeat(room, player)
	joined[player] = room
	table.insert(room.members, { uid = player.UserId, name = player.DisplayName, ready = false })
end

local function addBot(room)
	-- Studio local servers can use small negative IDs for their test players.
	local id = 1
	while id <= #botNames do
		local used = false
		for _, m in ipairs(room.members) do
			if m.uid == -10000 - id then used = true end
		end
		if not used then break end
		id += 1
	end
	table.insert(room.members, { uid = -10000 - id, name = botNames[id], bot = true, ready = true })
end

local function newRoom(player, private)
	sequence += 1
	local room = { code = code(), private = private, members = {}, order = sequence, level = 2 }
	rooms[room.code] = room
	takeSeat(room, player)
	return room
end

local function start(room)
	serial += 1
	local humans = 0
	for _, member in ipairs(room.members) do
		if not member.bot then
			humans += 1
		end
	end
	room.match = Match.new(room.members, humans == 1, room.level, serial)
	room.saved = false
	broadcast(room)
	updateLobby()
end

local function complete(room)
	if room.saved or room.match.phase ~= "finish" then return end
	room.saved = true
	local best = 0
	for _, p in ipairs(room.match.players) do
		best = math.max(best, p.score)
	end
	for player, current in pairs(joined) do
		if room == current then
			local seat = room.match.lookup[player.UserId]
			Profiles.record(player, seat, seat.score == best)
		end
	end
end

local function replayIfReady(room)
	if not room.match or room.match.phase ~= "finish" then return false end
	for _, player in ipairs(room.match.players) do
		if not player.bot and not player.ready then return false end
	end
	start(room)
	return true
end

local function leave(player)
	local room = joined[player]
	if not room then return end
	joined[player] = nil
	local humans = 0
	for index = #room.members, 1, -1 do
		local member = room.members[index]
		if member.uid == player.UserId then
			table.remove(room.members, index)
		elseif not member.bot then
			humans += 1
		end
	end
	if humans == 0 then
		rooms[room.code] = nil
	else
		if room.match then
			local seat = room.match.lookup[player.UserId]
			seat.bot = true
			seat.thinkAt = workspace:GetServerTimeNow()
			if room.match.phase ~= "finish" then seat.name = "대타 AI" end
			-- Keep the number of seats stable on a rematch.
			addBot(room)
		end
		if room.members[1].bot then
			for i, m in ipairs(room.members) do
				if not m.bot then
					table.remove(room.members, i)
					table.insert(room.members, 1, m)
					break
				end
			end
		end
		if not replayIfReady(room) then broadcast(room) end
	end
	updateLobby()
end

local function lobby(player, action, data)
	if action == "practice" then
		local room = newRoom(player, true)
		room.level = if data == 1 or data == 3 then data else 2
		addBot(room)
		start(room)
		return
	end
	local room
	if action == "create" then
		room = newRoom(player, data == true)
	elseif action == "join" or action == "quick" then
		if action == "quick" then
			local list = publicRooms()
			if not list[1] then
				room = newRoom(player, false)
			else
				room = rooms[list[1].code]
			end
		elseif type(data) == "string" and #data <= 8 then
			room = rooms[data:upper()]
		end
		if not room then return "이 서버에서 방을 찾을 수 없어요" end
		if room.match then return "이미 시작한 경기예요" end
		if #room.members >= Catalog.MAX_SEATS then return "빈자리가 없어요" end
		if not joined[player] then takeSeat(room, player) end
	else
		return "먼저 방에 참가하세요"
	end
	broadcast(room)
	updateLobby()
end

local function waiting(player, room, action)
	local host = room.members[1].uid == player.UserId
	if action == "ready" and not host then
		for _, m in ipairs(room.members) do
			if m.uid == player.UserId then m.ready = not m.ready end
		end
	elseif not host then
		return "방장만 할 수 있어요"
	elseif action == "start" then
		if #room.members < 2 then return "다른 플레이어나 AI가 필요해요" end
		for i, m in ipairs(room.members) do
			if i > 1 and not m.ready then return "모두 준비하면 시작할 수 있어요" end
		end
		start(room)
		return
	elseif action == "addBot" then
		if #room.members >= Catalog.MAX_SEATS then return "빈자리가 없어요" end
		addBot(room)
	elseif action == "removeBot" then
		for i = #room.members, 2, -1 do
			if room.members[i].bot then
				table.remove(room.members, i)
				break
			end
		end
	elseif action == "visibility" then
		room.private = not room.private
	else
		return "대기실 상태가 변경됐어요"
	end
	broadcast(room)
	updateLobby()
end

local function handle(player, action, data, stage, matchId)
	if action == "sync" then
		clients[player] = true
		send(player)
		return
	end
	if not clients[player] then return end
	if action == "preference" then
		Profiles.preference(player, data)
		return
	end
	local room = joined[player]
	if action == "leave" then
		if room and data == room.code then
			leave(player)
		else
			send(player)
		end
		return
	end
	if not room then return lobby(player, action, data) end
	if not room.match then return waiting(player, room, action) end
	local match = room.match
	if matchId ~= match.serial or stage ~= match.stage then return "경기가 다음 단계로 넘어갔어요" end
	if match.phase == "finish" and action == "replay" then
		local seat = match.lookup[player.UserId]
		seat.ready = not seat.ready
		if not replayIfReady(room) then broadcast(room) end
		return
	end
	local err = match:action(player.UserId, stage, action, data)
	if err then return err end
	match:tick()
	complete(room)
	broadcast(room)
end

wire.OnServerEvent:Connect(function(player, action, data, stage, matchId)
	if type(action) ~= "string" or #action > 16 then return end
	local now = os.clock()
	local bucket = limits[player] or { tokens = 14, last = now }
	limits[player] = bucket
	bucket.tokens = math.min(14, bucket.tokens + (now - bucket.last) * 6)
	bucket.last = now
	if bucket.tokens < 1 then return end
	bucket.tokens -= 1
	local reason = handle(player, action, data, stage, matchId)
	if reason then reject(player, reason) end
end)

local function connected(player)
	-- LaunchData suggests a room only. Joining still uses the normal checks.
	local ok, info = pcall(function()
		return player:GetJoinData()
	end)
	if ok and info and type(info.LaunchData) == "string" then
		invitations[player] = info.LaunchData:match("^lumen/([A-Z2-9][A-Z2-9][A-Z2-9][A-Z2-9][A-Z2-9])$")
	end
	Profiles.open(player, send)
end

Players.PlayerAdded:Connect(connected)
Players.PlayerRemoving:Connect(function(player)
	invitations[player] = nil
	clients[player], limits[player] = nil, nil
	leave(player)
	Profiles.close(player)
end)
for _, player in ipairs(Players:GetPlayers()) do
	connected(player)
end
wire.Parent = Shared

task.spawn(function()
	while true do
		task.wait(0.2)
		for _, room in pairs(rooms) do
			local match = room.match
			if match and match:tick() then
				complete(room)
				broadcast(room)
			end
		end
	end
end)
