local U = require(script.Parent.UI)
local T = require(script.Parent.Theme)
local Icons = require(script.Parent.Icons)
local Tile = {}

Tile.RATIO = 1.36

function Tile.draw(parent, tile, x, y, w, opts)
	opts = opts or {}
	local h = w * Tile.RATIO
	local outer = U.frame(parent, x, y, w, h)
	outer.Name = if tile.s == 0 then "만능" else tostring(tile.r)
	local f = U.fit(outer, 0, 0, w, h, 100, 136)
	local suit = tile.s
	local wild = suit == 0
	local skin = T.skins[opts.skin or U.skin]
	local inks = if skin.dark then T.suits elseif U.contrast then T.darkPrint else T.print
	local ink = if wild then T.print[4] else inks[suit]
	local accent = opts.accent or T.mint
	local foil = wild or tile.wild
	local small = w <= 46
	if opts.selected then U.frame(f, -5, -5, 110, 146, accent, 18) end
	if not opts.flat then U.frame(f, 1, 6, 100, 133, T.shadow, 15, 0.62) end
	U.frame(f, 0, 5, 100, 131, if foil then T.violet else skin.edge, 14)
	local face = U.frame(f, 0, 0, 100, 129, Color3.new(1, 1, 1), 14)
	if wild then
		U.new("UIGradient", face, {
			Rotation = 48,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, T.foam),
				ColorSequenceKeypoint.new(0.35, T.white),
				ColorSequenceKeypoint.new(0.68, T.dyes[4]),
				ColorSequenceKeypoint.new(1, T.dyes[3]),
			}),
		})
	else
		local flat = if skin.dark then T.ink else Color3.new(1, 1, 1)
		U.gradient(face, if U.contrast then flat else skin.top, if U.contrast then flat else skin.bottom, 80)
		if skin.dark then U.stroke(face, ink, 0.18, 1.65) end
	end
	if not small then
		local border = U.frame(f, 5, 5, 90, 119, nil, 10)
		U.stroke(border, if foil then T.violet else ink, if foil or U.contrast then 0.25 else 0.68, 1.4)
		if not wild then
			U.frame(f, 17, 2, 66, 1.6, T.white, 2, if skin.dark then 0.72 else 0.18)
			U.frame(f, 17, 131, 66, 1.5, T.white, 2, 0.61)
		end
	end
	if wild then
		Icons.draw(f, "diamond", 17, 21, 66, ink)
		U.spark(f, 77, 26, 15, T.teal)
		U.spark(f, 19, 75, 11, T.print[3])
		U.label(f, "만능", 4, 88, 92, 30, if small then 28 else 21, ink, T.bold)
	else
		if not small then
			U.dot(f, 15, 15, 5, ink, 0.32)
			U.dot(f, 85, 114, 5, ink, 0.32)
		end
		U.label(f, tostring(tile.r), 0, if small then -3 else 0, 100, 87, if small then 79 else 75, ink, T.heavy)
		Icons.draw(f, suit, if small then 32 else 34, if small then 82 else 83, if small then 36 else 32, ink)
		if tile.wild then
			U.diamond(f, 81, 18, 22, T.violet)
			U.spark(f, 81, 18, 20, T.white)
		end
	end
	if opts.hero then
		U.frame(f, 10, 3, 80, 1.8, T.white, 1)
		U.spark(f, 84, 14, 13, ink, 0.17)
	end
	if opts.rotation then outer.Rotation = opts.rotation end
	return outer
end

function Tile.slot(parent, x, y, w, accent)
	local h = Tile.RATIO * w
	local f = U.frame(parent, x, y, w, h, T.ink, math.max(6, w * 0.14), 0.52)
	U.stroke(f, accent or T.edge, if accent then 0.26 else 0.6, 1.1)
	U.diamond(f, w / 2, h / 2, w * 0.13, accent or T.edge, 0.62)
	return f
end

function Tile.row(parent, tiles, x, y, w, tileW, gap, options)
	gap = gap or 6
	local tw = math.min(tileW, (w - (#tiles - 1) * gap) / math.max(1, #tiles))
	local left = x + (w - (#tiles * tw + (#tiles - 1) * gap)) / 2
	local entries = {}
	for index, t in ipairs(tiles) do
		entries[index] = Tile.draw(parent, t, left + (index - 1) * (tw + gap), y, tw, options)
	end
	return entries
end

return Tile
