local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local StarterGui = game:GetService("StarterGui")
local VirtualUser = game:GetService("VirtualUser")

local player = Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local humanoid = char:WaitForChild("Humanoid")
local root = char:WaitForChild("HumanoidRootPart")

local State = {
	Fly = false,
	Speed = false,
	Noclip = false,
	InfJump = false,
	ESP = false,
	Fullbright = false,
	AntiAFK = false,
	GodMode = false,
	InfStamina = false,
	AutoChest = false,
	AutoChildren = false,
	ItemTP = false,
	AutoFarm = false,
	AutoSteal = false,
	StealAura = false,
	AutoPlant = false,
	AutoHarvest = false,
	AutoWater = false,
	NightVision = false,
	AutoDefend = false,
	GuiVisible = true
}

local flySpeed = 70
local walkSpeed = 100
local jumpPower = 100
local currentTab = "universal"

player.CharacterAdded:Connect(function(c)
	char = c
	humanoid = c:WaitForChild("Humanoid")
	root = c:WaitForChild("HumanoidRootPart")
	task.wait(0.5)
	setupFly()
	if State.Fly then
		flyVel.Enabled = true
		flyOri.Enabled = true
		humanoid.PlatformStand = true
	end
	if State.Speed then humanoid.WalkSpeed = walkSpeed end
	if State.GodMode then
		humanoid.MaxHealth = math.huge
		humanoid.Health = math.huge
	end
end)

-- fly
local flyAttach = Instance.new("Attachment", root)
local flyVel = Instance.new("LinearVelocity", root)
flyVel.Attachment0 = flyAttach
flyVel.MaxForce = math.huge
flyVel.Enabled = false

local flyOri = Instance.new("AlignOrientation", root)
flyOri.Attachment0 = flyAttach
flyOri.MaxTorque = math.huge
flyOri.Responsiveness = 200
flyOri.Enabled = false

function setupFly()
	if flyAttach then pcall(function() flyAttach:Destroy() end) end
	if flyVel then pcall(function() flyVel:Destroy() end) end
	if flyOri then pcall(function() flyOri:Destroy() end) end
	flyAttach = Instance.new("Attachment", root)
	flyVel = Instance.new("LinearVelocity", root)
	flyVel.Attachment0 = flyAttach
	flyVel.MaxForce = math.huge
	flyVel.Enabled = false
	flyOri = Instance.new("AlignOrientation", root)
	flyOri.Attachment0 = flyAttach
	flyOri.MaxTorque = math.huge
	flyOri.Responsiveness = 200
	flyOri.Enabled = false
end

-- esp
local espObjects = {}

local function createESP(target)
	if not target.Character then return end
	local hrp = target.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	local bb = Instance.new("BillboardGui")
	bb.Name = "NovaESP"
	bb.Size = UDim2.fromOffset(100, 40)
	bb.StudsOffset = Vector3.new(0, 3, 0)
	bb.AlwaysOnTop = true
	bb.Adornee = hrp
	bb.Parent = hrp

	local name = Instance.new("TextLabel", bb)
	name.Size = UDim2.new(1, 0, 0.5, 0)
	name.BackgroundTransparency = 1
	name.Text = target.DisplayName
	name.Font = Enum.Font.GothamBold
	name.TextSize = 13
	name.TextColor3 = Color3.fromRGB(167, 139, 250)
	name.TextStrokeTransparency = 0.5

	local dist = Instance.new("TextLabel", bb)
	dist.Size = UDim2.new(1, 0, 0.5, 0)
	dist.Position = UDim2.fromScale(0, 0.5)
	dist.BackgroundTransparency = 1
	dist.Text = "0m"
	dist.Font = Enum.Font.Code
	dist.TextSize = 11
	dist.TextColor3 = Color3.fromRGB(160, 155, 190)
	dist.TextStrokeTransparency = 0.5

	local hl = Instance.new("Highlight")
	hl.Name = "NovaHL"
	hl.FillColor = Color3.fromRGB(139, 92, 246)
	hl.FillTransparency = 0.7
	hl.OutlineColor = Color3.fromRGB(167, 139, 250)
	hl.Parent = target.Character

	table.insert(espObjects, {BB = bb, Dist = dist, HL = hl, Player = target})
end

local function clearESP()
	for _, obj in ipairs(espObjects) do
		pcall(function() obj.BB:Destroy() end)
		pcall(function() obj.HL:Destroy() end)
	end
	espObjects = {}
end

local function refreshESP()
	clearESP()
	if not State.ESP then return end
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player and p.Character then createESP(p) end
	end
end

-- eski gui temizle
if player.PlayerGui:FindFirstChild("NovaHub") then
	player.PlayerGui.NovaHub:Destroy()
end

-- gui
local gui = Instance.new("ScreenGui", player.PlayerGui)
gui.Name = "NovaHub"
gui.ResetOnSpawn = false

local main = Instance.new("Frame", gui)
main.Size = UDim2.fromOffset(380, 540)
main.Position = UDim2.new(0, 20, 0.5, -270)
main.BackgroundColor3 = Color3.fromRGB(18, 14, 30)
main.BorderSizePixel = 0
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
Instance.new("UIStroke", main).Color = Color3.fromRGB(60, 40, 100)

