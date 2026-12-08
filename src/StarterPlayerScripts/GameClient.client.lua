-- ============================================================
--  PET EXPEDITION SIMULATOR - Client
--  (LocalScript in StarterPlayer > StarterPlayerScripts, Name: "GameClient")
--  Baut die ganze Benutzeroberflaeche (Menues, Buttons, Trade-Fenster ...)
-- ============================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local mouse = player:GetMouse()
local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local CrystalFolder = workspace:WaitForChild("Crystals")

local function R(name)
	return Remotes:WaitForChild(name)
end

-- Zustand
local Data = nil
local Multiplier = 1
local PetPower = 0
local PartyInfo = { InParty = false }
local TradeState = { Active = false }
local CurrentTab = nil
local AutoMine = false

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
	Parent = player:WaitForChild("PlayerGui"),
})

-- Kristall-Anzeige oben
local topBar = new("Frame", {
	Size = UDim2.new(0, 320, 0, 70),
	Position = UDim2.new(0.5, -160, 0, 8),
	BackgroundColor3 = COLORS.Panel,
	BackgroundTransparency = 0.1,
	Parent = gui,
}, { corner(14), stroke(Color3.fromRGB(120, 220, 255), 3) })

local crystalLabel = label({ Size = UDim2.new(1, -10, 0, 40), Position = UDim2.new(0, 5, 0, 2), Text = "Kristalle: 0", TextColor3 = Color3.fromRGB(150, 230, 255), MaxText = 34, Parent = topBar })
local bonusLabel = label({ Size = UDim2.new(1, -10, 0, 22), Position = UDim2.new(0, 5, 0, 44), Text = "", TextColor3 = Color3.fromRGB(220, 220, 220), MaxText = 18, Parent = topBar })

-- Party-Anzeige links oben
local partyLabel = label({
	Size = UDim2.new(0, 220, 0, 80),
	Position = UDim2.new(0, 10, 0, 60),
	Text = "",
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	TextScaled = false,
	TextSize = 18,
	TextWrapped = true,
	Parent = gui,
})

-- Menue-Buttons links
local menu = new("Frame", {
	Size = UDim2.new(0, 130, 0, 380),
	Position = UDim2.new(0, 10, 0.5, -170),
	BackgroundTransparency = 1,
	Parent = gui,
}, { new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })

-- Hauptfenster
local panel = new("Frame", {
	Size = UDim2.new(0, 560, 0, 400),
	Position = UDim2.new(0.5, -280, 0.5, -190),
	BackgroundColor3 = COLORS.Panel,
	Visible = false,
	Parent = gui,
}, { corner(16), stroke(Color3.fromRGB(120, 220, 255), 3) })
new("UISizeConstraint", { MaxSize = Vector2.new(560, 400), Parent = panel })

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
})

local function clearContent()
	for _, child in ipairs(content:GetChildren()) do
		if not child:IsA("UIListLayout") then
			child:Destroy()
		end
	end
	local layout = content:FindFirstChildOfClass("UIListLayout")
	if not layout then
		new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = content })
	end
end

local function row(order, height)
	return new("Frame", {
		Size = UDim2.new(1, -10, 0, height or 54),
		BackgroundColor3 = COLORS.Panel2,
		LayoutOrder = order,
		Parent = content,
	}, { corner(10) })
end

local function infoText(order, text, color, height)
	return label({ Size = UDim2.new(1, -10, 0, height or 30), Text = text, TextColor3 = color or COLORS.White, LayoutOrder = order, TextWrapped = true, MaxText = 22, Parent = content })
end

-- ============================================================
--  BENACHRICHTIGUNGEN
-- ============================================================
local notifyHolder = new("Frame", {
	Size = UDim2.new(0, 420, 0, 300),
	Position = UDim2.new(0.5, -210, 0, 86),
	BackgroundTransparency = 1,
	Parent = gui,
}, { new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center }) })

