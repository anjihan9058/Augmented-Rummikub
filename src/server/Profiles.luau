local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")

-- An unpublished Studio place should be playable without enabling API access.
local store = if not RunService:IsStudio() and game.GameId > 0
	then DataStoreService:GetDataStore("LumenCareerV1")
	else nil
local sessions = {}
local Profiles = {}
local flags = { motion = true, contrast = true, hints = true }

local function allowed(key, value)
	if type(key) ~= "string" then return false end
	if flags[key] then return type(value) == "boolean" end
	local cap = if key == "skin" then 4 elseif key == "sort" then 3 else 0
	return type(value) == "number" and value >= 1 and value <= cap and value % 1 == 0
end

local function dirty(session)
	return session.pending.played > 0 or next(session.pending.settings or {}) ~= nil
end

local function empty()
	return { played = 0, won = 0, high = 0, peak = 0, goals = 0 }
end

local function merge(base, add)
	local result = empty()
	for key in pairs(result) do
		local prev = if type(base) == "table" and type(base[key]) == "number" then base[key] else 0
		if key == "high" or key == "peak" then
			result[key] = math.max(prev, add[key])
		else
			result[key] = prev + add[key]
		end
	end
	result.settings = {}
	local function copySettings(values)
		if type(values) ~= "table" or type(values.settings) ~= "table" then return end
		for k, v in pairs(values.settings) do
			if allowed(k, v) then result.settings[k] = v end
		end
	end
	copySettings(base)
	copySettings(add)
	return result
end

local function release(session)
	if session.left and sessions[session.player] == session then sessions[session.player] = nil end
end

local function flush(session)
	if not store or session.saving or session.loading or not dirty(session) then return end
	session.saving = true
	task.spawn(function()
		while dirty(session) do
			local batch = session.pending
			local request = game:GetService("HttpService"):GenerateGUID(false)
			local ok, saved
			for attempt = 1, 3 do
				ok, saved = pcall(function()
					return store:UpdateAsync(session.key, function(old)
						if type(old) == "table" and old.lastUpdate == request then return old end
						local nextValue = merge(old, batch)
						nextValue.lastUpdate = request
						return nextValue
					end)
				end)
				if ok then break end
				task.wait(attempt * 1.5)
			end
			if not ok then
				session.failed = true
				warn("Lumen: career save unavailable for user", session.player.UserId)
				break
			end
			local remaining = session.pending
			session.base = saved
			session.pending = empty()
			for _, key in ipairs({ "played", "won", "goals" }) do
				session.pending[key] = remaining[key] - batch[key]
			end
			if session.pending.played > 0 then
				session.pending.high, session.pending.peak = remaining.high, remaining.peak
			end
			session.pending.settings = {}
			for key, value in pairs(remaining.settings or {}) do
				if not batch.settings or batch.settings[key] ~= value then session.pending.settings[key] = value end
			end
			session.failed = false
		end
		session.saving = false
		if session.player.Parent then session.notify(session.player) end
		release(session)
	end)
end

-- Only the changed key is sent. A slow initial read never overwrites
-- another setting made by the player while the lobby was loading.
function Profiles.preference(player, value)
	local session = sessions[player]
	if not session or type(value) ~= "table" or not allowed(value.key, value.value) then return end
	local delta = empty()
	delta.settings = { [value.key] = value.value }
	session.pending = merge(session.pending, delta)
	if not store or session.queued then return end
	session.queued = true
	task.delay(8, function()
		session.queued = false
		if sessions[player] == session then flush(session) end
	end)
end

function Profiles.open(player, notify)
	local session = {
		player = player,
		key = "user_" .. player.UserId,
		notify = notify,
		base = empty(),
		pending = empty(),
		loading = store ~= nil,
	}
	sessions[player] = session
	if not store then return end
	task.spawn(function()
		local ok, value = pcall(function()
			return store:GetAsync(session.key)
		end)
		if ok then session.base = merge(value, empty()) end
		session.failed, session.loading = not ok, false
		if player.Parent then notify(player) end
		flush(session)
		if not session.saving then release(session) end
	end)
end

function Profiles.view(player)
	local session = sessions[player]
	if not session then return empty() end
	local data = merge(session.base, session.pending)
	data.localOnly = not store or session.failed == true
	data.loading = session.loading
	data.saving = session.saving or session.pending.played > 0 and store ~= nil
	return data
end

function Profiles.record(player, p, won)
	local session = sessions[player]
	if not session then return end
	session.pending = merge(session.pending, {
		played = 1,
		won = if won then 1 else 0,
		high = p.score,
		peak = p.peak,
		goals = p.goals,
	})
	flush(session)
end

function Profiles.close(player)
	local session = sessions[player]
	if not session then return end
	session.left = true
	flush(session)
	if not session.saving and not session.loading then release(session) end
end

if store then
	game:BindToClose(function()
		local stop = os.clock() + 24
		for _, session in pairs(sessions) do
			flush(session)
		end
		repeat
			local saving = false
			for _, s in pairs(sessions) do
				if s.saving or (s.loading and dirty(s)) then saving = true end
			end
			if not saving then break end
			task.wait(0.2)
		until os.clock() > stop
	end)
end

return Profiles