-- sürükle
local dragging, dragStart, startPos
main.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragStart = input.Position
		startPos = main.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then dragging = false end
		end)
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
		local d = input.Position - dragStart
		main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
	end
end)

-- üst mor çizgi
local topLine = Instance.new("Frame", main)
topLine.Size = UDim2.new(1, 0, 0, 2)
topLine.BackgroundColor3 = Color3.fromRGB(139, 92, 246)
topLine.BorderSizePixel = 0

-- başlık
local titleBar = Instance.new("Frame", main)
titleBar.Size = UDim2.new(1, 0, 0, 38)
titleBar.Position = UDim2.fromOffset(0, 2)
titleBar.BackgroundColor3 = Color3.fromRGB(22, 18, 38)
titleBar.BorderSizePixel = 0

local titleLbl = Instance.new("TextLabel", titleBar)
titleLbl.Size = UDim2.new(1, 0, 1, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "🟣 Nova Hub"
titleLbl.Font = Enum.Font.GothamBlack
titleLbl.TextSize = 18
titleLbl.TextColor3 = Color3.fromRGB(167, 139, 250)

local verLbl = Instance.new("TextLabel", titleBar)
verLbl.Size = UDim2.fromOffset(40, 16)
verLbl.Position = UDim2.new(1, -50, 0.5, -8)
verLbl.BackgroundColor3 = Color3.fromRGB(139, 92, 246)
verLbl.Text = "v3.7"
verLbl.Font = Enum.Font.GothamBold
verLbl.TextSize = 9
verLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
Instance.new("UICorner", verLbl).CornerRadius = UDim.new(0, 4)

-- tab butonları
local tabBar = Instance.new("Frame", main)
tabBar.Size = UDim2.new(1, -12, 0, 56)
tabBar.Position = UDim2.new(0, 6, 0, 44)
tabBar.BackgroundTransparency = 1
tabBar.BorderSizePixel = 0

local tabLayout = Instance.new("UIListLayout", tabBar)
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 4)
tabLayout.Wraps = true

local tabFrames = {}
local tabButtons = {}

local function createTab(id, text, icon)
	local btn = Instance.new("TextButton", tabBar)
	btn.Name = id
	btn.Size = UDim2.new(0.245, -3, 0, 24)
	btn.BackgroundColor3 = Color3.fromRGB(26, 22, 42)
	btn.BorderSizePixel = 0
	btn.Text = icon .. " " .. text
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 10
	btn.TextColor3 = Color3.fromRGB(120, 115, 150)
	btn.AutoButtonColor = false
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

	btn.MouseButton1Click:Connect(function()
		switchTab(id)
	end)

	tabButtons[id] = btn
end

function switchTab(id)
	currentTab = id
	for tabId, frame in pairs(tabFrames) do
		frame.Visible = (tabId == id)
	end
	for tabId, btn in pairs(tabButtons) do
		if tabId == id then
			btn.BackgroundColor3 = Color3.fromRGB(139, 92, 246)
			btn.TextColor3 = Color3.fromRGB(255, 255, 255)
		else
			btn.BackgroundColor3 = Color3.fromRGB(26, 22, 42)
			btn.TextColor3 = Color3.fromRGB(120, 115, 150)
		end
	end
end

createTab("universal", "Genel", "⚡")
createTab("forest", "100 Gece", "🌲")
createTab("brainrot", "Brainrot", "🧠")
createTab("garden", "Garden", "🌱")
createTab("skin", "Skin", "👤")

-- içerik alanı
local contentArea = Instance.new("Frame", main)
contentArea.Size = UDim2.new(1, -12, 1, -108)
contentArea.Position = UDim2.fromOffset(6, 104)
contentArea.BackgroundTransparency = 1
contentArea.BorderSizePixel = 0

-- her tab için scroll frame
local allButtons = {}

local function createTabFrame(id)
	local scroll = Instance.new("ScrollingFrame", contentArea)
	scroll.Name = id
	scroll.Size = UDim2.new(1, 0, 1, 0)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 3
	scroll.ScrollBarImageColor3 = Color3.fromRGB(139, 92, 246)
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.Visible = (id == "universal")

	local layout = Instance.new("UIListLayout", scroll)
	layout.Padding = UDim.new(0, 4)

	tabFrames[id] = scroll
	return scroll
end

local function addSeparator(parent, text)
	local lbl = Instance.new("TextLabel", parent)
	lbl.Size = UDim2.new(1, 0, 0, 20)
	lbl.BackgroundTransparency = 1
	lbl.Text = "  " .. text
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 10
	lbl.TextColor3 = Color3.fromRGB(139, 92, 246)
	lbl.TextXAlignment = Enum.TextXAlignment.Left
end

