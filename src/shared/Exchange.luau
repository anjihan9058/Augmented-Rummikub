-- A previous play is a template, not a contested resource. Two simultaneous
-- players may copy the same face. A resolved prism copies its printed value.
local Planner = require(script.Parent.Planner)
local Exchange = {}

function Exchange.sources(previous, uid)
	local out = {}
	if not previous then return out end
	for _, play in ipairs(previous.results) do
		if play.uid ~= uid and #play.tiles > 0 then table.insert(out, play) end
	end
	return out
end

function Exchange.lookup(previous, uid, owner, index)
	if type(owner) ~= "number" or type(index) ~= "number" or index % 1 ~= 0 or index < 1 or index > 6 then
		return nil
	end
	for _, play in ipairs(Exchange.sources(previous, uid)) do
		if play.uid == owner then return play.tiles[index] end
	end
end

function Exchange.preview(hand, ctx, discardId, face)
	local trial = table.clone(hand)
	for i, tile in ipairs(trial) do
		if tile.id == discardId then
			trial[i] = { id = -1, r = face.r, s = face.s }
			local after = table.clone(ctx)
			after.used += 1
			return Planner.moves(trial, after)[1]
		end
	end
end

function Exchange.bestCopy(previous, p, ctx)
	local seen = {}
	local after = table.clone(ctx)
	after.used += 1
	local best
	for _, play in ipairs(Exchange.sources(previous, p.uid)) do
		for i, face in ipairs(play.tiles) do
			local tag = face.s * 10 + face.r
			if seen[tag] then continue end
			seen[tag] = true
			local hand = table.clone(p.hand)
			table.insert(hand, { id = -1, r = face.r, s = face.s })
			local move = Planner.moves(hand, after)[1]
			if move and (not best or move.result.points > best.points) then
				local used = false
				for _, t in ipairs(move.tiles) do
					if t.id == -1 then
						used = true
						break
					end
				end
				if not used then continue end
				local discard = Planner.discards(p.hand, move, 1)[1]
				if discard then best = { id = discard, owner = play.uid, index = i, points = move.result.points } end
			end
		end
	end
	return best
end

return Exchange