local notifyCount = 0
local function showNotify(text, color)
	notifyCount = notifyCount + 1
	local l = label({
		Size = UDim2.new(1, 0, 0, 34),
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
--  JA/NEIN-POPUP (Party- und Trade-Einladungen)
-- ============================================================
local popupQueue = {}
local popupOpen = false

local popup = new("Frame", {
	Size = UDim2.new(0, 360, 0, 150),
	Position = UDim2.new(1, -380, 1, -170),
	BackgroundColor3 = COLORS.Panel,
	Visible = false,
	Parent = gui,
}, { corner(14), stroke(COLORS.Yellow, 3) })
local popupText = label({ Size = UDim2.new(1, -20, 0, 80), Position = UDim2.new(0, 10, 0, 8), Text = "", TextWrapped = true, MaxText = 24, Parent = popup })
local popupYes, popupNo
local currentPopup = nil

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

popupYes = button({ Size = UDim2.new(0.45, 0, 0, 44), Position = UDim2.new(0.03, 0, 1, -54), Text = "Ja", BackgroundColor3 = COLORS.Green, Parent = popup }, function()
	closePopup(true)
end)
popupNo = button({ Size = UDim2.new(0.45, 0, 0, 44), Position = UDim2.new(0.52, 0, 1, -54), Text = "Nein", BackgroundColor3 = COLORS.Red, Parent = popup }, function()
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
--  EI-SCHLUEPF-ANIMATION
-- ============================================================
local hatchFrame = new("Frame", {
	Size = UDim2.new(0, 340, 0, 260),
	Position = UDim2.new(0.5, -170, 0.5, -130),
	BackgroundColor3 = COLORS.Panel,
	Visible = false,
	ZIndex = 10,
	Parent = gui,
}, { corner(20), stroke(COLORS.White, 4) })
local hatchEgg = new("Frame", {
	Size = UDim2.new(0, 110, 0, 140),
	Position = UDim2.new(0.5, -55, 0, 20),
	BackgroundColor3 = Color3.fromRGB(240, 240, 220),
	ZIndex = 11,
	Parent = hatchFrame,
}, { new("UICorner", { CornerRadius = UDim.new(0.5, 0) }), stroke(Color3.new(0, 0, 0), 3) })
local hatchName = label({ Size = UDim2.new(1, -20, 0, 40), Position = UDim2.new(0, 10, 0, 168), Text = "", ZIndex = 11, MaxText = 34, Parent = hatchFrame })
local hatchInfo = label({ Size = UDim2.new(1, -20, 0, 40), Position = UDim2.new(0, 10, 0, 208), Text = "", ZIndex = 11, MaxText = 22, Parent = hatchFrame })

R("HatchResult").OnClientEvent:Connect(function(pet, chance)
	local color = Config.Rarities[pet.Rarity].Color
	hatchFrame.Visible = true
	hatchEgg.BackgroundColor3 = Color3.fromRGB(240, 240, 220)
	hatchEgg.Rotation = 0
	hatchName.Text = "..."
	hatchName.TextColor3 = COLORS.White
	hatchInfo.Text = ""
	-- Ei wackelt
	for i = 1, 6 do
		local tw = TweenService:Create(hatchEgg, TweenInfo.new(0.08), { Rotation = (i % 2 == 0) and 15 or -15 })
		tw:Play()
		tw.Completed:Wait()
	end
	hatchEgg.Rotation = 0
	hatchEgg.BackgroundColor3 = color
	hatchName.Text = pet.Name
	hatchName.TextColor3 = color
	hatchInfo.Text = pet.Rarity .. "  |  Power " .. Config.FormatNumber(pet.Power) .. "  |  " .. tostring(chance) .. "%"
	task.wait(2.2)
	hatchFrame.Visible = false
end)

-- ============================================================
--  "+Kristalle" ANZEIGE BEIM ABBAUEN
-- ============================================================
R("MineEffect").OnClientEvent:Connect(function(position, amount, isGiant)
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
	local bb = new("BillboardGui", { Size = UDim2.new(0, isGiant and 300 or 160, 0, isGiant and 70 or 40), AlwaysOnTop = true, Parent = anchor })
	local l = label({ Size = UDim2.new(1, 0, 1, 0), Text = "+" .. Config.FormatNumber(amount), TextColor3 = Color3.fromRGB(150, 230, 255), TextStrokeTransparency = 0, MaxText = 60, Parent = bb })
	TweenService:Create(anchor, TweenInfo.new(1.2), { Position = anchor.Position + Vector3.new(0, 6, 0) }):Play()
	TweenService:Create(l, TweenInfo.new(1.2), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	task.delay(1.3, function()
		anchor:Destroy()
	end)
end)

-- ============================================================
--  TABS (Inhalt der Fenster)
-- ============================================================
local Tabs = {}
local confirmDelete = nil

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

	infoText(0, "Ausgeruestet: " .. #Data.Equipped .. "/" .. Config.MaxEquippedPets .. "   |   Pets: " .. #list .. "/" .. Config.MaxPets, COLORS.White, 26)
	button({ Size = UDim2.new(1, -10, 0, 40), Text = "Beste Pets ausruesten", BackgroundColor3 = COLORS.Blue, LayoutOrder = 1, Parent = content }, function()
		R("EquipBest"):FireServer()
	end)
	if #list == 0 then
		infoText(2, "Du hast noch keine Pets. Kauf ein Ei am Eier-Stand in der Welt (Taste E)!", COLORS.Yellow, 60)
	end

	for i, entry in ipairs(list) do
		local pet = entry.Pet
		local r = row(i + 10, 54)
		local color = Config.Rarities[pet.Rarity].Color
		new("Frame", { Size = UDim2.new(0, 8, 1, -12), Position = UDim2.new(0, 6, 0, 6), BackgroundColor3 = color, Parent = r }, { corner(4) })
		label({ Size = UDim2.new(0.42, 0, 0, 28), Position = UDim2.new(0, 22, 0, 2), Text = pet.Name, TextColor3 = color, TextXAlignment = Enum.TextXAlignment.Left, MaxText = 24, Parent = r })
		label({ Size = UDim2.new(0.42, 0, 0, 20), Position = UDim2.new(0, 22, 0, 30), Text = pet.Rarity .. " | Power " .. Config.FormatNumber(pet.Power), TextColor3 = Color3.fromRGB(200, 200, 200), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 16, Parent = r })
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
			if confirmDelete == entry.Id then
				confirmDelete = nil
				R("DeletePet"):FireServer(entry.Id)
			else
				confirmDelete = entry.Id
				del.Text = "Sicher?"
			end
		end)
	end
end

Tabs.Shop = function()
	panelTitle.Text = "Spitzhacken-Shop"
	local _, currentIndex = Config.GetPickaxe(Data.Pickaxe)
	infoText(0, "Bessere Spitzhacke = mehr Schaden pro Klick!", COLORS.Yellow, 26)
	for i, pick in ipairs(Config.Pickaxes) do
		local r = row(i, 54)
		label({ Size = UDim2.new(0.5, 0, 0, 28), Position = UDim2.new(0, 12, 0, 2), Text = pick.Name, TextXAlignment = Enum.TextXAlignment.Left, MaxText = 24, Parent = r })
		label({ Size = UDim2.new(0.5, 0, 0, 20), Position = UDim2.new(0, 12, 0, 30), Text = "Power " .. Config.FormatNumber(pick.Power) .. " | Preis " .. Config.FormatNumber(pick.Price), TextColor3 = Color3.fromRGB(200, 200, 200), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 16, Parent = r })
		if i == currentIndex then
			button({ Size = UDim2.new(0.3, 0, 0, 40), Position = UDim2.new(0.68, 0, 0, 7), Text = "Ausgeruestet", BackgroundColor3 = COLORS.Gray, Parent = r })
		elseif i < currentIndex then
			button({ Size = UDim2.new(0.3, 0, 0, 40), Position = UDim2.new(0.68, 0, 0, 7), Text = "Schlechter", BackgroundColor3 = COLORS.Gray, Parent = r })
		else
			local canBuy = Data.Crystals >= pick.Price
			button({ Size = UDim2.new(0.3, 0, 0, 40), Position = UDim2.new(0.68, 0, 0, 7), Text = "Kaufen", BackgroundColor3 = canBuy and COLORS.Green or COLORS.Red, Parent = r }, function()
				R("BuyPickaxe"):FireServer(pick.Name)
			end)
		end
	end
end

Tabs.Welten = function()
	panelTitle.Text = "Welten"
	infoText(0, "Neue Welten = bessere Kristalle und bessere Eier!", COLORS.Yellow, 26)
	for i, zone in ipairs(Config.Zones) do
		local r = row(i, 54)
		r.BackgroundColor3 = zone.Ground:Lerp(Color3.new(0, 0, 0), 0.55)
		label({ Size = UDim2.new(0.55, 0, 0, 28), Position = UDim2.new(0, 12, 0, 2), Text = zone.Name, TextXAlignment = Enum.TextXAlignment.Left, MaxText = 24, Parent = r })
		label({ Size = UDim2.new(0.55, 0, 0, 20), Position = UDim2.new(0, 12, 0, 30), Text = "Ei: " .. zone.Egg .. " | Kristalle: " .. table.concat(zone.Crystals, ", "), TextColor3 = Color3.fromRGB(210, 210, 210), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 14, Parent = r })
		if Data.Zones[zone.Name] then
			button({ Size = UDim2.new(0.3, 0, 0, 40), Position = UDim2.new(0.68, 0, 0, 7), Text = "Teleport", BackgroundColor3 = COLORS.Blue, Parent = r }, function()
				R("Teleport"):FireServer(zone.Name)
				panel.Visible = false
				CurrentTab = nil
			end)
		else
			local prev = Config.Zones[i - 1]
			if prev and not Data.Zones[prev.Name] then
				button({ Size = UDim2.new(0.3, 0, 0, 40), Position = UDim2.new(0.68, 0, 0, 7), Text = "Gesperrt", BackgroundColor3 = COLORS.Gray, Parent = r })
			else
				local canBuy = Data.Crystals >= zone.Price
				button({ Size = UDim2.new(0.3, 0, 0, 40), Position = UDim2.new(0.68, 0, 0, 7), Text = "Kaufen: " .. Config.FormatNumber(zone.Price), BackgroundColor3 = canBuy and COLORS.Green or COLORS.Red, Parent = r }, function()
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
	infoText(0, "Rebirths: " .. Data.Rebirths, COLORS.Yellow, 34)
	infoText(1, "Bei einem Rebirth verlierst du deine Kristalle, Welten und Spitzhacke. Deine PETS BEHAELTST DU!", COLORS.White, 60)
	infoText(2, "Danach bekommst du fuer immer x" .. nextMult .. " Kristalle!", Color3.fromRGB(150, 255, 150), 30)
	infoText(3, "Kosten: " .. Config.FormatNumber(cost) .. " Kristalle", Color3.fromRGB(150, 230, 255), 30)
	local canBuy = Data.Crystals >= cost
	button({ Size = UDim2.new(1, -10, 0, 50), Text = "REBIRTH!", BackgroundColor3 = canBuy and COLORS.Yellow or COLORS.Gray, LayoutOrder = 4, MaxText = 30, Parent = content }, function()
		R("Rebirth"):FireServer()
	end)
end

local function otherPlayers()
	local list = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player then
			table.insert(list, p)
		end
	end
	return list
end

Tabs.Party = function()
	panelTitle.Text = "Party"
	local order = 0
	local function nextOrder()
		order = order + 1
		return order
	end
	infoText(nextOrder(), "In einer Party bekommt ihr alle +" .. math.floor(Config.PartyBonus * 100) .. "% Kristalle!", COLORS.Yellow, 26)

	if PartyInfo.InParty then
		infoText(nextOrder(), "Deine Party (Leader: " .. PartyInfo.Leader .. ")", COLORS.White, 28)
		for _, name in ipairs(PartyInfo.Members) do
			local r = row(nextOrder(), 46)
			label({ Size = UDim2.new(0.6, 0, 1, 0), Position = UDim2.new(0, 12, 0, 0), Text = name, TextXAlignment = Enum.TextXAlignment.Left, MaxText = 22, Parent = r })
			if name ~= player.Name then
				button({ Size = UDim2.new(0.3, 0, 0, 34), Position = UDim2.new(0.68, 0, 0, 6), Text = "Hinteleportieren", BackgroundColor3 = COLORS.Blue, Parent = r }, function()
					R("PartyTeleport"):FireServer(name)
				end)
			end
		end
		button({ Size = UDim2.new(1, -10, 0, 40), Text = "Party verlassen", BackgroundColor3 = COLORS.Red, LayoutOrder = nextOrder(), Parent = content }, function()
			R("PartyLeave"):FireServer()
		end)
	else
		infoText(nextOrder(), "Du bist in keiner Party. Lade jemanden ein!", COLORS.White, 26)
	end

	infoText(nextOrder(), "Spieler einladen:", COLORS.White, 28)
	local others = otherPlayers()
	if #others == 0 then
		infoText(nextOrder(), "Keine anderen Spieler auf dem Server.", Color3.fromRGB(180, 180, 180), 26)
	end
	for _, p in ipairs(others) do
		local r = row(nextOrder(), 46)
		label({ Size = UDim2.new(0.6, 0, 1, 0), Position = UDim2.new(0, 12, 0, 0), Text = p.Name, TextXAlignment = Enum.TextXAlignment.Left, MaxText = 22, Parent = r })
		button({ Size = UDim2.new(0.3, 0, 0, 34), Position = UDim2.new(0.68, 0, 0, 6), Text = "Einladen", BackgroundColor3 = COLORS.Green, Parent = r }, function()
			R("PartyInvite"):FireServer(p)
		end)
	end
end

Tabs.Trade = function()
	panelTitle.Text = "Trading"
	infoText(0, "Waehle einen Spieler, um Pets zu tauschen.", COLORS.Yellow, 26)
	local others = otherPlayers()
	if #others == 0 then
		infoText(1, "Keine anderen Spieler auf dem Server.", Color3.fromRGB(180, 180, 180), 26)
	end
	for i, p in ipairs(others) do
		local r = row(i + 1, 46)
		label({ Size = UDim2.new(0.6, 0, 1, 0), Position = UDim2.new(0, 12, 0, 0), Text = p.Name, TextXAlignment = Enum.TextXAlignment.Left, MaxText = 22, Parent = r })
		button({ Size = UDim2.new(0.3, 0, 0, 34), Position = UDim2.new(0.68, 0, 0, 6), Text = "Trade anfragen", BackgroundColor3 = COLORS.Blue, Parent = r }, function()
			R("TradeRequest"):FireServer(p)
		end)
	end
end

local function renderTab()
	if not CurrentTab or not Data then
		return
	end
	local pos = content.CanvasPosition
	clearContent()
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
	renderTab()
end

-- Menue-Buttons erstellen
local menuButtons = {
	{ "Pets", "Pets", Color3.fromRGB(255, 120, 180) },
	{ "Shop", "Shop", Color3.fromRGB(255, 170, 60) },
	{ "Welten", "Welten", Color3.fromRGB(80, 200, 120) },
	{ "Rebirth", "Rebirth", COLORS.Yellow },
	{ "Party", "Party", Color3.fromRGB(120, 160, 255) },
	{ "Trade", "Trade", Color3.fromRGB(180, 110, 255) },
}
for i, info in ipairs(menuButtons) do
	button({ Size = UDim2.new(1, 0, 0, 48), Text = info[2], BackgroundColor3 = info[3], LayoutOrder = i, MaxText = 26, Parent = menu }, function()
		openTab(info[1])
	end)
end

local autoButton
autoButton = button({ Size = UDim2.new(1, 0, 0, 48), Text = "Auto: AUS", BackgroundColor3 = COLORS.Gray, LayoutOrder = 99, MaxText = 22, Parent = menu }, function()
	AutoMine = not AutoMine
	autoButton.Text = AutoMine and "Auto: AN" or "Auto: AUS"
	autoButton.BackgroundColor3 = AutoMine and COLORS.Green or COLORS.Gray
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
	Size = UDim2.new(0, 620, 0, 420),
	Position = UDim2.new(0.5, -310, 0.5, -200),
	BackgroundColor3 = COLORS.Panel,
	Visible = false,
	ZIndex = 5,
	Parent = gui,
}, { corner(16), stroke(Color3.fromRGB(180, 110, 255), 3) })

local tradeTitle = label({ Size = UDim2.new(1, -20, 0, 40), Position = UDim2.new(0, 10, 0, 6), Text = "Trade", ZIndex = 6, MaxText = 30, Parent = tradeFrame })

local function tradeColumn(x, title)
	label({ Size = UDim2.new(0.31, 0, 0, 26), Position = UDim2.new(x, 0, 0, 48), Text = title, ZIndex = 6, MaxText = 20, Parent = tradeFrame })
	local sf = new("ScrollingFrame", {
		Size = UDim2.new(0.31, 0, 0, 260),
		Position = UDim2.new(x, 0, 0, 78),
		BackgroundColor3 = COLORS.Panel2,
		BorderSizePixel = 0,
		ScrollBarThickness = 6,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		ZIndex = 6,
		Parent = tradeFrame,
	}, { corner(10), new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }) })
	return sf
end

local invColumn = tradeColumn(0.02, "Deine Pets (klicken)")
local myColumn = tradeColumn(0.345, "Dein Angebot")
local theirColumn = tradeColumn(0.67, "Sein Angebot")

local tradeStatus = label({ Size = UDim2.new(0.5, 0, 0, 30), Position = UDim2.new(0.02, 0, 1, -72), Text = "", TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6, MaxText = 18, Parent = tradeFrame })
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

local function petButton(parent, pet, order, onClick)
	local color = Config.Rarities[pet.Rarity].Color
	local b = button({
		Size = UDim2.new(1, -8, 0, 36),
		Text = pet.Name .. " (" .. Config.FormatNumber(pet.Power) .. ")",
		BackgroundColor3 = color:Lerp(Color3.new(0, 0, 0), 0.4),
		LayoutOrder = order,
		ZIndex = 7,
		MaxText = 16,
		Parent = parent,
	}, onClick)
	return b
end

local function renderTrade()
	tradeFrame.Visible = TradeState.Active
	if not TradeState.Active or not Data then
		return
	end
	tradeTitle.Text = "Trade mit " .. TradeState.Partner

	local myIds = {}
	local offered = {}
	for _, p in ipairs(TradeState.MyOffer) do
		table.insert(myIds, p.Id)
		offered[p.Id] = true
	end

	clearColumn(invColumn)
	local list = {}
	for id, pet in pairs(Data.Pets) do
		if not offered[id] then
			table.insert(list, { Id = id, Pet = pet })
		end
	end
	table.sort(list, function(a, b)
		return a.Pet.Power > b.Pet.Power
	end)
	for i, entry in ipairs(list) do
		petButton(invColumn, entry.Pet, i, function()
			local newIds = table.clone(myIds)
			table.insert(newIds, entry.Id)
			R("TradeSetOffer"):FireServer(newIds)
		end)
	end

	clearColumn(myColumn)
	for i, pet in ipairs(TradeState.MyOffer) do
		petButton(myColumn, pet, i, function()
			local newIds = {}
			for _, id in ipairs(myIds) do
				if id ~= pet.Id then
					table.insert(newIds, id)
				end
			end
			R("TradeSetOffer"):FireServer(newIds)
		end)
	end

	clearColumn(theirColumn)
	for i, pet in ipairs(TradeState.TheirOffer) do
		petButton(theirColumn, pet, i, nil)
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
	local pick = Config.GetPickaxe(Data.Pickaxe)
	bonusLabel.Text = "Bonus x" .. string.format("%.2f", Multiplier) .. "  |  Hacke " .. Config.FormatNumber(pick.Power) .. "  |  Pets " .. Config.FormatNumber(PetPower) .. "/s"
end

R("DataUpdate").OnClientEvent:Connect(function(data, mult, petPower)
	Data = data
	Multiplier = mult
	PetPower = petPower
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

-- ============================================================
--  KRISTALLE ABBAUEN (Klicken / Tippen / Auto)
-- ============================================================
local function getRoot()
	local char = player.Character
	return char and char:FindFirstChild("HumanoidRootPart")
end

local function tryMine(crystal)
	if crystal and crystal:GetAttribute("IsCrystal") and crystal:IsDescendantOf(CrystalFolder) then
		R("Mine"):FireServer(crystal)
		-- kleiner Wackel-Effekt
		local s = crystal:FindFirstChild("HPBar")
		if s then
			s.Size = s.Size + UDim2.new(0, 6, 0, 3)
			task.delay(0.08, function()
				if s.Parent then
					s.Size = s.Size - UDim2.new(0, 6, 0, 3)
				end
			end)
		end
		return true
	end
	return false
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		tryMine(mouse.Target)
	end
end)

-- Auto-Abbau: baut den naechsten Kristall in der Naehe ab
task.spawn(function()
	while true do
		task.wait(Config.MineCooldown + 0.05)
		if AutoMine and Data then
			local root = getRoot()
			if root then
				local best, bestDist = nil, Config.MineRange
				for _, c in ipairs(CrystalFolder:GetChildren()) do
					if Data.Zones[c:GetAttribute("Zone")] then
						local d = (c.Position - root.Position).Magnitude - c.Size.Y / 2
						if d < bestDist then
							best, bestDist = c, d
						end
					end
				end
				if best then
					tryMine(best)
				end
			end
		end
	end
end)

print("Client geladen!")
