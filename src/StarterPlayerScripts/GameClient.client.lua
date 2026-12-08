-- ============================================================
--  PET EXPEDITION SIMULATOR - Client
--  (LocalScript in StarterPlayer > StarterPlayerScripts, Name: "GameClient")
--  Baut die ganze Benutzeroberflaeche (Menues, Buttons, Trade, Admin ...)
-- ============================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local mouse = player:GetMouse()
local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local TargetFolder = workspace:WaitForChild("Targets")

local function R(name)
	return Remotes:WaitForChild(name)
end

-- Zustand
local Data = nil
local Multiplier = 1
local PetPower = 0
local SwordDamage = 1
local IsAdmin = false
local PartyInfo = { InParty = false }
local TradeState = { Active = false }
local AdminState = { Announced = false, Active = false, Boost = 1 }
local CurrentTab = nil
local AutoAttack = false

-- ============================================================
--  UI-HILFSFUNKTIONEN
-- ============================================================
local COLORS = {
	Panel = Color3.fromRGB(30, 32, 48),
	Panel2 = Color3.fromRGB(45, 48, 70),
	Green = Color3.fromRGB(60, 200, 100),
	Red = Color3.fromRGB(220, 70, 70),
	Blue = Color3.fromRGB(70, 140, 255),
	Yellow = Color3.fromRGB(255, 190, 40),
	Gray = Color3.fromRGB(110, 110, 130),
	Pink = Color3.fromRGB(255, 80, 255),
	White = Color3.new(1, 1, 1),
}

local function new(className, props, children)
	local obj = Instance.new(className)
	for k, v in pairs(props or {}) do
		if k ~= "Parent" then
			obj[k] = v
		end
	end
	for _, child in ipairs(children or {}) do
		child.Parent = obj
	end
	if props and props.Parent then
		obj.Parent = props.Parent
	end
	return obj
end

local function corner(radius)
	return new("UICorner", { CornerRadius = UDim.new(0, radius or 10) })
end

local function stroke(color, thickness)
	return new("UIStroke", { Color = color or Color3.new(0, 0, 0), Thickness = thickness or 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end

local function label(props)
	props.BackgroundTransparency = props.BackgroundTransparency or 1
	props.Font = props.Font or Enum.Font.FredokaOne
	props.TextColor3 = props.TextColor3 or COLORS.White
	props.TextScaled = props.TextScaled ~= false
	local maxText = props.MaxText or 28
	props.MaxText = nil
	local l = new("TextLabel", props)
	new("UITextSizeConstraint", { MaxTextSize = maxText, Parent = l })
	return l
end

local function button(props, onClick)
	props.Font = props.Font or Enum.Font.FredokaOne
	props.TextColor3 = props.TextColor3 or COLORS.White
	props.TextScaled = true
	props.AutoButtonColor = true
	local maxText = props.MaxText or 24
	props.MaxText = nil
	local b = new("TextButton", props, { corner(8), stroke(Color3.new(0, 0, 0), 2) })
	new("UITextSizeConstraint", { MaxTextSize = maxText, Parent = b })
	new("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2), Parent = b })
	if onClick then
		b.MouseButton1Click:Connect(onClick)
	end
	return b
end

-- ============================================================
--  HAUPT-GUI
-- ============================================================
local gui = new("ScreenGui", {
	Name = "PetExpeditionUI",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	IgnoreGuiInset = false,
	Parent = player:WaitForChild("PlayerGui"),
})

-- ============================================================
--  HANDYFREUNDLICH: alle Fenster werden automatisch kleiner,
--  wenn der Bildschirm klein ist (Handy, Tablet).
-- ============================================================
local UIScaleValue = 1
local scaleObjects = {}
local onScaleChanged = {}

local function scaled(guiObject)
	local s = new("UIScale", { Scale = UIScaleValue, Parent = guiObject })
	table.insert(scaleObjects, s)
	return guiObject
end

local function updateScale()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local vp = camera.ViewportSize
	UIScaleValue = math.clamp(math.min(vp.X / 1000, vp.Y / 640), 0.45, 1)
	for _, s in ipairs(scaleObjects) do
		s.Scale = UIScaleValue
	end
	for _, fn in ipairs(onScaleChanged) do
		fn(UIScaleValue)
	end
end

-- Kristall-Anzeige oben
local topBar = new("Frame", {
	Size = UDim2.new(0, 360, 0, 70),
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 8),
	BackgroundColor3 = COLORS.Panel,
	BackgroundTransparency = 0.1,
	Parent = gui,
}, { corner(14), stroke(Color3.fromRGB(120, 220, 255), 3) })
scaled(topBar)
local crystalLabel = label({ Size = UDim2.new(1, -10, 0, 40), Position = UDim2.new(0, 5, 0, 2), Text = "Kristalle: 0", TextColor3 = Color3.fromRGB(150, 230, 255), MaxText = 34, Parent = topBar })
local bonusLabel = label({ Size = UDim2.new(1, -10, 0, 22), Position = UDim2.new(0, 5, 0, 44), Text = "", TextColor3 = Color3.fromRGB(220, 220, 220), MaxText = 16, Parent = topBar })

-- Admin-Abuse-Banner
local abuseBanner = label({
	Size = UDim2.new(0, 520, 0, 44),
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 84),
	BackgroundTransparency = 0.15,
	BackgroundColor3 = Color3.fromRGB(40, 0, 50),
	Text = "",
	MaxText = 30,
	Visible = false,
	Parent = gui,
})
corner(12).Parent = abuseBanner
local bannerStroke = stroke(COLORS.Pink, 3)
bannerStroke.Parent = abuseBanner
scaled(abuseBanner)
table.insert(onScaleChanged, function(s)
	abuseBanner.Position = UDim2.new(0.5, 0, 0, 8 + 76 * s)
end)

-- Party-Anzeige
local partyLabel = label({
	Size = UDim2.new(0, 220, 0, 90),
	Position = UDim2.new(0, 10, 0, 60),
	Text = "",
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	TextScaled = false,
	TextSize = 18,
	TextWrapped = true,
	Parent = gui,
})
scaled(partyLabel)

-- Menue links (2 Spalten, damit es auf dem Handy nicht ueber den Joystick geht)
local menu = new("Frame", {
	Size = UDim2.new(0, 272, 0, 210),
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 10, 0.5, -20),
	BackgroundTransparency = 1,
	Parent = gui,
}, { new("UIGridLayout", { CellSize = UDim2.new(0, 130, 0, 46), CellPadding = UDim2.new(0, 6, 0, 6), SortOrder = Enum.SortOrder.LayoutOrder }) })
scaled(menu)

-- Hauptfenster
local panel = new("Frame", {
	Size = UDim2.new(0, 580, 0, 420),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	BackgroundColor3 = COLORS.Panel,
	Visible = false,
	Parent = gui,
}, { corner(16), stroke(Color3.fromRGB(120, 220, 255), 3) })
scaled(panel)

