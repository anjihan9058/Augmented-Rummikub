-- A small offline loading screen while the rest of the place replicates.
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local gui = player:WaitForChild("PlayerGui")
if player:GetAttribute("LumenLoaded") then return end

local screen = Instance.new("ScreenGui")
screen.Name = "LumenWelcome"
screen.DisplayOrder = 100
screen.IgnoreGuiInset = true
screen.ScreenInsets = Enum.ScreenInsets.None
screen.ResetOnSpawn = false
local base = Instance.new("Frame")
base.Size = UDim2.fromScale(1, 1)
base.BorderSizePixel = 0
base.BackgroundColor3 = Color3.new(1, 1, 1)
base.Parent = screen
local gradient = Instance.new("UIGradient")
gradient.Rotation = 75
gradient.Color = ColorSequence.new(Color3.fromHex("050E26"), Color3.fromHex("19335A"))
gradient.Parent = base

local function centered(kind, x, y, w, h)
	local obj = Instance.new(kind)
	obj.AnchorPoint = Vector2.new(0.5, 0.5)
	obj.Position = UDim2.new(0.5, x, 0.5, y)
	obj.Size = UDim2.fromOffset(w, h)
	obj.BackgroundTransparency = 1
	obj.BorderSizePixel = 0
	obj.Parent = base
	return obj
end

local logo = centered("TextLabel", 0, 4, 285, 60)
logo.Font = Enum.Font.GothamBlack
logo.TextSize = 41
logo.TextColor3 = Color3.fromHex("E5FFF6")
logo.Text = "L U M E N"
local note = centered("TextLabel", 0, 63, 315, 47)
note.TextColor3 = Color3.fromHex("C0D9F8")
note.Font = Enum.Font.GothamMedium
note.TextSize = 16
note.TextWrapped = true
note.Text = "별빛을 모으는 중"
local icon = centered("Frame", 0, -60, 37, 37)
icon.Rotation = 45
local edge = Instance.new("UIStroke")
edge.Color = Color3.fromHex("FFCF80")
edge.Thickness = 2.5
edge.Parent = icon
local jewel = centered("Frame", 0, -60, 16, 16)
jewel.BackgroundColor3 = Color3.fromHex("85FFE2")
jewel.BackgroundTransparency = 0
jewel.Rotation = 45

screen.Parent = gui
ReplicatedFirst:RemoveDefaultLoadingScreen()
TweenService:Create(icon, TweenInfo.new(3, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { Rotation = 405 })
	:Play()
TweenService:Create(
	jewel,
	TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
	{ Size = UDim2.fromOffset(22, 22) }
):Play()
local started = os.clock()
while not player:GetAttribute("LumenLoaded") do
	if os.clock() - started > 18 then
		note.Text = "연결이 평소보다 오래 걸리고 있어요.\n네트워크 상태를 확인해 주세요."
	end
	task.wait(0.12)
end
screen:Destroy()