local function addToggle(parent, text, key, stateKey, callback)
	local btn = Instance.new("TextButton", parent)
	btn.Size = UDim2.new(1, 0, 0, 32)
	btn.BackgroundColor3 = Color3.fromRGB(26, 22, 42)
	btn.BorderSizePixel = 0
	btn.Text = ""
	btn.AutoButtonColor = false
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)

	local indicator = Instance.new("Frame", btn)
	indicator.Size = UDim2.new(0, 3, 0.5, 0)
	indicator.Position = UDim2.new(0, 0, 0.25, 0)
	indicator.BackgroundColor3 = Color3.fromRGB(100, 95, 130)
	indicator.BorderSizePixel = 0
	Instance.new("UICorner", indicator).CornerRadius = UDim.new(0, 2)

	local label = Instance.new("TextLabel", btn)
	label.Size = UDim2.new(0.6, 0, 1, 0)
	label.Position = UDim2.fromOffset(12, 0)
	label.BackgroundTransparency = 1
	label.Text = text
	label.Font = Enum.Font.GothamBold
	label.TextSize = 12
	label.TextColor3 = Color3.fromRGB(220, 215, 245)
	label.TextXAlignment = Enum.TextXAlignment.Left

	local keyLbl = Instance.new("TextLabel", btn)
	keyLbl.Size = UDim2.fromOffset(24, 16)
	keyLbl.Position = UDim2.new(1, -62, 0.5, -8)
	keyLbl.BackgroundColor3 = Color3.fromRGB(15, 12, 25)
	keyLbl.Text = key
	keyLbl.Font = Enum.Font.Code
	keyLbl.TextSize = 9
	keyLbl.TextColor3 = Color3.fromRGB(100, 95, 130)
	Instance.new("UICorner", keyLbl).CornerRadius = UDim.new(0, 3)

	local status = Instance.new("TextLabel", btn)
	status.Size = UDim2.fromOffset(30, 16)
	status.Position = UDim2.new(1, -34, 0.5, -8)
	status.BackgroundColor3 = Color3.fromRGB(15, 12, 25)
	status.Text = "OFF"
	status.Font = Enum.Font.GothamBold
	status.TextSize = 9
	status.TextColor3 = Color3.fromRGB(239, 68, 68)
	Instance.new("UICorner", status).CornerRadius = UDim.new(0, 3)

	local function update()
		local on = State[stateKey]
		status.Text = on and "ON" or "OFF"
		status.TextColor3 = on and Color3.fromRGB(16, 185, 129) or Color3.fromRGB(239, 68, 68)
		status.BackgroundColor3 = on and Color3.fromRGB(16, 50, 40) or Color3.fromRGB(15, 12, 25)
		indicator.BackgroundColor3 = on and Color3.fromRGB(139, 92, 246) or Color3.fromRGB(100, 95, 130)
		btn.BackgroundColor3 = on and Color3.fromRGB(32, 26, 52) or Color3.fromRGB(26, 22, 42)
	end

	btn.MouseButton1Click:Connect(function()
		State[stateKey] = not State[stateKey]
		update()
		if callback then callback(State[stateKey]) end
	end)

	btn.MouseEnter:Connect(function()
		if not State[stateKey] then
			TweenService:Create(btn, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(32, 26, 52)}):Play()
		end
	end)
	btn.MouseLeave:Connect(function()
		if not State[stateKey] then
			TweenService:Create(btn, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(26, 22, 42)}):Play()
		end
	end)

	allButtons[stateKey] = {Btn = btn, Update = update}
	return update
end

local function addAction(parent, text, callback)
	local btn = Instance.new("TextButton", parent)
	btn.Size = UDim2.new(1, 0, 0, 30)
	btn.BackgroundColor3 = Color3.fromRGB(26, 22, 42)
	btn.BorderSizePixel = 0
	btn.Text = text
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 12
	btn.TextColor3 = Color3.fromRGB(167, 139, 250)
	btn.AutoButtonColor = false
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)

	btn.MouseButton1Click:Connect(callback)
	btn.MouseEnter:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(32, 26, 52)}):Play()
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(26, 22, 42)}):Play()
	end)
end

-- ========================
-- TAB 1: UNIVERSAL (GENEL)
-- ========================
local uniFrame = createTabFrame("universal")

addSeparator(uniFrame, "🏃 HAREKET")
addToggle(uniFrame, "🕊️ Fly", "F", "Fly", function(on)
	flyVel.Enabled = on
	flyOri.Enabled = on
	humanoid.PlatformStand = on
	if not on then flyVel.VectorVelocity = Vector3.zero end
end)
addToggle(uniFrame, "⚡ Speed", "G", "Speed", function(on)
	humanoid.WalkSpeed = on and walkSpeed or 16
end)
addToggle(uniFrame, "👻 Noclip", "H", "Noclip")
addToggle(uniFrame, "🦘 Infinite Jump", "J", "InfJump")