local panelTitle = label({ Size = UDim2.new(1, -70, 0, 44), Position = UDim2.new(0, 16, 0, 6), Text = "", TextXAlignment = Enum.TextXAlignment.Left, MaxText = 32, Parent = panel })
button({ Size = UDim2.new(0, 40, 0, 40), Position = UDim2.new(1, -50, 0, 8), Text = "X", BackgroundColor3 = COLORS.Red, Parent = panel }, function()
	panel.Visible = false
	CurrentTab = nil
end)

local content = new("ScrollingFrame", {
	Size = UDim2.new(1, -24, 1, -64),
	Position = UDim2.new(0, 12, 0, 54),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 8,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	Parent = panel,
}, { new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }) })

local function clearContent()
	for _, child in ipairs(content:GetChildren()) do
		if not child:IsA("UIListLayout") then
			child:Destroy()
		end
	end
end

local orderCounter = 0
local function nextOrder()
	orderCounter = orderCounter + 1
	return orderCounter
end

local function row(height)
	return new("Frame", {
		Size = UDim2.new(1, -10, 0, height or 54),
		BackgroundColor3 = COLORS.Panel2,
		LayoutOrder = nextOrder(),
		Parent = content,
	}, { corner(10) })
end

local function infoText(text, color, height)
	return label({ Size = UDim2.new(1, -10, 0, height or 30), Text = text, TextColor3 = color or COLORS.White, LayoutOrder = nextOrder(), TextWrapped = true, MaxText = 22, Parent = content })
end

local function bigButton(text, color, onClick)
	return button({ Size = UDim2.new(1, -10, 0, 42), Text = text, BackgroundColor3 = color, LayoutOrder = nextOrder(), Parent = content }, onClick)
end

-- Mehrere Buttons nebeneinander: list = { { Text, Color, Funktion }, ... }
local function buttonRow(list)
	local f = new("Frame", {
		Size = UDim2.new(1, -10, 0, 44),
		BackgroundTransparency = 1,
		LayoutOrder = nextOrder(),
		Parent = content,
	})
	local w = 1 / #list
	for i, info in ipairs(list) do
		button({
			Size = UDim2.new(w, -6, 1, 0),
			Position = UDim2.new(w * (i - 1), 3, 0, 0),
			Text = info[1],
			BackgroundColor3 = info[2],
			MaxText = 18,
			Parent = f,
		}, info[3])
	end
	return f
end

-- ============================================================
--  BENACHRICHTIGUNGEN
-- ============================================================
local notifyHolder = new("Frame", {
	Size = UDim2.new(0, 440, 0, 300),
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 134),
	BackgroundTransparency = 1,
	Parent = gui,
}, { new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center }) })
scaled(notifyHolder)
table.insert(onScaleChanged, function(s)
	notifyHolder.Position = UDim2.new(0.5, 0, 0, 8 + 126 * s)
end)

local notifyCount = 0
local function showNotify(text, color)
	notifyCount = notifyCount + 1
	local l = label({
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 0.25,
		BackgroundColor3 = Color3.fromRGB(20, 20, 30),
		Text = text,
		TextColor3 = color or COLORS.White,
		LayoutOrder = notifyCount,
		MaxText = 20,
		Parent = notifyHolder,
	})
	corner(8).Parent = l
	task.delay(4, function()
		local tween = TweenService:Create(l, TweenInfo.new(0.5), { TextTransparency = 1, BackgroundTransparency = 1 })
		tween:Play()
		tween.Completed:Wait()
		l:Destroy()
	end)
end
R("Notify").OnClientEvent:Connect(showNotify)

-- ============================================================
--  ADMIN-NACHRICHT: kleines Fenster oben mit Avatar-Bild
--  (wie bei bekannten Admin-Abuse-Spielen)
-- ============================================================
local TOAST_Y = 132
local bigMsgFrame = new("Frame", {
	Size = UDim2.new(0, 460, 0, 78),
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, -120),
	BackgroundColor3 = Color3.fromRGB(25, 10, 40),
	BackgroundTransparency = 0.15,
	Visible = false,
	ZIndex = 20,
	Parent = gui,
}, { corner(14) })
local bigMsgStroke = stroke(COLORS.Pink, 3)
bigMsgStroke.Parent = bigMsgFrame
scaled(bigMsgFrame)
local bigMsgAvatar = new("ImageLabel", {
	Size = UDim2.new(0, 62, 0, 62),
	Position = UDim2.new(0, 8, 0.5, 0),
	AnchorPoint = Vector2.new(0, 0.5),
	BackgroundColor3 = Color3.fromRGB(60, 40, 90),
	Image = "",
	ZIndex = 21,
	Parent = bigMsgFrame,
}, { corner(31) })
local avatarStroke = stroke(COLORS.Pink, 2)
avatarStroke.Parent = bigMsgAvatar
local bigMsgFrom = label({ Size = UDim2.new(1, -90, 0, 24), Position = UDim2.new(0, 80, 0, 6), Text = "", ZIndex = 21, MaxText = 20, TextColor3 = COLORS.Pink, TextXAlignment = Enum.TextXAlignment.Left, Parent = bigMsgFrame })
local bigMsgText = label({ Size = UDim2.new(1, -90, 0, 42), Position = UDim2.new(0, 80, 0, 30), Text = "", ZIndex = 21, MaxText = 19, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Parent = bigMsgFrame })
local bigMsgId = 0
local avatarCache = {}

R("BigMessage").OnClientEvent:Connect(function(text, fromName, userId)
	bigMsgId = bigMsgId + 1
	local myId = bigMsgId
	bigMsgFrom.Text = "ADMIN " .. tostring(fromName)
	bigMsgText.Text = tostring(text)
	bigMsgAvatar.Image = ""
	userId = tonumber(userId) or 0
	if userId > 0 then
		task.spawn(function()
			local image = avatarCache[userId]
			if not image then
				local ok, result = pcall(function()
					return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
				end)
				if ok then
					image = result
					avatarCache[userId] = result
				end
			end
			if image and bigMsgId == myId then
				bigMsgAvatar.Image = image
			end
		end)
	end
	bigMsgFrame.Visible = true
	bigMsgFrame.Position = UDim2.new(0.5, 0, 0, -120)
	TweenService:Create(bigMsgFrame, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.new(0.5, 0, 0, TOAST_Y) }):Play()
	task.delay(7, function()
		if bigMsgId ~= myId then
			return
		end
		local tween = TweenService:Create(bigMsgFrame, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.new(0.5, 0, 0, -120) })
		tween:Play()
		tween.Completed:Wait()
		if bigMsgId == myId then
			bigMsgFrame.Visible = false
		end
	end)
end)

-- ============================================================
--  JA/NEIN-POPUP (Party- und Trade-Einladungen)
-- ============================================================
local popupQueue = {}
local popupOpen = false
local currentPopup = nil

