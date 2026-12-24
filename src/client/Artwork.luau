local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AssetService = game:GetService("AssetService")
local U = require(script.Parent.UI)

local Artwork = {}
local cache = {}
local sizes = { Orrery = Vector2.new(768, 768), Aurora = Vector2.new(1024, 576) }

-- The source PNG is packaged as a single RGBA texture split into short
-- strings for Studio. Keep the decorative scene usable on low-memory clients.
local function import(key)
	local encoding = game:GetService("EncodingService")
	local model = ReplicatedStorage:FindFirstChild(key)
	local size = sizes[key]
	if not model or model.Value ~= size.X then return end
	local parts = {}
	for i = 1, #model:GetChildren() do
		parts[i] = model[tostring(i)].Value
	end
	local packed = encoding:Base64Decode(buffer.fromstring(table.concat(parts)))
	local rgba = encoding:DecompressBuffer(packed, Enum.CompressionAlgorithm.Zstd)
	if buffer.len(rgba) ~= size.X * size.Y * 4 then return end
	local img = AssetService:CreateEditableImage({ Size = size })
	if not img then return end
	img:WritePixelsBuffer(Vector2.zero, size, rgba)
	return img
end

local function place(parent, key, props)
	if cache[key] == nil then
		local ok, texture = pcall(import, key)
		cache[key] = ok and texture or false
	end
	if not cache[key] then return nil end
	local ok, label = pcall(function()
		props.BackgroundTransparency = 1
		props.ImageContent = Content.fromObject(cache[key])
		return U.new("ImageLabel", parent, props)
	end)
	if ok then return label end
	return nil
end

function Artwork.place(parent, x, y, size)
	return place(parent, "Orrery", {
		Name = "황금 천구",
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(size, size),
		ScaleType = Enum.ScaleType.Fit,
	})
end

function Artwork.sky(parent)
	return place(parent, "Aurora", {
		Name = "천문대",
		Size = UDim2.fromScale(1, 1),
		ScaleType = Enum.ScaleType.Crop,
	})
end

return Artwork