addSeparator(uniFrame, "👁️ GÖRSEL")
addToggle(uniFrame, "🔴 Player ESP", "K", "ESP", function(on)
	if on then refreshESP() else clearESP() end
end)
addToggle(uniFrame, "☀️ Fullbright", "L", "Fullbright", function(on)
	if on then
		Lighting.Brightness = 3
		Lighting.ClockTime = 14
		Lighting.FogEnd = 100000
		Lighting.GlobalShadows = false
		for _, v in ipairs(Lighting:GetChildren()) do
			if v:IsA("Atmosphere") then v.Density = 0 end
			if v:IsA("BloomEffect") or v:IsA("BlurEffect") then v.Enabled = false end
		end
	else
		Lighting.Brightness = 1
		Lighting.FogEnd = 10000
		Lighting.GlobalShadows = true
	end
end)

addSeparator(uniFrame, "🔧 ARAÇLAR")
addToggle(uniFrame, "🛡️ Anti AFK", "-", "AntiAFK")

addAction(uniFrame, "🔄 Server Hop", function()
	pcall(function()
		local data = game:GetService("HttpService"):JSONDecode(
			game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100")
		)
		for _, s in ipairs(data.data) do
			if s.playing < s.maxPlayers and s.id ~= game.JobId then
				game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, s.id, player)
				break
			end
		end
	end)
end)

addAction(uniFrame, "🔁 Rejoin", function()
	game:GetService("TeleportService"):Teleport(game.PlaceId, player)
end)

-- ========================
-- TAB 2: ORMANDA 100 GECE
-- ========================
local forestFrame = createTabFrame("forest")

addSeparator(forestFrame, "❤️ HAYATTA KALMA")
addToggle(forestFrame, "🛡️ God Mode", "-", "GodMode", function(on)
	if humanoid then
		if on then
			humanoid.MaxHealth = math.huge
			humanoid.Health = math.huge
		else
			humanoid.MaxHealth = 100
			humanoid.Health = 100
		end
	end
end)
addToggle(forestFrame, "⚡ Infinite Stamina", "-", "InfStamina")

addSeparator(forestFrame, "📦 ITEM & LOOT")
addToggle(forestFrame, "📦 Auto Sandık Aç", "-", "AutoChest")
addToggle(forestFrame, "🧲 Item TP (Eşya Çek)", "-", "ItemTP")
addToggle(forestFrame, "👶 Çocuk Topla (TP)", "-", "AutoChildren")

addSeparator(forestFrame, "⚔️ SAVAŞ")
addToggle(forestFrame, "💀 Kill Aura", "-", "AutoDefend")
addToggle(forestFrame, "🌙 Night Vision", "-", "NightVision", function(on)
	if on then
		Lighting.Brightness = 3
		Lighting.ClockTime = 14
		Lighting.FogEnd = 100000
	else
		Lighting.Brightness = 1
		Lighting.FogEnd = 10000
	end
end)

addAction(forestFrame, "⏭️ Tüm Eşyaları Listele", function()
	print("=== OYUN EŞYALARI ===")
	local count = 0
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("Tool") or obj:IsA("Model") then
			if obj:FindFirstChild("ProximityPrompt") or obj:FindFirstChild("ClickDetector") then
				count = count + 1
				print(count .. ") " .. obj.Name .. " | " .. tostring(obj:GetFullName()))
			end
		end
	end
	for _, obj in ipairs(workspace:GetDescendants()) do
		if (obj.Name:lower():find("chest") or obj.Name:lower():find("sand") or obj.Name:lower():find("loot") or obj.Name:lower():find("crate") or obj.Name:lower():find("box")) and obj:IsA("Model") then
			count = count + 1
			print(count .. ") [SANDIK] " .. obj.Name .. " | " .. tostring(obj:GetFullName()))
		end
	end
	print("Toplam: " .. count .. " eşya bulundu")
end)

-- ========================
-- TAB 3: STEAL A BRAINROT
-- ========================
local brainrotFrame = createTabFrame("brainrot")

addSeparator(brainrotFrame, "🧠 ÇALMA")
addToggle(brainrotFrame, "🤖 Auto Steal", "-", "AutoSteal")
addToggle(brainrotFrame, "🌀 Steal Aura", "-", "StealAura")

addSeparator(brainrotFrame, "🏃 HAREKET")
addAction(brainrotFrame, "🌀 En Yakın Brainrot'a TP", function()
	local closest, dist = nil, math.huge
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("Model") and obj.PrimaryPart and obj ~= char then
			if obj.Name:lower():find("brain") or obj:FindFirstChildWhichIsA("ProximityPrompt") then
				local d = (obj.PrimaryPart.Position - root.Position).Magnitude
				if d < dist then
					dist = d
					closest = obj
				end
			end
		end
	end
	if closest and closest.PrimaryPart then
		root.CFrame = closest.PrimaryPart.CFrame * CFrame.new(0, 3, 0)
	end
end)

addSeparator(brainrotFrame, "💰 FARM")
addToggle(brainrotFrame, "🌾 Auto Farm", "-", "AutoFarm")

addAction(brainrotFrame, "💎 Tüm Coinleri Topla", function()
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("BasePart") and (obj.Name:lower():find("coin") or obj.Name:lower():find("gem") or obj.Name:lower():find("collect")) then
			obj.CFrame = root.CFrame
			task.wait()
		end
	end
end)

-- ========================
-- TAB 4: GROW A GARDEN 2
-- ========================
local gardenFrame = createTabFrame("garden")