-- unten in der Mitte (nicht ueber dem Joystick oder Sprung-Knopf am Handy)
local popup = new("Frame", {
	Size = UDim2.new(0, 360, 0, 150),
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -16),
	BackgroundColor3 = COLORS.Panel,
	Visible = false,
	ZIndex = 8,
	Parent = gui,
}, { corner(14), stroke(COLORS.Yellow, 3) })
scaled(popup)
local popupText = label({ Size = UDim2.new(1, -20, 0, 80), Position = UDim2.new(0, 10, 0, 8), Text = "", TextWrapped = true, MaxText = 24, ZIndex = 9, Parent = popup })

local function showNextPopup()
	if popupOpen or #popupQueue == 0 then
		return
	end
	currentPopup = table.remove(popupQueue, 1)
	popupOpen = true
	popupText.Text = currentPopup.Text
	popup.Visible = true
end

local function closePopup(answer)
	popup.Visible = false
	popupOpen = false
	if currentPopup then
		currentPopup.Callback(answer)
		currentPopup = nil
	end
	showNextPopup()
end

button({ Size = UDim2.new(0.45, 0, 0, 44), Position = UDim2.new(0.03, 0, 1, -54), Text = "Ja", BackgroundColor3 = COLORS.Green, ZIndex = 9, Parent = popup }, function()
	closePopup(true)
end)
button({ Size = UDim2.new(0.45, 0, 0, 44), Position = UDim2.new(0.52, 0, 1, -54), Text = "Nein", BackgroundColor3 = COLORS.Red, ZIndex = 9, Parent = popup }, function()
	closePopup(false)
end)

local function askPopup(text, callback)
	table.insert(popupQueue, { Text = text, Callback = callback })
	showNextPopup()
end

R("PartyInviteReceived").OnClientEvent:Connect(function(inviter)
	askPopup(inviter.Name .. " laedt dich in eine Party ein! Annehmen?", function(yes)
		R("PartyRespond"):FireServer(inviter, yes)
	end)
end)

R("TradeRequestReceived").OnClientEvent:Connect(function(requester)
	askPopup(requester.Name .. " moechte mit dir traden! Annehmen?", function(yes)
		R("TradeRespond"):FireServer(requester, yes)
	end)
end)

