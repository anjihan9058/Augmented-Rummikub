local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Lumen")

local U = require(script.UI)
local T = require(script.Theme)
local Tile = require(script.Tile)
local Sky = require(script.Sky)
local Lobby = require(script.Lobby)
local Dialogs = require(script.Dialogs)
local Rounds = require(script.Rounds)
local Board = require(script.Board)
local Training = require(script.Training)
local I = require(script.Icons)

local player = Players.LocalPlayer
local gui = player:WaitForChild("PlayerGui")
local xy = UDim2.fromOffset
local V2 = Vector2.new

local function makeGui(name, displayOrder, full)
	return U.new("ScreenGui", gui, {
		Name = name,
		ResetOnSpawn = false,
		DisplayOrder = displayOrder,
		AutoLocalize = false,
		ScreenInsets = if full then Enum.ScreenInsets.None else Enum.ScreenInsets.CoreUISafeInsets,
		SafeAreaCompatibility = Enum.SafeAreaCompatibility.None,
		ClipToDeviceSafeArea = not full,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
end

local bg = makeGui("LumenSky", 1, true)
local screen = makeGui("Lumen", 3, false)
local sky = U.full(bg, T.ink)
local tint = U.full(bg, T.ink, 0.65, 2)
local safe = U.full(screen)
local stage = U.frame(safe, 0, 0, 1240, 768)
stage.Name = "Stage"
stage.AnchorPoint = V2(0.5, 0.5)
stage.Position = UDim2.fromScale(0.5, 0.5)
local zoom = U.new("UIScale", stage, { Scale = 1 })

local A = {
	uid = player.UserId,
	settings = { motion = true, contrast = false, hints = true, skin = 1 },
	changed = {},
	w = 1240,
	h = 768,
	scale = 1,
	sort = 1,
	selection = {},
	training = false,
	page = U.full(stage, nil, nil, 1),
	fx = U.full(stage, nil, nil, 3),
	overlay = U.full(stage, nil, nil, 4),
	notices = U.full(stage, nil, nil, 7),
	dragLayer = U.full(stage, nil, nil, 8),
}
player:SetAttribute("LumenLoaded", false)
A.overlay.Visible = false
A.page.Name = "Page"
A.overlay.Name = "Dialogs"
A.notices.Name = "Notices"

local function fixCamera()
	local camera = workspace.CurrentCamera
	if camera then
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame = CFrame.lookAt(Vector3.new(0, 100, 10), Vector3.new(0, 100, 0))
		camera.Focus = CFrame.new(0, 100, 0)
	end
end
fixCamera()
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(fixCamera)
pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
end)
Sky.paint(sky)

function A:toast(text, color)
	self.notices:ClearAllChildren()
	local w = math.min(self.w - 28, math.max(246, (utf8.len(text) or 25) * 16 + 54))
	local f = U.frame(self.notices, (self.w - w) / 2, if self.short then 5 else 16, w, 48, T.ink, 23, 0.02)
	local c = color or T.mint
	U.stroke(f, c, 0.37, 1.5)
	U.label(f, text, 12, 0, w - 24, 48, 16, c, T.bold, nil, true)
	U.rise(f, 0, -12)
	task.delay(2.45, function()
		if not f.Parent then return end
		U.tween(f, 0.2, { Position = f.Position - xy(0, 78) })
		task.delay(0.21, function()
			if f.Parent then f:Destroy() end
		end)
	end)
end

function A:cancelDrag()
	self.drag = nil
	self.dragLayer:ClearAllChildren()
end

function A:ignoreClick()
	return (self.drag and self.drag.active) or (self.suppress and os.clock() < self.suppress)
end

function A:dragSource(button, tile, fromBoard, onDrop)
	button.InputBegan:Connect(function(input)
		local kind = input.UserInputType
		if
			self.popup
			or self.drag
			or (kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch)
		then
			return
		end
		self.drag = {
			input = input,
			touch = kind == Enum.UserInputType.Touch,
			origin = V2(input.Position.X, input.Position.Y),
			active = false,
			fromBoard = fromBoard,
			tile = tile,
			drop = onDrop,
			button = button,
		}
	end)
end

UserInputService.InputChanged:Connect(function(input)
	local d = A.drag
	if not d then return end
	if d.touch and d.input ~= input then return end
	if not d.touch and input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
	if not d.button.Parent then
		A:cancelDrag()
		return
	end
	local delta = (V2(input.Position.X, input.Position.Y) - d.origin) / A.scale
	d.dy = delta.Y
	if not d.active and delta.Magnitude > 10 then
		d.active = true
		d.ghost = Tile.draw(A.dragLayer, d.tile, 0, 0, 72, { selected = true, rotation = 5 })
		d.base = (d.button.AbsolutePosition + d.button.AbsoluteSize / 2 - stage.AbsolutePosition) / A.scale
	end
	if d.active then d.ghost.Position = xy(d.base.X + delta.X - 36, d.base.Y + delta.Y - 52) end
end)

UserInputService.InputEnded:Connect(function(input)
	local d = A.drag
	if
		not d
		or (d.touch and input ~= d.input)
		or (not d.touch and input.UserInputType ~= Enum.UserInputType.MouseButton1)
	then
		return
	end
	A:cancelDrag()
	if d.active then
		A.suppress = os.clock() + 0.1
		if (d.fromBoard and d.dy > 26) or (not d.fromBoard and d.dy < -26) then d.drop() end
	end
end)
UserInputService.WindowFocusReleased:Connect(function()
	A:cancelDrag()
end)

function A:send(action, value)
	if not self.wire or self.training then return end
	if self.busy and os.clock() - self.busy < 1.5 then return end
	self.busy = os.clock()
	local m = self.data and self.data.match
	self.wire:FireServer(action, value, m and m.stage, m and m.serial)
end

function A:close()
	self.popup = nil
	self.popupClock = nil
	self.roomRefresh = nil
	self.overlay.Visible = false
	self.overlay:ClearAllChildren()
end

function A:breakdown(result, tiles)
	self.scoring = { result = result, tiles = tiles }
	self:open("breakdown")
end

function A:open(kind, repaint)
	self:cancelDrag()
	self:close()
	self.popup = kind
	self.animatePopup = not repaint
	local w, h = self.w, self.h
	self.overlay.Visible = true
	U.frame(self.overlay, -w * 2, -h * 2, w * 5, h * 5, T.shadow, nil, 0.27, 1)
	local shield = U.hit(self.overlay, -w * 2, -h * 2, w * 5, h * 5, function()
		self:close()
	end, "닫기", 2)
	shield.Selectable = false
	Dialogs[kind](self)
	self.animatePopup = false
end

function A:tutorial()
	self.resume = self.data
	Training.load(self, 1, 0)
end

function A:homeFromTraining()
	self:close()
	self.training = false
	self.data = self.resume
	self.resume = nil
	self.selection = {}
	self:render(true)
end

function A:render(animate)
	self:cancelDrag()
	self.fx:ClearAllChildren()
	self.page:ClearAllChildren()
	self.board, self.clockUpdate, self.refreshSeats = nil, nil, nil
	self.animate = animate
	local state = self.data
	if not state then
		local icon = I.draw(self.page, "diamond", self.w / 2 - 38, self.h / 2 - 89, 76, T.mint)
		U.float(icon, 7, 1.6)
		U.label(self.page, "L U M E N", 0, self.h / 2, self.w, 54, 36, T.white, T.heavy)
		U.label(self.page, "테이블을 준비하고 있어요", 0, self.h / 2 + 62, self.w, 35, 17, T.muted, T.font)
		return
	end
	tint.BackgroundTransparency = if state.screen == "home" then 1 elseif state.screen == "room" then 0.47 else 0.27
	if state.screen == "home" then
		Lobby.home(self)
	elseif state.screen == "room" then
		Lobby.room(self)
	elseif state.match.phase == "play" then
		Board.show(self)
	else
		Rounds[state.match.phase](self)
	end
	self.newTiles = nil
	self.animate = false
end

function A:remember(key, value)
	self.changed[key] = true
	self.wire:FireServer("preference", { key = key, value = value })
end

function A:restore(profile)
	if self.restored or not profile or profile.loading then return end
	self.restored = true
	local refresh = false
	for key, value in pairs(profile.settings or {}) do
		if self.changed[key] then continue end
		if key == "sort" then
			refresh = refresh or self.sort ~= value
			self.sort = value
		elseif self.settings[key] ~= nil and self.settings[key] ~= value then
			self.settings[key] = value
			refresh = true
		end
	end
	if refresh then
		local redraw = U.motion ~= self.settings.motion
		U.motion, U.contrast, U.skin = self.settings.motion, self.settings.contrast, self.settings.skin
		if redraw then Sky.paint(sky) end
		if self.data then
			self:render(false)
			if self.popup == "settings" then self:open("settings", true) end
		end
	end
end

function A:applySettings(key)
	self:remember(key, self.settings[key])
	U.motion = self.settings.motion
	U.contrast = self.settings.contrast
	U.skin = self.settings.skin
	if key == "motion" then Sky.paint(sky) end
	self:render(false)
	self:open("settings", true)
end

local function resize()
	local size = safe.AbsoluteSize
	if size.X < 40 or size.Y < 40 then return end
	A.tall = size.X / size.Y < 1.09 or (size.X < 600 and size.X / size.Y < 1.26)
	A.short = not A.tall and (size.Y < 562 or size.X < 974)
	local w = if A.tall then 430 elseif A.short then 900 else 1240
	local h = if A.tall then 760 elseif A.short then 442 else 768
	local scale = math.min(size.X / w, size.Y / h)
	A.scale = scale
	A.w = math.floor(math.clamp(size.X / scale, w, if A.tall then 530 elseif A.short then 1110 else 1460))
	A.h = math.floor(math.clamp(size.Y / scale, h, if A.tall then 890 elseif A.short then 522 else 878))
	stage.Size = xy(A.w, A.h)
	zoom.Scale = scale
	A.notices:ClearAllChildren()
	A:render(false)
	if A.popup then A:open(A.popup, true) end
end

local revision = 0
safe:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	revision += 1
	local current = revision
	task.delay(0.09, function()
		if current == revision then resize() end
	end)
end)
resize()
ReplicatedFirst:RemoveDefaultLoadingScreen()
player:SetAttribute("LumenLoaded", true)