addSeparator(gardenFrame, "🌿 BİTKİ")
addToggle(gardenFrame, "🌱 Auto Plant", "-", "AutoPlant")
addToggle(gardenFrame, "🌻 Auto Harvest", "-", "AutoHarvest")
addToggle(gardenFrame, "💧 Auto Water", "-", "AutoWater")

addSeparator(gardenFrame, "💰 EKONOMİ")
addAction(gardenFrame, "🏪 Auto Sell", function()
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("ProximityPrompt") and (obj.Parent.Name:lower():find("sell") or obj.Parent.Name:lower():find("shop")) then
			fireproximityprompt(obj)
			task.wait(0.2)
		end
	end
end)

addAction(gardenFrame, "🔮 Nadir Tohum Bul", function()
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("Model") and (obj.Name:lower():find("seed") or obj.Name:lower():find("rare") or obj.Name:lower():find("legend")) then
			if obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart") then
				local part = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
				root.CFrame = part.CFrame * CFrame.new(0, 3, 0)
				task.wait(0.5)
			end
		end
	end
end)

-- ========================
-- OYUN DÖNGÜLER
-- ========================

-- fly
RunService.RenderStepped:Connect(function()
	if not State.Fly then return end
	if not char or not char.Parent or not root or not humanoid then return end
	if not flyVel or not flyVel.Parent then return end

	local cam = workspace.CurrentCamera
	local moveDir = humanoid.MoveDirection
	local vel = Vector3.zero

	if moveDir.Magnitude > 0 then
		vel = (moveDir + cam.CFrame.LookVector * 0.5).Unit * flySpeed
	else
		vel = Vector3.new(0, 0.1, 0)
	end

	if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
		vel = vel + Vector3.new(0, flySpeed * 0.6, 0)
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
		vel = vel - Vector3.new(0, flySpeed * 0.6, 0)
	end

	flyVel.VectorVelocity = vel
	flyOri.CFrame = cam.CFrame
end)

-- noclip
RunService.Stepped:Connect(function()
	if not State.Noclip then return end
	if not char then return end
	for _, p in ipairs(char:GetDescendants()) do
		if p:IsA("BasePart") then p.CanCollide = false end
	end
end)

-- speed
RunService.Heartbeat:Connect(function()
	if State.Speed and humanoid then
		humanoid.WalkSpeed = walkSpeed
	end
end)

-- god mode sürekli
RunService.Heartbeat:Connect(function()
	if State.GodMode and humanoid then
		humanoid.MaxHealth = math.huge
		humanoid.Health = math.huge
	end
end)

-- infinite stamina
RunService.Heartbeat:Connect(function()
	if not State.InfStamina then return end
	if not char then return end
	for _, v in ipairs(char:GetDescendants()) do
		if v.Name:lower():find("stamina") and (v:IsA("NumberValue") or v:IsA("IntValue")) then
			v.Value = v.Value < 100 and 100 or v.Value
		end
	end
	for _, v in ipairs(player:GetDescendants()) do
		if v.Name:lower():find("stamina") and (v:IsA("NumberValue") or v:IsA("IntValue")) then
			v.Value = v.Value < 100 and 100 or v.Value
		end
	end
end)

-- esp mesafe
RunService.Heartbeat:Connect(function()
	if not State.ESP or not root then return end
	for _, obj in ipairs(espObjects) do
		pcall(function()
			if obj.Player and obj.Player.Character then
				local hrp = obj.Player.Character:FindFirstChild("HumanoidRootPart")
				if hrp and obj.Dist then
					obj.Dist.Text = math.floor((root.Position - hrp.Position).Magnitude) .. "m"
				end
			end
		end)
	end
end)

-- 100 gece: auto sandık aç
task.spawn(function()
	while task.wait(0.5) do
		if State.AutoChest and root then
			for _, obj in ipairs(workspace:GetDescendants()) do
				if obj:IsA("ProximityPrompt") then
					local parentName = obj.Parent.Name:lower()
					if parentName:find("chest") or parentName:find("sand") or parentName:find("crate") or parentName:find("loot") or parentName:find("box") or parentName:find("treasure") then
						local part = obj.Parent:FindFirstChildWhichIsA("BasePart") or obj.Parent.PrimaryPart
						if part then
							local dist = (part.Position - root.Position).Magnitude
							if dist < 50 then
								fireproximityprompt(obj)
								task.wait(0.3)
							else
								root.CFrame = part.CFrame * CFrame.new(0, 3, 0)
								task.wait(0.5)
								fireproximityprompt(obj)
								task.wait(0.3)
							end
						end
					end
				end
			end
		end
	end
end)