-- ============================================================
--  PET-SCHLUEPF-ANIMATION (Ei, Truhe, Boss, Admin-Geschenk)
-- ============================================================
local hatchFrame = new("Frame", {
	Size = UDim2.new(0, 340, 0, 290),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	BackgroundColor3 = COLORS.Panel,
	Visible = false,
	ZIndex = 10,
	Parent = gui,
}, { corner(20), stroke(COLORS.White, 4) })
scaled(hatchFrame)
local hatchSource = label({ Size = UDim2.new(1, -20, 0, 28), Position = UDim2.new(0, 10, 0, 6), Text = "", ZIndex = 11, MaxText = 22, TextColor3 = COLORS.Yellow, Parent = hatchFrame })
local hatchEgg = new("Frame", {
	Size = UDim2.new(0, 110, 0, 140),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0, 110),
	BackgroundColor3 = Color3.fromRGB(240, 240, 220),
	ZIndex = 11,
	Parent = hatchFrame,
}, { new("UICorner", { CornerRadius = UDim.new(0.5, 0) }), stroke(Color3.new(0, 0, 0), 3) })
-- das Pet, das herauskommt (runde Kugel in Seltenheits-Farbe)
local hatchPet = new("Frame", {
	Size = UDim2.new(0, 120, 0, 120),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0, 110),
	BackgroundColor3 = COLORS.White,
	Visible = false,
	ZIndex = 12,
	Parent = hatchFrame,
}, { new("UICorner", { CornerRadius = UDim.new(0.5, 0) }), stroke(Color3.new(0, 0, 0), 3) })
local hatchPetScale = new("UIScale", { Scale = 1, Parent = hatchPet })
-- Augen fuer das Pet
new("Frame", { Size = UDim2.new(0, 14, 0, 14), Position = UDim2.new(0.3, -7, 0.4, -7), BackgroundColor3 = Color3.new(0, 0, 0), ZIndex = 13, Parent = hatchPet }, { new("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
new("Frame", { Size = UDim2.new(0, 14, 0, 14), Position = UDim2.new(0.7, -7, 0.4, -7), BackgroundColor3 = Color3.new(0, 0, 0), ZIndex = 13, Parent = hatchPet }, { new("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
-- weisser Blitz beim Aufplatzen
local hatchFlash = new("Frame", {
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundColor3 = COLORS.White,
	BackgroundTransparency = 1,
	ZIndex = 14,
	Parent = hatchFrame,
}, { corner(20) })
local hatchName = label({ Size = UDim2.new(1, -20, 0, 40), Position = UDim2.new(0, 10, 0, 190), Text = "", ZIndex = 11, MaxText = 34, Parent = hatchFrame })
local hatchInfo = label({ Size = UDim2.new(1, -20, 0, 40), Position = UDim2.new(0, 10, 0, 236), Text = "", ZIndex = 11, MaxText = 20, Parent = hatchFrame })
local hatchQueue = {}
local hatching = false
local hatchCracks = {}

local function addCrack()
	local c = new("Frame", {
		Size = UDim2.new(0, math.random(22, 46), 0, 3),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(math.random(25, 75) / 100, 0, math.random(20, 80) / 100, 0),
		Rotation = math.random(-70, 70),
		BackgroundColor3 = Color3.fromRGB(40, 30, 20),
		BorderSizePixel = 0,
		ZIndex = 12,
		Parent = hatchEgg,
	})
	table.insert(hatchCracks, c)
end

local function wobble(times, angle, speed)
	for i = 1, times do
		local tw = TweenService:Create(hatchEgg, TweenInfo.new(speed, Enum.EasingStyle.Sine), { Rotation = (i % 2 == 0) and angle or -angle })
		tw:Play()
		tw.Completed:Wait()
	end
	local back = TweenService:Create(hatchEgg, TweenInfo.new(speed), { Rotation = 0 })
	back:Play()
	back.Completed:Wait()
end

local function playHatch()
	if hatching or #hatchQueue == 0 then
		return
	end
	hatching = true
	local entry = table.remove(hatchQueue, 1)
	local pet = entry.Pet
	local color = Config.Rarities[pet.Rarity].Color

	-- Farbe vom Ei (oder Truhe / Geschenk)
	local eggColor = Color3.fromRGB(240, 240, 220)
	local eggInfo = Config.Eggs[tostring(entry.Source)]
	if eggInfo then
		eggColor = eggInfo.Color
	elseif tostring(entry.Source):find("truhe") or tostring(entry.Source):find("Truhe") then
		eggColor = Color3.fromRGB(150, 95, 45)
	end

	for _, c in ipairs(hatchCracks) do
		c:Destroy()
	end
	hatchCracks = {}
	hatchFrame.Visible = true
	hatchSource.Text = tostring(entry.Source or "")
	hatchEgg.Visible = true
	hatchEgg.BackgroundColor3 = eggColor
	hatchEgg.Rotation = 0
	hatchPet.Visible = false
	hatchFlash.BackgroundTransparency = 1
	hatchName.Text = ""
	hatchInfo.Text = ""

	-- 1. Ei wackelt, bekommt immer mehr Risse und wackelt immer staerker
	wobble(3, 8, 0.12)
	addCrack()
	addCrack()
	task.wait(0.15)
	wobble(4, 14, 0.09)
	for _ = 1, 3 do
		addCrack()
	end
	task.wait(0.15)
	wobble(6, 20, 0.06)
	for _ = 1, 4 do
		addCrack()
	end
	task.wait(0.1)

	-- 2. Ei platzt auf: Blitz!
	hatchFlash.BackgroundTransparency = 0
	hatchEgg.Visible = false
	TweenService:Create(hatchFlash, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()

	-- 3. Pet springt heraus
	hatchPet.BackgroundColor3 = color
	hatchPet.Visible = true
	hatchPetScale.Scale = 0.1
	TweenService:Create(hatchPetScale, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	hatchName.Text = pet.Name
	hatchName.TextColor3 = color
	hatchInfo.Text = pet.Rarity .. "  |  Power " .. Config.FormatNumber(pet.Power) .. "  |  " .. tostring(entry.Chance) .. "%"
	task.wait(2.2)
	hatchFrame.Visible = false
	hatching = false
	playHatch()
end

R("HatchResult").OnClientEvent:Connect(function(pet, chance, source)
	if not pet then
		return
	end
	table.insert(hatchQueue, { Pet = pet, Chance = chance, Source = source })
	task.spawn(playHatch)
end)

-- ============================================================
--  "+Kristalle" ANZEIGE
-- ============================================================
R("HitEffect").OnClientEvent:Connect(function(position, amount, big)
	local anchor = new("Part", {
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		Transparency = 1,
		Size = Vector3.new(1, 1, 1),
		Position = position + Vector3.new(0, 3, 0),
		Parent = workspace,
	})
	local bb = new("BillboardGui", { Size = UDim2.new(0, big and 300 or 160, 0, big and 70 or 40), AlwaysOnTop = true, Parent = anchor })
	local l = label({ Size = UDim2.new(1, 0, 1, 0), Text = "+" .. Config.FormatNumber(amount), TextColor3 = Color3.fromRGB(150, 230, 255), TextStrokeTransparency = 0, MaxText = 60, Parent = bb })
	TweenService:Create(anchor, TweenInfo.new(1.2), { Position = anchor.Position + Vector3.new(0, 6, 0) }):Play()
	TweenService:Create(l, TweenInfo.new(1.2), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	task.delay(1.3, function()
		anchor:Destroy()
	end)
end)

-- Schadens-Zahl ueber dem getroffenen Monster
R("DamagePop").OnClientEvent:Connect(function(position, amount)
	local anchor = new("Part", {
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		Transparency = 1,
		Size = Vector3.new(1, 1, 1),
		Position = position + Vector3.new(math.random(-20, 20) / 10, 1, math.random(-20, 20) / 10),
		Parent = workspace,
	})
	local bb = new("BillboardGui", { Size = UDim2.new(0, 110, 0, 36), AlwaysOnTop = true, Parent = anchor })
	local l = label({ Size = UDim2.new(1, 0, 1, 0), Text = "-" .. Config.FormatNumber(amount), TextColor3 = Color3.fromRGB(255, 230, 90), TextStrokeTransparency = 0, MaxText = 30, Parent = bb })
	TweenService:Create(anchor, TweenInfo.new(0.7), { Position = anchor.Position + Vector3.new(0, 4, 0) }):Play()
	TweenService:Create(l, TweenInfo.new(0.7), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	task.delay(0.8, function()
		anchor:Destroy()
	end)
end)

-- ============================================================
--  TABS
-- ============================================================
local Tabs = {}
local StaticTabs = { Admin = true } -- werden bei Daten-Updates nicht neu gebaut
local confirmDelete = nil

local function otherPlayers()
	local list = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player then
			table.insert(list, p)
		end
	end
	return list
end

local function countTable(t)
	local n = 0
	for _ in pairs(t) do
		n = n + 1
	end
	return n
end

Tabs.Pets = function()
	panelTitle.Text = "Deine Pets"
	local list = {}
	for id, pet in pairs(Data.Pets) do
		table.insert(list, { Id = id, Pet = pet })
	end
	table.sort(list, function(a, b)
		return a.Pet.Power > b.Pet.Power
	end)
	local equipped = {}
	for _, id in ipairs(Data.Equipped) do
		equipped[id] = true
	end

	infoText("Ausgeruestet: " .. #Data.Equipped .. "/" .. Config.MaxEquippedPets .. "   |   Pets: " .. #list .. "/" .. Config.MaxPets, COLORS.White, 26)
	bigButton("Beste Pets ausruesten", COLORS.Blue, function()
		R("EquipBest"):FireServer()
	end)
	if #list == 0 then
		infoText("Noch keine Pets! Kauf ein Ei (Taste E am Eier-Stand), oeffne Truhen oder besiege Bosse!", COLORS.Yellow, 60)
	end
	for _, entry in ipairs(list) do
		local pet = entry.Pet
		local r = row(54)
		local color = Config.Rarities[pet.Rarity].Color
		new("Frame", { Size = UDim2.new(0, 8, 1, -12), Position = UDim2.new(0, 6, 0, 6), BackgroundColor3 = color, Parent = r }, { corner(4) })
		label({ Size = UDim2.new(0.44, 0, 0, 28), Position = UDim2.new(0, 22, 0, 2), Text = pet.Name, TextColor3 = color, TextXAlignment = Enum.TextXAlignment.Left, MaxText = 24, Parent = r })
		label({ Size = UDim2.new(0.44, 0, 0, 20), Position = UDim2.new(0, 22, 0, 30), Text = pet.Rarity .. " | Power " .. Config.FormatNumber(pet.Power), TextColor3 = Color3.fromRGB(200, 200, 200), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 16, Parent = r })
		if equipped[entry.Id] then
			button({ Size = UDim2.new(0.25, 0, 0, 40), Position = UDim2.new(0.5, 0, 0, 7), Text = "Ablegen", BackgroundColor3 = COLORS.Gray, Parent = r }, function()
				R("UnequipPet"):FireServer(entry.Id)
			end)
		else
			button({ Size = UDim2.new(0.25, 0, 0, 40), Position = UDim2.new(0.5, 0, 0, 7), Text = "Ausruesten", BackgroundColor3 = COLORS.Green, Parent = r }, function()
				R("EquipPet"):FireServer(entry.Id)
			end)
		end
		local del
		del = button({ Size = UDim2.new(0.2, 0, 0, 40), Position = UDim2.new(0.78, 0, 0, 7), Text = "Loeschen", BackgroundColor3 = COLORS.Red, Parent = r }, function()
			if confirmDelete == "p" .. entry.Id then
				confirmDelete = nil
				R("DeletePet"):FireServer(entry.Id)
			else
				confirmDelete = "p" .. entry.Id
				del.Text = "Sicher?"
			end
		end)
	end
end

Tabs.Schwerter = function()
	panelTitle.Text = "Schwerter"
	infoText("Schwerter machen Schaden an Monstern UND Kristallen. Seltene gibt es nur als Monster-Beute!", COLORS.Yellow, 44)

	infoText("Deine Schwerter (" .. countTable(Data.Swords) .. "/" .. Config.MaxSwords .. ")", COLORS.White, 28)
	local list = {}
	for id, item in pairs(Data.Swords) do
		local s = Config.GetSword(item.Name)
		if s then
			table.insert(list, { Id = id, Sword = s })
		end
	end
	table.sort(list, function(a, b)
		return a.Sword.Damage > b.Sword.Damage
	end)
	for _, entry in ipairs(list) do
		local s = entry.Sword
		local color = Config.Rarities[s.Rarity].Color
		local r = row(54)
		new("Frame", { Size = UDim2.new(0, 8, 1, -12), Position = UDim2.new(0, 6, 0, 6), BackgroundColor3 = s.Color, Parent = r }, { corner(4) })
		label({ Size = UDim2.new(0.44, 0, 0, 28), Position = UDim2.new(0, 22, 0, 2), Text = s.Name, TextColor3 = color, TextXAlignment = Enum.TextXAlignment.Left, MaxText = 24, Parent = r })
		label({ Size = UDim2.new(0.44, 0, 0, 20), Position = UDim2.new(0, 22, 0, 30), Text = s.Rarity .. " | Schaden " .. Config.FormatNumber(s.Damage), TextColor3 = Color3.fromRGB(200, 200, 200), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 16, Parent = r })
		if Data.EquippedSword == entry.Id then
			button({ Size = UDim2.new(0.25, 0, 0, 40), Position = UDim2.new(0.5, 0, 0, 7), Text = "In der Hand", BackgroundColor3 = COLORS.Gray, Parent = r })
		else
			button({ Size = UDim2.new(0.25, 0, 0, 40), Position = UDim2.new(0.5, 0, 0, 7), Text = "Nehmen", BackgroundColor3 = COLORS.Green, Parent = r }, function()
				R("EquipSword"):FireServer(entry.Id)
			end)
		end
		local del
		del = button({ Size = UDim2.new(0.2, 0, 0, 40), Position = UDim2.new(0.78, 0, 0, 7), Text = "Loeschen", BackgroundColor3 = COLORS.Red, Parent = r }, function()
			if confirmDelete == "s" .. entry.Id then
				confirmDelete = nil
				R("DeleteSword"):FireServer(entry.Id)
			else
				confirmDelete = "s" .. entry.Id
				del.Text = "Sicher?"
			end
		end)
	end

	infoText("Schwert-Shop", COLORS.White, 30)
	for _, s in ipairs(Config.Swords) do
		if s.Price and s.Price > 0 then
			local r = row(54)
			label({ Size = UDim2.new(0.6, 0, 0, 28), Position = UDim2.new(0, 12, 0, 2), Text = s.Name, TextColor3 = Config.Rarities[s.Rarity].Color, TextXAlignment = Enum.TextXAlignment.Left, MaxText = 24, Parent = r })
			label({ Size = UDim2.new(0.6, 0, 0, 20), Position = UDim2.new(0, 12, 0, 30), Text = "Schaden " .. Config.FormatNumber(s.Damage) .. " | Preis " .. Config.FormatNumber(s.Price), TextColor3 = Color3.fromRGB(200, 200, 200), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 16, Parent = r })
			local canBuy = Data.Crystals >= s.Price
			button({ Size = UDim2.new(0.3, 0, 0, 40), Position = UDim2.new(0.68, 0, 0, 7), Text = "Kaufen", BackgroundColor3 = canBuy and COLORS.Green or COLORS.Red, Parent = r }, function()
				R("BuySword"):FireServer(s.Name)
			end)
		end
	end
end

Tabs.Welten = function()
	panelTitle.Text = "Welten"
	infoText("Neue Welten = staerkere Monster, bessere Kristalle, Eier und Truhen! In der Lobby gibt es Portale.", COLORS.Yellow, 44)
	bigButton("Zur Lobby", Color3.fromRGB(120, 200, 255), function()
		R("Teleport"):FireServer("Lobby")
		panel.Visible = false
		CurrentTab = nil
	end)
	for i, zone in ipairs(Config.Zones) do
		local r = row(58)
		r.BackgroundColor3 = zone.Ground:Lerp(Color3.new(0, 0, 0), 0.55)
		label({ Size = UDim2.new(0.6, 0, 0, 28), Position = UDim2.new(0, 12, 0, 2), Text = zone.Name, TextXAlignment = Enum.TextXAlignment.Left, MaxText = 24, Parent = r })
		label({ Size = UDim2.new(0.6, 0, 0, 22), Position = UDim2.new(0, 12, 0, 32), Text = "Monster: " .. table.concat(zone.Monsters, ", ") .. " | Boss: " .. zone.Boss, TextColor3 = Color3.fromRGB(210, 210, 210), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 14, Parent = r })
		if Data.Zones[zone.Name] then
			button({ Size = UDim2.new(0.3, 0, 0, 40), Position = UDim2.new(0.68, 0, 0, 9), Text = "Teleport", BackgroundColor3 = COLORS.Blue, Parent = r }, function()
				R("Teleport"):FireServer(zone.Name)
				panel.Visible = false
				CurrentTab = nil
			end)
		else
			local prev = Config.Zones[i - 1]
			if prev and not Data.Zones[prev.Name] then
				button({ Size = UDim2.new(0.3, 0, 0, 40), Position = UDim2.new(0.68, 0, 0, 9), Text = "Gesperrt", BackgroundColor3 = COLORS.Gray, Parent = r })
			else
				local canBuy = Data.Crystals >= zone.Price
				button({ Size = UDim2.new(0.3, 0, 0, 40), Position = UDim2.new(0.68, 0, 0, 9), Text = "Kaufen: " .. Config.FormatNumber(zone.Price), BackgroundColor3 = canBuy and COLORS.Green or COLORS.Red, Parent = r }, function()
					R("UnlockZone"):FireServer(zone.Name)
				end)
			end
		end
	end
end

Tabs.Rebirth = function()
	panelTitle.Text = "Rebirth"
	local cost = Config.GetRebirthCost(Data.Rebirths)
	local nextMult = 1 + (Data.Rebirths + 1) * Config.RebirthBonus
	infoText("Rebirths: " .. Data.Rebirths .. "   |   Monster besiegt: " .. Config.FormatNumber(Data.Kills or 0), COLORS.Yellow, 34)
	infoText("Bei einem Rebirth verlierst du deine Kristalle und Welten. Deine PETS und SCHWERTER BEHAELTST DU!", COLORS.White, 60)
	infoText("Danach bekommst du fuer immer x" .. nextMult .. " Kristalle!", Color3.fromRGB(150, 255, 150), 30)
	infoText("Kosten: " .. Config.FormatNumber(cost) .. " Kristalle", Color3.fromRGB(150, 230, 255), 30)
	bigButton("REBIRTH!", Data.Crystals >= cost and COLORS.Yellow or COLORS.Gray, function()
		R("Rebirth"):FireServer()
	end)
end

Tabs.Party = function()
	panelTitle.Text = "Party"
	infoText("In einer Party bekommt ihr alle +" .. math.floor(Config.PartyBonus * 100) .. "% Kristalle! Bosse besiegt ihr zusammen viel schneller.", COLORS.Yellow, 44)
	if PartyInfo.InParty then
		infoText("Deine Party (Leader: " .. PartyInfo.Leader .. ")", COLORS.White, 28)
		for _, name in ipairs(PartyInfo.Members) do
			local r = row(46)
			label({ Size = UDim2.new(0.6, 0, 1, 0), Position = UDim2.new(0, 12, 0, 0), Text = name, TextXAlignment = Enum.TextXAlignment.Left, MaxText = 22, Parent = r })
			if name ~= player.Name then
				button({ Size = UDim2.new(0.3, 0, 0, 34), Position = UDim2.new(0.68, 0, 0, 6), Text = "Hinteleportieren", BackgroundColor3 = COLORS.Blue, Parent = r }, function()
					R("PartyTeleport"):FireServer(name)
				end)
			end
		end
		bigButton("Party verlassen", COLORS.Red, function()
			R("PartyLeave"):FireServer()
		end)
	else
		infoText("Du bist in keiner Party. Du kannst auch alleine spielen!", COLORS.White, 26)
	end
	infoText("Spieler einladen:", COLORS.White, 28)
	local others = otherPlayers()
	if #others == 0 then
		infoText("Keine anderen Spieler auf dem Server.", Color3.fromRGB(180, 180, 180), 26)
	end
	for _, p in ipairs(others) do
		local r = row(46)
		label({ Size = UDim2.new(0.6, 0, 1, 0), Position = UDim2.new(0, 12, 0, 0), Text = p.Name, TextXAlignment = Enum.TextXAlignment.Left, MaxText = 22, Parent = r })
		button({ Size = UDim2.new(0.3, 0, 0, 34), Position = UDim2.new(0.68, 0, 0, 6), Text = "Einladen", BackgroundColor3 = COLORS.Green, Parent = r }, function()
			R("PartyInvite"):FireServer(p)
		end)
	end
end

Tabs.Trade = function()
	panelTitle.Text = "Trading"
	infoText("Tausche Pets und Schwerter mit anderen Spielern!", COLORS.Yellow, 26)
	local others = otherPlayers()
	if #others == 0 then
		infoText("Keine anderen Spieler auf dem Server.", Color3.fromRGB(180, 180, 180), 26)
	end
	for _, p in ipairs(others) do
		local r = row(46)
		label({ Size = UDim2.new(0.6, 0, 1, 0), Position = UDim2.new(0, 12, 0, 0), Text = p.Name, TextXAlignment = Enum.TextXAlignment.Left, MaxText = 22, Parent = r })
		button({ Size = UDim2.new(0.3, 0, 0, 34), Position = UDim2.new(0.68, 0, 0, 6), Text = "Trade anfragen", BackgroundColor3 = COLORS.Blue, Parent = r }, function()
			R("TradeRequest"):FireServer(p)
		end)
	end
end

local function admin(action, arg)
	R("Admin"):FireServer(action, arg)
end

Tabs.Admin = function()
	panelTitle.Text = "ADMIN-MENUE"
	infoText("ADMIN ABUSE", COLORS.Pink, 32)
	infoText("1. Ankuendigen (mit Countdown)  2. Es startet automatisch!", COLORS.White, 26)
	buttonRow({
		{ "In 30 Sek", COLORS.Pink, function() admin("Announce", 30) end },
		{ "In 1 Min", COLORS.Pink, function() admin("Announce", 60) end },
		{ "In 5 Min", COLORS.Pink, function() admin("Announce", 300) end },
	})
	buttonRow({
		{ "JETZT STARTEN", COLORS.Green, function() admin("Start") end },
		{ "Beenden", COLORS.Red, function() admin("Stop") end },
	})

	infoText("Riesen-Nachricht an alle", COLORS.Yellow, 28)
	local msgRow = new("Frame", { Size = UDim2.new(1, -10, 0, 44), BackgroundTransparency = 1, LayoutOrder = nextOrder(), Parent = content })
	local box = new("TextBox", {
		Size = UDim2.new(0.72, -6, 1, 0),
		BackgroundColor3 = Color3.fromRGB(240, 240, 250),
		TextColor3 = Color3.new(0, 0, 0),
		PlaceholderText = "Schreib hier deine Nachricht...",
		Text = "",
		ClearTextOnFocus = false,
		Font = Enum.Font.FredokaOne,
		TextScaled = true,
		Parent = msgRow,
	}, { corner(8) })
	new("UITextSizeConstraint", { MaxTextSize = 22, Parent = box })
	button({ Size = UDim2.new(0.28, 0, 1, 0), Position = UDim2.new(0.72, 0, 0, 0), Text = "Senden", BackgroundColor3 = COLORS.Blue, Parent = msgRow }, function()
		if #box.Text > 0 then
			admin("Message", box.Text)
			box.Text = ""
		end
	end)

	infoText("Spawnen (in deiner Welt)", COLORS.Yellow, 28)
	buttonRow({
		{ "Kristall-Regen", Color3.fromRGB(80, 180, 255), function() admin("CrystalRain") end },
		{ "Goldtruhen", Color3.fromRGB(220, 170, 30), function() admin("ChestRain") end },
	})
	buttonRow({
		{ "Riesenkristall", Color3.fromRGB(120, 200, 255), function() admin("Giant") end },
		{ "ADMIN-TITAN", COLORS.Red, function() admin("MegaBoss") end },
	})

	infoText("Boosts fuer alle", COLORS.Yellow, 28)
	buttonRow({
		{ "x2", COLORS.Green, function() admin("Boost", 2) end },
		{ "x5", COLORS.Green, function() admin("Boost", 5) end },
		{ "x10", COLORS.Green, function() admin("Boost", 10) end },
		{ "Aus (x1)", COLORS.Gray, function() admin("Boost", 1) end },
	})
	buttonRow({
		{ "Mond-Schwerkraft", Color3.fromRGB(150, 120, 255), function() admin("LowGravity") end },
		{ "Super-Speed", Color3.fromRGB(255, 140, 60), function() admin("Speed") end },
		{ "Alle zu mir", COLORS.Blue, function() admin("TeleportAll") end },
	})

	infoText("Geschenke fuer ALLE", COLORS.Yellow, 28)
	local petButtons = {}
	for _, p in ipairs(Config.AdminPets) do
		table.insert(petButtons, { p.Name, COLORS.Pink, function() admin("GivePet", p.Name) end })
	end
	buttonRow(petButtons)
	buttonRow({
		{ "Admin-Klinge", COLORS.Pink, function() admin("GiveSword", "Admin-Klinge") end },
		{ "Drachenklinge", Color3.fromRGB(255, 60, 120), function() admin("GiveSword", "Drachenklinge") end },
	})
	buttonRow({
		{ "+10K Kristalle", Color3.fromRGB(80, 180, 255), function() admin("GiveCrystals", 10000) end },
		{ "+1M Kristalle", Color3.fromRGB(80, 180, 255), function() admin("GiveCrystals", 1000000) end },
	})
end

local function renderTab(force)
	if not CurrentTab or not Data then
		return
	end
	if StaticTabs[CurrentTab] and not force then
		return
	end
	local pos = content.CanvasPosition
	clearContent()
	orderCounter = 0
	Tabs[CurrentTab]()
	content.CanvasPosition = pos
end

local function openTab(name)
	if CurrentTab == name and panel.Visible then
		panel.Visible = false
		CurrentTab = nil
		return
	end
	CurrentTab = name
	confirmDelete = nil
	panel.Visible = true
	content.CanvasPosition = Vector2.new(0, 0)
	renderTab(true)
end

local menuButtons = {
	{ "Pets", Color3.fromRGB(255, 120, 180) },
	{ "Schwerter", Color3.fromRGB(255, 170, 60) },
	{ "Welten", Color3.fromRGB(80, 200, 120) },
	{ "Rebirth", COLORS.Yellow },
	{ "Party", Color3.fromRGB(120, 160, 255) },
	{ "Trade", Color3.fromRGB(180, 110, 255) },
}
for i, info in ipairs(menuButtons) do
	button({ Size = UDim2.new(1, 0, 0, 44), Text = info[1], BackgroundColor3 = info[2], LayoutOrder = i, MaxText = 24, Parent = menu }, function()
		openTab(info[1])
	end)
end

local autoButton
autoButton = button({ Size = UDim2.new(1, 0, 0, 44), Text = "Auto: AUS", BackgroundColor3 = COLORS.Gray, LayoutOrder = 50, MaxText = 22, Parent = menu }, function()
	AutoAttack = not AutoAttack
	autoButton.Text = AutoAttack and "Auto: AN" or "Auto: AUS"
	autoButton.BackgroundColor3 = AutoAttack and COLORS.Green or COLORS.Gray
end)

local adminButton = button({ Size = UDim2.new(1, 0, 0, 50), Text = "ADMIN", BackgroundColor3 = COLORS.Pink, LayoutOrder = 99, MaxText = 26, Visible = false, Parent = menu }, function()
	openTab("Admin")
end)

Players.PlayerAdded:Connect(function()
	if CurrentTab == "Party" or CurrentTab == "Trade" then
		renderTab()
	end
end)
Players.PlayerRemoving:Connect(function()
	task.wait()
	if CurrentTab == "Party" or CurrentTab == "Trade" then
		renderTab()
	end
end)

-- ============================================================
--  TRADE-FENSTER
-- ============================================================
local tradeFrame = new("Frame", {
	Size = UDim2.new(0, 640, 0, 430),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	BackgroundColor3 = COLORS.Panel,
	Visible = false,
	ZIndex = 5,
	Parent = gui,
}, { corner(16), stroke(Color3.fromRGB(180, 110, 255), 3) })
scaled(tradeFrame)

local tradeTitle = label({ Size = UDim2.new(1, -20, 0, 40), Position = UDim2.new(0, 10, 0, 6), Text = "Trade", ZIndex = 6, MaxText = 30, Parent = tradeFrame })

local function tradeColumn(x, title)
	label({ Size = UDim2.new(0.31, 0, 0, 26), Position = UDim2.new(x, 0, 0, 48), Text = title, ZIndex = 6, MaxText = 18, Parent = tradeFrame })
	return new("ScrollingFrame", {
		Size = UDim2.new(0.31, 0, 0, 270),
		Position = UDim2.new(x, 0, 0, 78),
		BackgroundColor3 = COLORS.Panel2,
		BorderSizePixel = 0,
		ScrollBarThickness = 6,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		ZIndex = 6,
		Parent = tradeFrame,
	}, { corner(10), new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }) })
end

local invColumn = tradeColumn(0.02, "Dein Inventar (klicken)")
local myColumn = tradeColumn(0.345, "Dein Angebot")
local theirColumn = tradeColumn(0.67, "Sein Angebot")

local tradeStatus = label({ Size = UDim2.new(0.5, 0, 0, 30), Position = UDim2.new(0.02, 0, 1, -66), Text = "", TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6, MaxText = 18, Parent = tradeFrame })
local tradeAcceptBtn = button({ Size = UDim2.new(0.22, 0, 0, 44), Position = UDim2.new(0.53, 0, 1, -56), Text = "Annehmen", BackgroundColor3 = COLORS.Green, ZIndex = 6, Parent = tradeFrame }, function()
	R("TradeAccept"):FireServer()
end)
button({ Size = UDim2.new(0.21, 0, 0, 44), Position = UDim2.new(0.77, 0, 1, -56), Text = "Abbrechen", BackgroundColor3 = COLORS.Red, ZIndex = 6, Parent = tradeFrame }, function()
	R("TradeCancel"):FireServer()
end)

local function clearColumn(sf)
	for _, c in ipairs(sf:GetChildren()) do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
end

local function itemButton(parent, item, order, onClick)
	local color = Config.Rarities[item.Rarity].Color
	local prefix = (item.Kind == "Sword") and "[Schwert] " or ""
	local stat = (item.Kind == "Sword") and " (Schaden " or " (Power "
	return button({
		Size = UDim2.new(1, -8, 0, 36),
		Text = prefix .. item.Name .. stat .. Config.FormatNumber(item.Power) .. ")",
		BackgroundColor3 = color:Lerp(Color3.new(0, 0, 0), 0.45),
		LayoutOrder = order,
		ZIndex = 7,
		MaxText = 15,
		Parent = parent,
	}, onClick)
end

local function renderTrade()
	tradeFrame.Visible = TradeState.Active
	if not TradeState.Active or not Data then
		return
	end
	tradeTitle.Text = "Trade mit " .. TradeState.Partner

	local myPets, mySwords, offered = {}, {}, {}
	for _, item in ipairs(TradeState.MyOffer) do
		if item.Kind == "Sword" then
			table.insert(mySwords, item.Id)
		else
			table.insert(myPets, item.Id)
		end
		offered[item.Kind .. item.Id] = true
	end

	local function sendOffer(pets, swords)
		R("TradeSetOffer"):FireServer(pets, swords)
	end

	-- Inventar
	clearColumn(invColumn)
	local list = {}
	for id, pet in pairs(Data.Pets) do
		if not offered["Pet" .. id] then
			table.insert(list, { Kind = "Pet", Id = id, Name = pet.Name, Rarity = pet.Rarity, Power = pet.Power })
		end
	end
	for id, item in pairs(Data.Swords) do
		local s = Config.GetSword(item.Name)
		if s and not offered["Sword" .. id] then
			table.insert(list, { Kind = "Sword", Id = id, Name = s.Name, Rarity = s.Rarity, Power = s.Damage })
		end
	end
	table.sort(list, function(a, b)
		if a.Kind ~= b.Kind then
			return a.Kind == "Pet"
		end
		return a.Power > b.Power
	end)
	for i, item in ipairs(list) do
		itemButton(invColumn, item, i, function()
			local pets, swords = table.clone(myPets), table.clone(mySwords)
			if item.Kind == "Sword" then
				table.insert(swords, item.Id)
			else
				table.insert(pets, item.Id)
			end
			sendOffer(pets, swords)
		end)
	end

	-- Mein Angebot (klicken = wieder rausnehmen)
	clearColumn(myColumn)
	for i, item in ipairs(TradeState.MyOffer) do
		itemButton(myColumn, item, i, function()
			local pets, swords = {}, {}
			for _, id in ipairs(myPets) do
				if not (item.Kind == "Pet" and id == item.Id) then
					table.insert(pets, id)
				end
			end
			for _, id in ipairs(mySwords) do
				if not (item.Kind == "Sword" and id == item.Id) then
					table.insert(swords, id)
				end
			end
			sendOffer(pets, swords)
		end)
	end

	clearColumn(theirColumn)
	for i, item in ipairs(TradeState.TheirOffer) do
		itemButton(theirColumn, item, i, nil)
	end

	local status = ""
	if TradeState.MyAccepted then
		status = "Du hast angenommen. "
	end
	if TradeState.TheirAccepted then
		status = status .. TradeState.Partner .. " hat angenommen!"
	end
	if status == "" then
		status = "Pruefe das Angebot genau!"
	end
	tradeStatus.Text = status
	tradeAcceptBtn.BackgroundColor3 = TradeState.MyAccepted and COLORS.Gray or COLORS.Green
end

R("TradeUpdate").OnClientEvent:Connect(function(state)
	TradeState = state
	if state.Active then
		panel.Visible = false
		CurrentTab = nil
	end
	renderTrade()
end)

-- ============================================================
--  DATEN VOM SERVER
-- ============================================================
local function updateTopBar()
	if not Data then
		return
	end
	crystalLabel.Text = "Kristalle: " .. Config.FormatNumber(Data.Crystals)
	bonusLabel.Text = "Bonus x" .. string.format("%.2f", Multiplier) .. "  |  Schwert " .. Config.FormatNumber(SwordDamage) .. "  |  Pets " .. Config.FormatNumber(PetPower) .. "/s"
end

R("DataUpdate").OnClientEvent:Connect(function(data, mult, petPower, swordDamage, isAdmin)
	Data = data
	Multiplier = mult
	PetPower = petPower
	SwordDamage = swordDamage
	IsAdmin = isAdmin == true
	adminButton.Visible = IsAdmin
	updateTopBar()
	renderTab()
	renderTrade()
end)

R("PartyUpdate").OnClientEvent:Connect(function(info)
	PartyInfo = info
	if info.InParty then
		partyLabel.Text = "Party (+" .. math.floor(Config.PartyBonus * 100) .. "%):\n" .. table.concat(info.Members, "\n")
	else
		partyLabel.Text = ""
	end
	if CurrentTab == "Party" then
		renderTab()
	end
end)

R("AdminState").OnClientEvent:Connect(function(state)
	AdminState = state
end)

-- ============================================================
--  ADMIN-ABUSE-BANNER + REGENBOGEN-HIMMEL
-- ============================================================
local colorFx = Instance.new("ColorCorrectionEffect")
colorFx.Name = "AdminAbuseColors"
colorFx.Enabled = false
colorFx.Parent = Lighting

local function formatTime(seconds)
	seconds = math.max(0, math.floor(seconds))
	return string.format("%d:%02d", math.floor(seconds / 60), seconds % 60)
end

RunService.RenderStepped:Connect(function()
	local now = workspace:GetServerTimeNow()
	local rainbow = Color3.fromHSV((os.clock() * 0.25) % 1, 0.8, 1)
	if AdminState.Active then
		abuseBanner.Visible = true
		abuseBanner.Text = "ADMIN ABUSE AKTIV!  x" .. tostring(AdminState.Boost) .. " Kristalle  |  noch " .. formatTime(AdminState.EndAt - now)
		abuseBanner.TextColor3 = rainbow
		bannerStroke.Color = rainbow
		colorFx.Enabled = true
		colorFx.TintColor = Color3.new(1, 1, 1):Lerp(rainbow, 0.15)
		colorFx.Saturation = 0.3
	elseif AdminState.Announced then
		abuseBanner.Visible = true
		abuseBanner.Text = "ADMIN ABUSE startet in " .. formatTime(AdminState.StartAt - now) .. "!"
		abuseBanner.TextColor3 = rainbow
		bannerStroke.Color = rainbow
		colorFx.Enabled = false
	else
		abuseBanner.Visible = false
		colorFx.Enabled = false
	end
	if bigMsgFrame.Visible then
		bigMsgStroke.Color = rainbow
		avatarStroke.Color = rainbow
	end
end)

-- ============================================================
--  ANGREIFEN (Schwert schwingen / Auto)
-- ============================================================
local function getRoot()
	local char = player.Character
	return char and char:FindFirstChild("HumanoidRootPart")
end

local function findTarget(part)
	local obj = part
	while obj and obj ~= workspace do
		if obj.Parent == TargetFolder then
			return obj
		end
		obj = obj.Parent
	end
	return nil
end

local function tryAttack(model)
	if model and model.Parent == TargetFolder then
		R("Attack"):FireServer(model)
		return true
	end
	return false
end

-- Schlagen geht mit dem Schwert-Werkzeug: klicken oder tippen schwingt es
-- (das macht Roblox selbst ueber das Tool, der Server prueft die Treffer)

-- Auto: greift das naechste Ziel in der Naehe an
task.spawn(function()
	while true do
		task.wait(Config.HitCooldown + 0.05)
		if AutoAttack and Data then
			local root = getRoot()
			if root then
				local best, bestDist = nil, Config.HitRange
				for _, m in ipairs(TargetFolder:GetChildren()) do
					local main = m.PrimaryPart
					if main and Data.Zones[m:GetAttribute("Zone")] then
						local d = (main.Position - root.Position).Magnitude - main.Size.Y / 2
						if d < bestDist then
							best, bestDist = m, d
						end
					end
				end
				if best then
					tryAttack(best)
				end
			end
		end
	end
end)

-- Groesse an den Bildschirm anpassen (auch wenn man das Handy dreht)
local function watchCamera()
	local camera = workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
	end
	updateScale()
end
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCamera)
watchCamera()

print("Client geladen!")