local function received(data)
	A.busy = nil
	A:restore(data.profile)
	if A.training and data.screen == "home" then
		A.resume = data
		return
	end
	local previous = A.data
	local current = data.match
	local old = previous and previous.match
	local moved = not previous
		or previous.screen ~= data.screen
		or (current and (not old or old.stage ~= current.stage or old.serial ~= current.serial))
	A.data = data
	if moved then
		A.training = false
		A.scoring = nil
		A:close()
		A.selection = {}
		A.roomCode = ""
		A.notices:ClearAllChildren()
	elseif current and current.phase == "play" then
		-- A remote seat's decision must not destroy an in-flight drag or
		-- close a recommendation cycle. Our hand changes only on exchange.
		if old.ctx.used == current.ctx.used and old.ready == current.ready and A.refreshSeats then
			A.refreshSeats()
			return
		end
		if old.ctx.used ~= current.ctx.used then
			if A.popup == "copy" then A:close() end
			A.selection = {}
			local before = {}
			for _, tile in ipairs(old.hand) do
				before[tile.id] = true
			end
			A.newTiles = {}
			for _, tile in ipairs(current.hand) do
				if not before[tile.id] then A.newTiles[tile.id] = true end
			end
			A:toast("타일을 교환했어요")
		end
		if current.ready and not old.ready then
			A.selection = {}
			for _, t in ipairs(current.locked.tiles) do
				table.insert(A.selection, t.id)
			end
		end
	elseif current and (current.phase == "draft" or current.phase == "reveal") and old.ready == current.ready then
		return
	elseif data.screen == "home" then
		if A.popup == "rooms" and A.roomRefresh then A.roomRefresh() end
		local prev = previous.profile
		local nextProfile = data.profile
		if
			prev
			and prev.played == nextProfile.played
			and prev.won == nextProfile.won
			and prev.high == nextProfile.high
			and prev.loading == nextProfile.loading
			and prev.saving == nextProfile.saving
			and prev.localOnly == nextProfile.localOnly
		then
			return
		end
	end
	if A.popup == "profile" then A:open("profile", true) end
	A:render(moved == true)
	if data.invite then
		A.roomCode = data.invite.code
		A:open("rooms")
		A:toast(data.invite.host .. " 님의 방   •   코드 입장을 눌러 주세요")
	elseif data.expiredInvite then
		A:toast("이 서버에 초대받은 방이 없거나 자리가 없어요", T.gold)
	end