-- 100 gece: item tp (eşyaları kendine çek)
task.spawn(function()
	while task.wait(0.3) do
		if State.ItemTP and root then
			for _, obj in ipairs(workspace:GetDescendants()) do
				if obj:IsA("BasePart") and not obj.Anchored and not obj:IsDescendantOf(char) then
					local name = obj.Name:lower()
					if name:find("item") or name:find("drop") or name:find("loot") or name:find("pickup") or name:find("collect") or name:find("tool") or name:find("part") then
						local dist = (obj.Position - root.Position).Magnitude
						if dist < 200 and dist > 3 then
							obj.CFrame = root.CFrame * CFrame.new(0, 2, 0)
							task.wait(0.1)
						end
					end
				end
			end
			for _, obj in ipairs(workspace:GetDescendants()) do
				if obj:IsA("Tool") and not obj:IsDescendantOf(char) and not obj:IsDescendantOf(player.Backpack) then
					local handle = obj:FindFirstChild("Handle")
					if handle then
						local dist = (handle.Position - root.Position).Magnitude
						if dist < 200 then
							handle.CFrame = root.CFrame * CFrame.new(0, 2, 0)
							task.wait(0.1)
						end
					end
				end
			end
		end
	end
end)

-- 100 gece: çocukları topla (npc tp)
task.spawn(function()
	while task.wait(0.5) do
		if State.AutoChildren and root then
			for _, obj in ipairs(workspace:GetDescendants()) do
				if obj:IsA("Model") then
					local name = obj.Name:lower()
					if name:find("child") or name:find("çocuk") or name:find("cocuk") or name:find("kid") or name:find("npc") or name:find("survivor") or name:find("rescue") then
						local target = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
						if target then
							local dist = (target.Position - root.Position).Magnitude
							if dist > 5 then
								root.CFrame = target.CFrame * CFrame.new(0, 3, 0)
								task.wait(1)
								local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
								if prompt then
									fireproximityprompt(prompt)
									task.wait(0.5)
								end
								local click = obj:FindFirstChildWhichIsA("ClickDetector", true)
								if click then
									fireclickdetector(click)
									task.wait(0.5)
								end
							end
						end
					end
				end
			end
		end
	end
end)

-- steal a brainrot: auto steal
task.spawn(function()
	while task.wait(0.3) do
		if State.AutoSteal and root then
			for _, obj in ipairs(workspace:GetDescendants()) do
				if obj:IsA("Model") and obj ~= char then
					local name = obj.Name:lower()
					if name:find("brain") or name:find("skibidi") or name:find("sigma") or name:find("ohio") or name:find("rizz") then
						local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
						local target = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
						if prompt and target then
							root.CFrame = target.CFrame * CFrame.new(0, 3, 0)
							task.wait(0.2)
							fireproximityprompt(prompt)
							task.wait(0.3)
						end
					end
				end
			end
		end
	end
end)

-- steal a brainrot: steal aura
task.spawn(function()
	while task.wait(0.2) do
		if State.StealAura and root then
			for _, obj in ipairs(workspace:GetDescendants()) do
				if obj:IsA("ProximityPrompt") then
					local part = obj.Parent:FindFirstChildWhichIsA("BasePart") or (obj.Parent.PrimaryPart)
					if part then
						local dist = (part.Position - root.Position).Magnitude
						if dist < 60 then
							fireproximityprompt(obj)
							task.wait(0.1)
						end
					end
				end
			end
		end
	end
end)

-- grow a garden: auto plant
task.spawn(function()
	while task.wait(0.5) do
		if State.AutoPlant and root then
			for _, obj in ipairs(workspace:GetDescendants()) do
				if obj:IsA("ProximityPrompt") then
					local name = obj.Parent.Name:lower()
					if name:find("plot") or name:find("plant") or name:find("soil") or name:find("dirt") or name:find("spot") then
						local part = obj.Parent:FindFirstChildWhichIsA("BasePart")
						if part then
							root.CFrame = part.CFrame * CFrame.new(0, 3, 0)
							task.wait(0.3)
							fireproximityprompt(obj)
							task.wait(0.3)
						end
					end
				end
			end
		end
	end
end)

-- grow a garden: auto harvest
task.spawn(function()
	while task.wait(0.5) do
		if State.AutoHarvest and root then
			for _, obj in ipairs(workspace:GetDescendants()) do
				if obj:IsA("ProximityPrompt") then
					local name = obj.Parent.Name:lower()
					if name:find("harvest") or name:find("grown") or name:find("ready") or name:find("pick") or name:find("flower") or name:find("fruit") or name:find("vegetable") then
						local part = obj.Parent:FindFirstChildWhichIsA("BasePart")
						if part then
							root.CFrame = part.CFrame * CFrame.new(0, 3, 0)
							task.wait(0.3)
							fireproximityprompt(obj)
							task.wait(0.3)
						end
					end
				end
			end
		end
	end
end)

-- grow a garden: auto water
task.spawn(function()
	while task.wait(1) do
		if State.AutoWater and root then
			for _, obj in ipairs(workspace:GetDescendants()) do
				if obj:IsA("ProximityPrompt") then
					local name = (obj.ActionText or ""):lower() .. obj.Parent.Name:lower()
					if name:find("water") or name:find("sula") then
						local part = obj.Parent:FindFirstChildWhichIsA("BasePart")
						if part then
							root.CFrame = part.CFrame * CFrame.new(0, 3, 0)
							task.wait(0.3)
							fireproximityprompt(obj)
							task.wait(0.3)
						end
					end
				end
			end
		end
	end
end)

