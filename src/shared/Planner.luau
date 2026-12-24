-- Enumerate only combinations which could be legal. Equivalent physical
-- copies share one candidate, so cycling hints never repeats the same move.
local Rules = require(script.Parent.Rules)
local Planner = {}

function Planner.moves(hand, context)
	local byRank, bySuit, wild = {}, {}, nil
	for r = 1, 9 do
		byRank[r] = {}
	end
	for s = 1, 4 do
		bySuit[s] = {}
	end
	for _, tile in ipairs(hand) do
		local r, s = tile.r, tile.s
		if s == 0 then
			wild = wild or tile
		elseif not byRank[r][s] then
			byRank[r][s] = tile
			bySuit[s][r] = tile
		end
	end

	local found, seen = {}, {}
	local function offer(tiles)
		local ids = {}
		for _, tile in ipairs(tiles) do
			table.insert(ids, tile.id)
		end
		table.sort(ids)
		local key = table.concat(ids, ",")
		if seen[key] then return end
		seen[key] = true
		local result = Rules.evaluate(tiles, context)
		if result then table.insert(found, { tiles = tiles, result = result, key = key }) end
	end

	for _, suit in ipairs(bySuit) do
		for first = 1, 7 do
			local row, missing = {}, false
			for r = first, math.min(9, first + 5) do
				if suit[r] then
					table.insert(row, suit[r])
				elseif wild and not missing then
					table.insert(row, wild)
					missing = true
				else
					break
				end
				if #row >= 3 then
					offer(table.clone(row))
					if wild and not missing then
						-- A player may pin a prism to preserve a natural tile for later.
						for j = 1, #row do
							local variant = table.clone(row)
							variant[j] = wild
							offer(variant)
						end
					end
				end
			end
		end
	end

	local pairsByRank, singles = {}, {}
	for r, rank in ipairs(byRank) do
		local options = {}
		for s = 1, 4 do
			if rank[s] then
				table.insert(options, rank[s])
				table.insert(singles, rank[s])
			end
		end
		pairsByRank[r] = {}
		for i = 1, #options do
			for j = i + 1, #options do
				local a, b = options[i], options[j]
				table.insert(pairsByRank[r], { a, b })
				if wild then offer({ a, b, wild }) end
				for k = j + 1, #options do
					local c = options[k]
					offer({ a, b, c })
					if wild then offer({ a, b, c, wild }) end
				end
			end
		end
		if #options == 4 then offer(options) end
	end
	for r, duos in ipairs(pairsByRank) do
		for _, duo in ipairs(duos) do
			for other = r + 1, 9 do
				for _, pair in ipairs(pairsByRank[other]) do
					offer({ duo[1], duo[2], pair[1], pair[2] })
				end
			end
			if wild then
				for _, tile in ipairs(singles) do
					if tile.r ~= r then offer({ duo[1], duo[2], tile, wild }) end
				end
			end
		end
	end

	table.sort(found, function(a, b)
		local x, y = a.result, b.result
		if x.points ~= y.points then return x.points > y.points end
		if (x.wild ~= nil) ~= (y.wild ~= nil) then return x.wild == nil end
		if #a.tiles ~= #b.tiles then return #a.tiles < #b.tiles end
		return a.key < b.key
	end)
	return found
end

-- Find completions for a partial selection. A player can choose either
-- physical copy of a matching face without losing it when hinting.
function Planner.extensions(moves, selected)
	local pinned, options, eligible = {}, {}, {}
	for _, tile in ipairs(selected) do
		local face = tile.s * 10 + tile.r
		if pinned[face] then return options, eligible end
		pinned[face] = tile
	end
	for _, move in ipairs(moves) do
		if #move.tiles <= #selected then continue end
		local count, tiles, faces = 0, {}, {}
		for i, tile in ipairs(move.tiles) do
			local face = tile.s * 10 + tile.r
			if pinned[face] then
				tiles[i] = pinned[face]
				count += 1
			else
				tiles[i] = tile
				table.insert(faces, face)
			end
		end
		if count == #selected then
			table.insert(options, { tiles = tiles, result = move.result })
			for _, face in ipairs(faces) do
				eligible[face] = true
			end
		end
	end
	return options, eligible
end

-- Preserve a good move while looking for better tiles. Break up exact
-- duplicates first, then isolated ranks which are far from other tiles.
function Planner.discards(hand, move, limit)
	local keep, candidates = {}, {}
	for _, t in ipairs(if move then move.tiles else {}) do
		keep[t.id] = true
	end
	for _, tile in ipairs(hand) do
		if keep[tile.id] or tile.s == 0 then continue end
		local potential = 0
		for _, t in ipairs(hand) do
			if tile.id == t.id then continue end
			if tile.r == t.r then
				potential += if tile.s == t.s then -10 else 2
			elseif tile.s == t.s and math.abs(tile.r - t.r) <= 2 then
				potential += 1
			end
		end
		table.insert(candidates, { id = tile.id, potential = potential })
	end
	table.sort(candidates, function(a, b)
		if a.potential == b.potential then return a.id < b.id end
		return a.potential < b.potential
	end)
	local ids = {}
	for i = 1, math.min(limit, #candidates) do
		ids[i] = candidates[i].id
	end
	return ids
end

return Planner