end

local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
	elapsed += dt
	if elapsed < 0.1 then return end
	elapsed = 0
	if A.clockUpdate then A.clockUpdate() end
	if A.popupClock then A.popupClock() end
end)

local tileKeys = {
	[Enum.KeyCode.One] = 1,
	[Enum.KeyCode.Two] = 2,
	[Enum.KeyCode.Three] = 3,
	[Enum.KeyCode.Four] = 4,
	[Enum.KeyCode.Five] = 5,
	[Enum.KeyCode.Six] = 6,
	[Enum.KeyCode.Seven] = 7,
	[Enum.KeyCode.Eight] = 8,
	[Enum.KeyCode.Nine] = 9,
	[Enum.KeyCode.Zero] = 10,
	[Enum.KeyCode.Minus] = 11,
	[Enum.KeyCode.Equals] = 12,
	[Enum.KeyCode.LeftBracket] = 13,
	[Enum.KeyCode.RightBracket] = 14,
}
UserInputService.InputBegan:Connect(function(input, processed)
	if processed or UserInputService:GetFocusedTextBox() or not A.data then return end
	local key = input.KeyCode
	if A.popup then
		if key == Enum.KeyCode.ButtonB or key == Enum.KeyCode.Backspace then A:close() end
		return
	end
	local m = A.data.match
	if key == Enum.KeyCode.G then
		A:open("guide")
		return
	end
	if not m or m.phase ~= "play" or not A.board or m.ready then return end
	if tileKeys[key] then
		local tile = A.board.order[tileKeys[key]]
		if tile then A.board:toggle(tile.id, true) end
	elseif key == Enum.KeyCode.H then
		A.board:hint()
	elseif key == Enum.KeyCode.S then
		A.board:sort()
	elseif key == Enum.KeyCode.Backspace then
		A.board:clear()
	elseif key == Enum.KeyCode.X then
		A.board:exchange()
	elseif key == Enum.KeyCode.Return then
		A.board:submit()
	elseif key == Enum.KeyCode.Tab then
		A:open("augments")
	end
end)

task.delay(8, function()
	if not A.data then
		A:toast("서버 응답을 기다리고 있어요. 자동으로 다시 연결합니다.", T.gold)
	end
end)
local wire = Shared:WaitForChild("TableEvent")
A.wire = wire
wire.OnClientEvent:Connect(function(kind, data)
	if kind == "state" then
		received(data)
	elseif kind == "error" then
		A.busy = nil
		A:toast(data, T.rose)
	end
end)
wire:FireServer("sync")
task.spawn(function()
	while not A.data do
		task.wait(4)
		if not A.data then wire:FireServer("sync") end
	end
end)