-- 100 gece: kill aura
task.spawn(function()
	while task.wait(0.3) do
		if State.AutoDefend and root then
			for _, obj in ipairs(workspace:GetDescendants()) do
				if obj:IsA("Model") and obj ~= char then
					local hum = obj:FindFirstChildOfClass("Humanoid")
					local target = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
					if hum and hum.Health > 0 and target then
						local isPlayer = false
						for _, p in ipairs(Players:GetPlayers()) do
							if p.Character == obj then isPlayer = true break end
						end
						if not isPlayer then
							local dist = (target.Position - root.Position).Magnitude
							if dist < 50 then
								root.CFrame = target.CFrame * CFrame.new(0, 0, -3)
								task.wait(0.1)
								local tool = char:FindFirstChildOfClass("Tool")
								if tool then tool:Activate() end
								task.wait(0.2)
							end
						end
					end
				end
			end
		end
	end
end)

-- auto farm (brainrot)
task.spawn(function()
	while task.wait(0.3) do
		if State.AutoFarm and root then
			for _, obj in ipairs(workspace:GetDescendants()) do
				if obj:IsA("ProximityPrompt") then
					local part = obj.Parent:FindFirstChildWhichIsA("BasePart") or obj.Parent.PrimaryPart
					if part then
						local dist = (part.Position - root.Position).Magnitude
						if dist < 200 then
							root.CFrame = part.CFrame * CFrame.new(0, 3, 0)
							task.wait(0.2)
							fireproximityprompt(obj)
							task.wait(0.2)
						end
					end
				end
			end
		end
	end
end)

-- anti afk
player.Idled:Connect(function()
	if State.AntiAFK then
		VirtualUser:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
		task.wait(0.1)
		VirtualUser:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
	end
end)

-- esp yeni oyuncu
Players.PlayerAdded:Connect(function(p)
	if State.ESP then
		p.CharacterAdded:Connect(function()
			task.wait(1)
			createESP(p)
		end)
	end
end)

-- F6 ile GUI aç/kapa + diğer kısayollar
UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end

	if input.KeyCode == Enum.KeyCode.F6 then
		State.GuiVisible = not State.GuiVisible
		main.Visible = State.GuiVisible
	end

	if input.KeyCode == Enum.KeyCode.F then
		State.Fly = not State.Fly
		allButtons.Fly.Update()
		flyVel.Enabled = State.Fly
		flyOri.Enabled = State.Fly
		humanoid.PlatformStand = State.Fly
		if not State.Fly then flyVel.VectorVelocity = Vector3.zero end
	end

	if input.KeyCode == Enum.KeyCode.G then
		State.Speed = not State.Speed
		allButtons.Speed.Update()
		humanoid.WalkSpeed = State.Speed and walkSpeed or 16
	end

	if input.KeyCode == Enum.KeyCode.H then
		State.Noclip = not State.Noclip
		allButtons.Noclip.Update()
	end

	if input.KeyCode == Enum.KeyCode.J then
		State.InfJump = not State.InfJump
		allButtons.InfJump.Update()
	end

	if input.KeyCode == Enum.KeyCode.Space and State.InfJump and not State.Fly then
		humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	end

	if input.KeyCode == Enum.KeyCode.K then
		State.ESP = not State.ESP
		allButtons.ESP.Update()
		if State.ESP then refreshESP() else clearESP() end
	end

	if input.KeyCode == Enum.KeyCode.L then
		State.Fullbright = not State.Fullbright
		allButtons.Fullbright.Update()
		if State.Fullbright then
			Lighting.Brightness = 3
			Lighting.ClockTime = 14
			Lighting.FogEnd = 100000
			Lighting.GlobalShadows = false
		else
			Lighting.Brightness = 1
			Lighting.FogEnd = 10000
			Lighting.GlobalShadows = true
		end
	end
end)

-- ========================
-- TAB 5: SKIN CHANGER
-- ========================
local skinFrame = createTabFrame("skin")

addSeparator(skinFrame, "👤 SKIN DEĞİŞTİR")

local inputFrame = Instance.new("Frame", skinFrame)
inputFrame.Size = UDim2.new(1, 0, 0, 36)
inputFrame.BackgroundColor3 = Color3.fromRGB(26, 22, 42)
inputFrame.BorderSizePixel = 0
Instance.new("UICorner", inputFrame).CornerRadius = UDim.new(0, 7)

local skinInput = Instance.new("TextBox", inputFrame)
skinInput.Size = UDim2.new(1, -16, 1, -8)
skinInput.Position = UDim2.fromOffset(8, 4)
skinInput.BackgroundTransparency = 1
skinInput.Text = ""
skinInput.PlaceholderText = "Roblox kullanıcı adı yaz..."
skinInput.Font = Enum.Font.GothamBold
skinInput.TextSize = 13
skinInput.TextColor3 = Color3.fromRGB(220, 215, 245)
skinInput.PlaceholderColor3 = Color3.fromRGB(100, 95, 130)
skinInput.TextXAlignment = Enum.TextXAlignment.Left
skinInput.ClearTextOnFocus = false

local statusSkin = Instance.new("TextLabel", skinFrame)
statusSkin.Size = UDim2.new(1, 0, 0, 22)
statusSkin.BackgroundTransparency = 1
statusSkin.Text = ""
statusSkin.Font = Enum.Font.Gotham
statusSkin.TextSize = 11
statusSkin.TextColor3 = Color3.fromRGB(160, 155, 190)
statusSkin.TextXAlignment = Enum.TextXAlignment.Left

local originalDesc = nil
local originalName = player.DisplayName

pcall(function()
	originalDesc = humanoid:GetAppliedDescription():Clone()
end)

addAction(skinFrame, "✅ Skin Uygula", function()
	local username = skinInput.Text
	if username == "" then
		statusSkin.Text = "  ⚠️ Kullanıcı adı yaz!"
		statusSkin.TextColor3 = Color3.fromRGB(239, 68, 68)
		return
	end

	statusSkin.Text = "  ⏳ Yükleniyor..."
	statusSkin.TextColor3 = Color3.fromRGB(167, 139, 250)

	task.spawn(function()
		local ok, err = pcall(function()
			local userId = Players:GetUserIdFromNameAsync(username)
			local desc = Players:GetHumanoidDescriptionFromUserId(userId)

			if not originalDesc then
				originalDesc = humanoid:GetAppliedDescription():Clone()
			end

			humanoid:ApplyDescription(desc)

			pcall(function()
				local info = Players:GetNameFromUserIdAsync(userId)
				player.DisplayName = info
			end)

			pcall(function()
				if char:FindFirstChild("Head") then
					local existing = char.Head:FindFirstChild("SkinNameTag")
					if existing then existing:Destroy() end

					local bb = Instance.new("BillboardGui")
					bb.Name = "SkinNameTag"
					bb.Size = UDim2.fromOffset(120, 30)
					bb.StudsOffset = Vector3.new(0, 2.5, 0)
					bb.AlwaysOnTop = false
					bb.Parent = char.Head

					local nameLbl = Instance.new("TextLabel", bb)
					nameLbl.Size = UDim2.new(1, 0, 1, 0)
					nameLbl.BackgroundTransparency = 1
					nameLbl.Text = username
					nameLbl.Font = Enum.Font.GothamBold
					nameLbl.TextSize = 14
					nameLbl.TextColor3 = Color3.fromRGB(167, 139, 250)
					nameLbl.TextStrokeTransparency = 0.5
					nameLbl.TextStrokeColor3 = Color3.new(0, 0, 0)
				end
			end)
		end)

		if ok then
			statusSkin.Text = "  ✅ Skin değişti: " .. username
			statusSkin.TextColor3 = Color3.fromRGB(16, 185, 129)
		else
			statusSkin.Text = "  ❌ Hata: Kullanıcı bulunamadı"
			statusSkin.TextColor3 = Color3.fromRGB(239, 68, 68)
		end
	end)
end)

addAction(skinFrame, "🔄 Orijinal Skin'e Dön", function()
	pcall(function()
		if originalDesc then
			humanoid:ApplyDescription(originalDesc)
		end
		player.DisplayName = originalName

		if char:FindFirstChild("Head") then
			local tag = char.Head:FindFirstChild("SkinNameTag")
			if tag then tag:Destroy() end
		end

		statusSkin.Text = "  ✅ Orijinal skin geri yüklendi"
		statusSkin.TextColor3 = Color3.fromRGB(16, 185, 129)
	end)
end)

addSeparator(skinFrame, "📋 HIZLI SEÇİMLER")

local popularSkins = {"Roblox", "Builderman", "NIKILIS", "badcc", "asimo3089"}
for _, skinName in ipairs(popularSkins) do
	addAction(skinFrame, "👤 " .. skinName, function()
		skinInput.Text = skinName
		statusSkin.Text = "  ⏳ " .. skinName .. " yükleniyor..."
		statusSkin.TextColor3 = Color3.fromRGB(167, 139, 250)

		task.spawn(function()
			local ok = pcall(function()
				local userId = Players:GetUserIdFromNameAsync(skinName)
				local desc = Players:GetHumanoidDescriptionFromUserId(userId)
				if not originalDesc then
					originalDesc = humanoid:GetAppliedDescription():Clone()
				end
				humanoid:ApplyDescription(desc)
				pcall(function() player.DisplayName = skinName end)
			end)
			if ok then
				statusSkin.Text = "  ✅ Skin: " .. skinName
				statusSkin.TextColor3 = Color3.fromRGB(16, 185, 129)
			else
				statusSkin.Text = "  ❌ Hata!"
				statusSkin.TextColor3 = Color3.fromRGB(239, 68, 68)
			end
		end)
	end)
end

-- tab seçili başlat
switchTab("universal")

pcall(function()
	StarterGui:SetCore("SendNotification", {
		Title = "🟣 Nova Hub",
		Text = "Yüklendi! F6 ile gizle/göster",
		Duration = 4
	})
end)
