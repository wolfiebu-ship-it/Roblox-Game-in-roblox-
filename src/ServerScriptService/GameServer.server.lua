-- ============================================================
--  PET EXPEDITION SIMULATOR - Server
--  (Script in ServerScriptService, Name: "GameServer")
--  Welt, Speichern, Kristalle, Monster, Bosse, Truhen, Eier,
--  Pets, Schwerter, Party, Trading, Rebirth und ADMIN ABUSE.
-- ============================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local Lighting = game:GetService("Lighting")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

-- ============================================================
--  REMOTES
-- ============================================================
local Remotes = Instance.new("Folder")
Remotes.Name = "Remotes"
Remotes.Parent = ReplicatedStorage

local RE = {}
local remoteNames = {
	-- Spieler -> Server
	"Attack", "BuyEgg", "EquipPet", "UnequipPet", "DeletePet", "EquipBest",
	"BuySword", "EquipSword", "DeleteSword", "UnlockZone", "Teleport", "Rebirth",
	"PartyInvite", "PartyRespond", "PartyLeave", "PartyTeleport",
	"TradeRequest", "TradeRespond", "TradeSetOffer", "TradeAccept", "TradeCancel",
	"Admin",
	-- Server -> Spieler
	"DataUpdate", "Notify", "HatchResult", "PartyInviteReceived", "PartyUpdate",
	"TradeRequestReceived", "TradeUpdate", "HitEffect", "AdminState", "BigMessage",
}
for _, name in ipairs(remoteNames) do
	local e = Instance.new("RemoteEvent")
	e.Name = name
	e.Parent = Remotes
	RE[name] = e
end

local RED = Color3.fromRGB(255, 100, 100)
local GREEN = Color3.fromRGB(100, 255, 150)
local GRAY = Color3.fromRGB(200, 200, 200)

local function notify(player, text, color)
	RE.Notify:FireClient(player, text, color)
end

local function notifyAll(text, color)
	RE.Notify:FireAllClients(text, color)
end

-- ============================================================
--  DATEN SPEICHERN
-- ============================================================
local store = nil
pcall(function()
	store = DataStoreService:GetDataStore("PetExpedition_v2")
end)

local PlayerData = {}   -- [player] = data
local Parties = {}      -- [partyId] = { Leader = player, Members = { ... } }
local PlayerParty = {}  -- [player] = partyId
local nextPartyId = 1
local Trades = {}       -- [player] = session

local function defaultData()
	return {
		Crystals = Config.StartCrystals,
		Total = 0,
		Kills = 0,
		Rebirths = 0,
		Pets = {},          -- ["1"] = { Name, Rarity, Power }
		Equipped = {},      -- { "1", "5" }
		Swords = { ["1"] = { Name = Config.Swords[1].Name } },
		EquippedSword = "1",
		Zones = { Wald = true },
		NextId = 2,
		EggsHatched = 0,
		LastZone = "Wald",
	}
end

local function loadData(player)
	local data = nil
	if store then
		local ok, result = pcall(function()
			return store:GetAsync("player_" .. player.UserId)
		end)
		if ok and type(result) == "table" then
			data = result
		elseif not ok then
			warn("Laden fehlgeschlagen fuer " .. player.Name .. ": " .. tostring(result))
		end
	end
	local defaults = defaultData()
	if not data then
		return defaults
	end
	for key, value in pairs(defaults) do
		if data[key] == nil then
			data[key] = value
		end
	end
	return data
end

local function saveData(player)
	local data = PlayerData[player]
	if not data or not store then
		return
	end
	local ok, err = pcall(function()
		store:SetAsync("player_" .. player.UserId, data)
	end)
	if not ok then
		warn("Speichern fehlgeschlagen fuer " .. player.Name .. ": " .. tostring(err))
	end
end

-- ============================================================
--  ADMIN
-- ============================================================
local AdminState = {
	Announced = false,
	StartAt = 0,
	Active = false,
	EndAt = 0,
	Boost = 1,
	LowGravity = false,
	Speed = false,
}

local function isAdmin(player)
	-- In Roblox Studio: nur du (bzw. "Player1" beim Test mit mehreren Spielern)
	-- ist Admin. "Player2", "Player3" ... sind normale Spieler.
	if RunService:IsStudio() and (player.UserId > 0 or player.UserId == -1) then
		return true
	end
	if game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId then
		return true
	end
	if game.CreatorType == Enum.CreatorType.Group then
		local ok, rank = pcall(function()
			return player:GetRankInGroup(game.CreatorId)
		end)
		if ok and rank == 255 then
			return true
		end
	end
	for _, id in ipairs(Config.Admins) do
		if id == player.UserId then
			return true
		end
	end
	return false
end

-- ============================================================
--  HILFSFUNKTIONEN
-- ============================================================
local function getRoot(player)
	local char = player.Character
	return char and char:FindFirstChild("HumanoidRootPart")
end

local function partySize(player)
	local id = PlayerParty[player]
	if id and Parties[id] then
		return #Parties[id].Members
	end
	return 0
end

local function getMultiplier(player)
	local data = PlayerData[player]
	if not data then
		return 1
	end
	local mult = 1 + data.Rebirths * Config.RebirthBonus
	if partySize(player) >= 2 then
		mult = mult * (1 + Config.PartyBonus)
	end
	return mult * AdminState.Boost
end

local function getPetPower(player)
	local data = PlayerData[player]
	local total = 0
	if data then
		for _, id in ipairs(data.Equipped) do
			local pet = data.Pets[id]
			if pet then
				total = total + pet.Power
			end
		end
	end
	return total
end

local function getSwordDamage(player)
	local data = PlayerData[player]
	if not data or not data.EquippedSword then
		return 1
	end
	local item = data.Swords[data.EquippedSword]
	if not item then
		return 1
	end
	local sword = Config.GetSword(item.Name)
	return sword and sword.Damage or 1
end

local function countTable(t)
	local n = 0
	for _ in pairs(t) do
		n = n + 1
	end
	return n
end

local function isEquipped(data, id)
	for i, eq in ipairs(data.Equipped) do
		if eq == id then
			return true, i
		end
	end
	return false, nil
end

local function newId(data)
	local id = tostring(data.NextId)
	data.NextId = data.NextId + 1
	return id
end

local refreshPetVisuals -- weiter unten
local attachSword       -- weiter unten

local function sendData(player)
	local data = PlayerData[player]
	if not data then
		return
	end
	local ls = player:FindFirstChild("leaderstats")
	if ls then
		ls.Kristalle.Value = math.floor(data.Crystals)
		ls.Rebirths.Value = data.Rebirths
	end
	RE.DataUpdate:FireClient(player, data, getMultiplier(player), getPetPower(player), getSwordDamage(player), isAdmin(player))
end

local function addCrystals(player, amount)
	local data = PlayerData[player]
	if not data then
		return 0
	end
	local gained = math.floor(amount * getMultiplier(player))
	data.Crystals = data.Crystals + gained
	data.Total = data.Total + gained
	return gained
end

local function givePet(player, petTemplate)
	local data = PlayerData[player]
	if not data then
		return nil
	end
	if countTable(data.Pets) >= Config.MaxPets then
		notify(player, "Dein Pet-Inventar ist voll! Loesche ein paar Pets.", RED)
		return nil
	end
	local id = newId(data)
	data.Pets[id] = { Name = petTemplate.Name, Rarity = petTemplate.Rarity, Power = petTemplate.Power }
	-- NICHT automatisch ausruesten: das macht der Spieler selbst im Pets-Menue
	return data.Pets[id]
end

local function giveSword(player, swordName)
	local data = PlayerData[player]
	if not data or not Config.GetSword(swordName) then
		return false
	end
	if countTable(data.Swords) >= Config.MaxSwords then
		notify(player, "Dein Schwert-Inventar ist voll!", RED)
		return false
	end
	local id = newId(data)
	data.Swords[id] = { Name = swordName }
	-- NICHT automatisch ausruesten (ausser man hat gar kein Schwert in der Hand)
	if not data.EquippedSword or not data.Swords[data.EquippedSword] then
		data.EquippedSword = id
		attachSword(player)
	end
	return true
end

local function rollPet(eggName, luck)
	local egg = Config.Eggs[eggName]
	luck = luck or 1
	local weights, total = {}, 0
	for i, pet in ipairs(egg.Pets) do
		local order = Config.Rarities[pet.Rarity].Order
		local w = pet.Chance * (luck ^ (order - 1))
		weights[i] = w
		total = total + w
	end
	local roll = math.random() * total
	local sum = 0
	for i, pet in ipairs(egg.Pets) do
		sum = sum + weights[i]
		if roll <= sum then
			return pet, math.floor(weights[i] / total * 1000) / 10
		end
	end
	return egg.Pets[1], egg.Pets[1].Chance
end

local function announceRare(player, pet)
	if pet.Rarity == "Legendaer" or pet.Rarity == "Mythisch" or pet.Rarity == "Admin" then
		notifyAll(player.Name .. " hat ein " .. pet.Rarity .. " " .. pet.Name .. " bekommen!", Config.Rarities[pet.Rarity].Color)
	end
end

-- ============================================================
--  WELT BAUEN
-- ============================================================
local World = Instance.new("Folder")
World.Name = "World"
World.Parent = workspace

local TargetFolder = Instance.new("Folder")
TargetFolder.Name = "Targets"
TargetFolder.Parent = workspace

local ChestFolder = Instance.new("Folder")
ChestFolder.Name = "Chests"
ChestFolder.Parent = workspace

local PetFolder = Instance.new("Folder")
PetFolder.Name = "PetVisuals"
PetFolder.Parent = workspace

local EffectFolder = Instance.new("Folder")
EffectFolder.Name = "Effects"
EffectFolder.Parent = workspace

local ZoneCenters = {} -- [zoneName] = Vector3

local function makePart(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in pairs(props) do
		if k ~= "Parent" then
			p[k] = v
		end
	end
	if props.Parent then
		p.Parent = props.Parent
	end
	return p
end

local function weldTo(base, part)
	part.Anchored = false
	part.Massless = true
	part.CanCollide = false
	local w = Instance.new("WeldConstraint")
	w.Part0 = base
	w.Part1 = part
	w.Parent = part
end

-- Schilder ueber Objekten. Groesse in "Studs" (nicht Pixel), damit sie
-- in der Ferne kleiner werden und nicht mehr uebereinander stehen.
local function makeBillboard(parent, text, color, offsetY, sizeX, sizeY)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.new((sizeX or 200) / 25, 0, (sizeY or 50) / 25, 0)
	bb.StudsOffset = Vector3.new(0, offsetY or 3, 0)
	bb.MaxDistance = 150
	bb.LightInfluence = 0
	bb.Parent = parent
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = color or Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.Parent = bb
	return bb
end

local LobbyCenter = Config.LobbyPosition
local LobbySpawn = LobbyCenter + Vector3.new(0, 0, 30)

local function zoneAt(position)
	for name, center in pairs(ZoneCenters) do
		local d = position - center
		if math.abs(d.X) <= Config.ZoneSize / 2 + 5 and math.abs(d.Z) <= Config.ZoneSize / 2 + 5 then
			return name
		end
	end
	return nil
end

-- Ankunftspunkt in einer Welt (am Rand, neben dem Portal zurueck zur Lobby)
local function spawnPoint(zoneName)
	return ZoneCenters[zoneName] + Vector3.new(0, 0, Config.ZoneSize / 2 - 40)
end

-- ============================================================
--  EIGENE MODELLE AUS DER TOOLBOX (ServerStorage > Modelle)
-- ============================================================
local ServerStorage = game:GetService("ServerStorage")

local function getModelFolder(...)
	local folder = ServerStorage:FindFirstChild(Config.ModelFolderName)
	for _, name in ipairs({ ... }) do
		if not folder then
			return nil
		end
		folder = folder:FindFirstChild(name)
	end
	return folder
end

-- Ordner anlegen, damit man weiss, wo die Modelle hin muessen
do
	local root = ServerStorage:FindFirstChild(Config.ModelFolderName)
	if not root then
		root = Instance.new("Folder")
		root.Name = Config.ModelFolderName
		root.Parent = ServerStorage
	end
	local function ensure(parent, name)
		local f = parent:FindFirstChild(name)
		if not f then
			f = Instance.new("Folder")
			f.Name = name
			f.Parent = parent
		end
		return f
	end
	local deko = ensure(root, "Deko")
	for _, zone in ipairs(Config.Zones) do
		ensure(deko, zone.Name)
	end
	ensure(deko, "Lobby")
	ensure(root, "Monster")
	ensure(root, "Pets")
	ensure(root, "Schwerter")
end

-- Sicherheit: Toolbox-Modelle koennen versteckte Skripte haben -> alle loeschen
local function sanitize(inst)
	for _, d in ipairs(inst:GetDescendants()) do
		if d:IsA("LuaSourceContainer") then
			d:Destroy()
		end
	end
end

-- Kopie eines Toolbox-Modells als Model zurueckgeben (Tools werden umgepackt)
local function cloneAsModel(template)
	local clone = template:Clone()
	sanitize(clone)
	if clone:IsA("Model") then
		return clone
	end
	local model = Instance.new("Model")
	model.Name = template.Name
	if clone:IsA("BasePart") then
		clone.Parent = model
	else
		for _, child in ipairs(clone:GetChildren()) do
			child.Parent = model
		end
		clone:Destroy()
	end
	return model
end

local function scaleModelTo(model, targetSize)
	local _, size = model:GetBoundingBox()
	local maxDim = math.max(size.X, size.Y, size.Z)
	if maxDim > 0 then
		pcall(function()
			model:ScaleTo(model:GetScale() * targetSize / maxDim)
		end)
	end
end

-- Modell an ein (unsichtbares) Haupt-Teil anschweissen
local function attachVisual(main, template, targetSize)
	local model = cloneAsModel(template)
	scaleModelTo(model, targetSize)
	local cf = model:GetBoundingBox()
	model:PivotTo(main.CFrame * cf:ToObjectSpace(model:GetPivot()))
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = false
			d.CanCollide = false
			d.CanTouch = false
			d.Massless = true
			local w = Instance.new("WeldConstraint")
			w.Part0 = main
			w.Part1 = d
			w.Parent = d
		elseif d:IsA("Humanoid") then
			d.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			d.PlatformStand = true
			d.RequiresNeck = false
			d.BreakJointsOnDeath = false
		end
	end
	model.Name = "Visual"
	model.Parent = main.Parent
	return model
end

-- Deko-Modell auf den Boden stellen
local function placeOnGround(template, position, scale)
	local model = cloneAsModel(template)
	if scale and scale ~= 1 then
		pcall(function()
			model:ScaleTo(model:GetScale() * scale)
		end)
	end
	model:PivotTo(CFrame.new(position) * CFrame.Angles(0, math.rad(math.random(0, 360)), 0))
	local cf, size = model:GetBoundingBox()
	local bottom = cf.Position.Y - size.Y / 2
	model:PivotTo(model:GetPivot() + Vector3.new(0, position.Y - bottom, 0))
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = true
		end
	end
	return model
end

-- ============================================================
--  DEKO AUS BLOECKEN (falls keine eigenen Modelle da sind)
-- ============================================================
local function cylinder(parent, size, cframe, color, material)
	-- Roblox-Zylinder liegen auf der Seite -> aufrichten
	return makePart({
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(size.Y, size.X, size.Z),
		CFrame = cframe * CFrame.Angles(0, 0, math.rad(90)),
		Color = color,
		Material = material or Enum.Material.SmoothPlastic,
		Parent = parent,
	})
end

local function ball(parent, size, position, color, material)
	return makePart({ Shape = Enum.PartType.Ball, Size = Vector3.new(size, size, size), Position = position, Color = color, Material = material or Enum.Material.Grass, Parent = parent })
end

local function buildDecor(parent, pos, zone, rng)
	local folder = getModelFolder("Deko", zone.Name)
	local list = folder and folder:GetChildren() or {}
	if #list > 0 then
		local m = placeOnGround(list[rng:NextInteger(1, #list)], pos, rng:NextNumber(0.8, 1.3))
		m.Parent = parent
		return
	end

	local model = Instance.new("Model")
	model.Name = "Deko"
	model.Parent = parent
	if zone.Name == "Wald" then
		-- Laubbaum: runder Stamm + mehrere Blaetter-Kugeln in verschiedenen Gruentoenen
		local h = rng:NextNumber(10, 16)
		cylinder(model, Vector3.new(2.2, h, 2.2), CFrame.new(pos + Vector3.new(0, h / 2, 0)), Color3.fromRGB(105, 70, 40), Enum.Material.Wood)
		for i = 1, 5 do
			local s = rng:NextNumber(6, 9)
			local off = Vector3.new(rng:NextNumber(-3, 3), h + rng:NextNumber(-1, 3), rng:NextNumber(-3, 3))
			local g = rng:NextInteger(100, 160)
			ball(model, s, pos + off, Color3.fromRGB(40, g, 45))
		end
	elseif zone.Name == "Eis" then
		-- Tannenbaum mit Schnee: Stufen, die nach oben kleiner werden
		local h = rng:NextNumber(14, 20)
		cylinder(model, Vector3.new(1.6, h * 0.4, 1.6), CFrame.new(pos + Vector3.new(0, h * 0.2, 0)), Color3.fromRGB(90, 60, 40), Enum.Material.Wood)
		for i = 0, 3 do
			local r = 9 - i * 2
			local y = h * 0.3 + i * (h * 0.17)
			cylinder(model, Vector3.new(r, 2.2, r), CFrame.new(pos + Vector3.new(0, y, 0)), Color3.fromRGB(40, 100, 70), Enum.Material.Grass)
			cylinder(model, Vector3.new(r * 0.85, 0.5, r * 0.85), CFrame.new(pos + Vector3.new(0, y + 1.3, 0)), Color3.fromRGB(245, 250, 255), Enum.Material.Snow)
		end
	elseif zone.Name == "Wueste" then
		if rng:NextNumber() < 0.6 then
			-- Kaktus mit runden Armen
			local h = rng:NextNumber(8, 13)
			local green = Color3.fromRGB(70, 150, 70)
			cylinder(model, Vector3.new(2.4, h, 2.4), CFrame.new(pos + Vector3.new(0, h / 2, 0)), green, Enum.Material.Grass)
			ball(model, 2.4, pos + Vector3.new(0, h, 0), green)
			cylinder(model, Vector3.new(1.6, 3.5, 1.6), CFrame.new(pos + Vector3.new(2.2, h * 0.6, 0)), green, Enum.Material.Grass)
			makePart({ Size = Vector3.new(2.2, 1.4, 1.4), Position = pos + Vector3.new(1.2, h * 0.6 - 1.4, 0), Color = green, Material = Enum.Material.Grass, Parent = model })
			ball(model, 1.6, pos + Vector3.new(2.2, h * 0.6 + 1.8, 0), green)
		else
			-- Sandstein-Felsen
			for _ = 1, 3 do
				local s = rng:NextNumber(4, 8)
				local p = ball(model, s, pos + Vector3.new(rng:NextNumber(-3, 3), s * 0.3, rng:NextNumber(-3, 3)), Color3.fromRGB(200, 160, 100), Enum.Material.Sandstone)
				p.Size = Vector3.new(s * 1.3, s * 0.8, s)
			end
		end
	else
		-- Vulkan: dunkle Felsen mit leuchtender Lava
		if rng:NextNumber() < 0.5 then
			for _ = 1, 3 do
				local s = rng:NextNumber(5, 10)
				local p = ball(model, s, pos + Vector3.new(rng:NextNumber(-4, 4), s * 0.35, rng:NextNumber(-4, 4)), Color3.fromRGB(45, 35, 35), Enum.Material.Basalt)
				p.Size = Vector3.new(s * 1.2, s * 0.9, s)
			end
			ball(model, 2, pos + Vector3.new(0, 1, 0), Color3.fromRGB(255, 120, 20), Enum.Material.Neon)
		else
			cylinder(model, Vector3.new(rng:NextNumber(8, 14), 0.3, rng:NextNumber(8, 14)), CFrame.new(pos + Vector3.new(0, 0.1, 0)), Color3.fromRGB(255, 90, 20), Enum.Material.Neon)
		end
	end
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			d.CanQuery = false
		end
	end
end

-- ============================================================
--  PORTALE
-- ============================================================
local tryEnterZone -- wird weiter unten definiert (braucht Spielerdaten)
local touchCooldown = {}

local function buildPortal(parent, cframe, color, title, onTouch)
	local model = Instance.new("Model")
	model.Name = "Portal_" .. title
	model.Parent = parent
	local stone = Color3.fromRGB(70, 70, 90)
	makePart({ Size = Vector3.new(3, 18, 3), CFrame = cframe * CFrame.new(-8, 9, 0), Color = stone, Material = Enum.Material.Slate, Parent = model })
	makePart({ Size = Vector3.new(3, 18, 3), CFrame = cframe * CFrame.new(8, 9, 0), Color = stone, Material = Enum.Material.Slate, Parent = model })
	makePart({ Size = Vector3.new(20, 3, 3.4), CFrame = cframe * CFrame.new(0, 19, 0), Color = stone, Material = Enum.Material.Slate, Parent = model })
	makePart({ Size = Vector3.new(14, 1, 6), CFrame = cframe * CFrame.new(0, 0.5, 0), Color = stone, Material = Enum.Material.Slate, Parent = model })
	-- runder, leuchtender Wirbel
	local swirl = makePart({
		Name = "Swirl",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.6, 13, 13),
		CFrame = cframe * CFrame.new(0, 9.5, 0) * CFrame.Angles(0, math.rad(90), 0),
		Color = color,
		Material = Enum.Material.Neon,
		Transparency = 0.35,
		CanCollide = false,
		Parent = model,
	})
	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = 22
	light.Brightness = 2
	light.Parent = swirl
	local particles = Instance.new("ParticleEmitter")
	particles.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particles.Color = ColorSequence.new(color)
	particles.LightEmission = 1
	particles.Rate = 25
	particles.Lifetime = NumberRange.new(1, 1.5)
	particles.Speed = NumberRange.new(1, 3)
	particles.Size = NumberSequence.new(0.6, 0)
	particles.Parent = swirl

	local signPart = makePart({ Size = Vector3.new(1, 1, 1), CFrame = cframe * CFrame.new(0, 24, 0), Transparency = 1, CanCollide = false, CanQuery = false, Parent = model })
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.new(14, 0, 4, 0)
	bb.MaxDistance = 200
	bb.Parent = signPart
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = title
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.Parent = bb

	swirl.Touched:Connect(function(hit)
		local player = Players:GetPlayerFromCharacter(hit.Parent)
		if not player then
			return
		end
		local now = os.clock()
		if touchCooldown[player] and now - touchCooldown[player] < 1.5 then
			return
		end
		touchCooldown[player] = now
		onTouch(player)
	end)

	-- Wirbel dreht sich langsam (sieht magisch aus)
	task.spawn(function()
		local base = swirl.CFrame
		local t = 0
		while swirl.Parent do
			t = t + task.wait(0.05)
			swirl.CFrame = base * CFrame.Angles(t * 0.8, 0, 0)
			swirl.Transparency = 0.3 + math.sin(t * 2) * 0.1
		end
	end)
	return model
end

-- ============================================================
--  EIER-STAENDE
-- ============================================================
local EggPrompts = {}

local function buildEggStand(parent, standPos, zone)
	local egg = Config.Eggs[zone.Egg]
	cylinder(parent, Vector3.new(12, 2, 12), CFrame.new(standPos + Vector3.new(0, 1, 0)), Color3.fromRGB(80, 60, 120), Enum.Material.SmoothPlastic)
	cylinder(parent, Vector3.new(12.6, 0.4, 12.6), CFrame.new(standPos + Vector3.new(0, 2.1, 0)), Color3.fromRGB(255, 210, 60), Enum.Material.Neon)
	local eggPart = makePart({
		Name = zone.Egg,
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(6, 6, 6),
		Position = standPos + Vector3.new(0, 6, 0),
		Color = egg.Color,
		Parent = parent,
	})
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Scale = Vector3.new(1, 1.3, 1)
	mesh.Parent = eggPart
	makeBillboard(eggPart, zone.Egg .. "\n" .. Config.FormatNumber(egg.Price) .. " Kristalle", Color3.new(1, 1, 1), 6.5, 220, 60)

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Ei oeffnen"
	prompt.ObjectText = zone.Egg .. " (" .. Config.FormatNumber(egg.Price) .. ")"
	prompt.HoldDuration = Config.EggHoldTime
	prompt.MaxActivationDistance = 14
	prompt.RequiresLineOfSight = false
	prompt.Parent = eggPart
	EggPrompts[prompt] = zone.Egg

	task.spawn(function()
		local base = eggPart.CFrame
		local t = 0
		while eggPart.Parent do
			t = t + task.wait(0.05)
			eggPart.CFrame = base * CFrame.new(0, math.sin(t * 2) * 0.5, 0) * CFrame.Angles(0, t, 0)
		end
	end)
end

-- ============================================================
--  WELTEN
-- ============================================================
local function buildZone(zone, index)
	local center = Vector3.new((index - 1) * Config.ZoneSpacing, 0, 0)
	ZoneCenters[zone.Name] = center
	local size = Config.ZoneSize

	local folder = Instance.new("Folder")
	folder.Name = zone.Name
	folder.Parent = World

	local mat = Enum.Material.Grass
	if zone.Name == "Wueste" then
		mat = Enum.Material.Sand
	elseif zone.Name == "Eis" then
		mat = Enum.Material.Snow
	elseif zone.Name == "Vulkan" then
		mat = Enum.Material.Basalt
	end
	makePart({ Name = "Ground", Size = Vector3.new(size, 4, size), Position = center - Vector3.new(0, 2, 0), Color = zone.Ground, Material = mat, Parent = folder })

	local h = 80
	local walls = {
		{ Vector3.new(size, h, 2), Vector3.new(0, h / 2, size / 2) },
		{ Vector3.new(size, h, 2), Vector3.new(0, h / 2, -size / 2) },
		{ Vector3.new(2, h, size), Vector3.new(size / 2, h / 2, 0) },
		{ Vector3.new(2, h, size), Vector3.new(-size / 2, h / 2, 0) },
	}
	for _, w in ipairs(walls) do
		makePart({ Name = "Wall", Size = w[1], Position = center + w[2], Transparency = 1, CanQuery = false, Parent = folder })
		makePart({ Name = "Border", Size = Vector3.new(w[1].X, 3, w[1].Z), Position = center + Vector3.new(w[2].X, 1.5, w[2].Z), Color = zone.Decor:Lerp(Color3.new(0, 0, 0), 0.3), Material = Enum.Material.Slate, CanQuery = false, Parent = folder })
	end

	local arrival = spawnPoint(zone.Name)

	-- Sichere Zone (gruener Kreis) rund um die Ankunft
	makePart({
		Name = "SafeZone",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.2, Config.SafeZoneRadius * 2, Config.SafeZoneRadius * 2),
		CFrame = CFrame.new(arrival + Vector3.new(0, 0.05, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		Color = Color3.fromRGB(120, 255, 160),
		Transparency = 0.7,
		Material = Enum.Material.Neon,
		CanCollide = false,
		CanQuery = false,
		Parent = folder,
	})

	-- Portal zurueck zur Lobby (hinter der Ankunft)
	buildPortal(folder, CFrame.new(arrival + Vector3.new(0, 0, 22)), Color3.fromRGB(255, 255, 255), "Zur Lobby", function(player)
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if root then
			root.CFrame = CFrame.new(LobbySpawn + Vector3.new(0, 4, 0))
		end
	end)

	-- Eier-Stand in der sicheren Zone
	buildEggStand(folder, arrival + Vector3.new(-18, 0, -2), zone)

	-- Deko (Baeume, Felsen ...)
	local rng = Random.new(index * 1000)
	for _ = 1, 60 do
		local x = rng:NextNumber(-size / 2 + 10, size / 2 - 10)
		local z = rng:NextNumber(-size / 2 + 10, size / 2 - 10)
		local pos = center + Vector3.new(x, 0, z)
		if (pos - arrival).Magnitude > Config.SafeZoneRadius + 15 and (pos - (center + Vector3.new(0, 0, -70))).Magnitude > 30 then
			buildDecor(folder, pos, zone, rng)
		end
	end
end

for index, zone in ipairs(Config.Zones) do
	buildZone(zone, index)
end

-- ============================================================
--  LOBBY (sicher, mit schoenem Spawn und Portalen)
-- ============================================================
do
	local folder = Instance.new("Folder")
	folder.Name = "Lobby"
	folder.Parent = World
	local r = Config.LobbySize / 2

	-- runder Boden mit Rand
	cylinder(folder, Vector3.new(r * 2, 4, r * 2), CFrame.new(LobbyCenter - Vector3.new(0, 2, 0)), Color3.fromRGB(225, 225, 235), Enum.Material.Marble)
	cylinder(folder, Vector3.new(r * 2 + 4, 3, r * 2 + 4), CFrame.new(LobbyCenter - Vector3.new(0, 2.6, 0)), Color3.fromRGB(120, 200, 255), Enum.Material.Neon)
	cylinder(folder, Vector3.new(r * 1.2, 0.2, r * 1.2), CFrame.new(LobbyCenter + Vector3.new(0, 0.05, 0)), Color3.fromRGB(180, 190, 210), Enum.Material.Marble)
	-- unsichtbare Wand rundherum
	for i = 1, 24 do
		local a = (i / 24) * math.pi * 2
		local pos = LobbyCenter + Vector3.new(math.cos(a) * r, 25, math.sin(a) * r)
		makePart({ Size = Vector3.new(2 * math.pi * r / 24 + 2, 50, 2), CFrame = CFrame.lookAt(pos, Vector3.new(LobbyCenter.X, pos.Y, LobbyCenter.Z)), Transparency = 1, CanQuery = false, Parent = folder })
	end

	-- Brunnen in der Mitte
	cylinder(folder, Vector3.new(16, 2.5, 16), CFrame.new(LobbyCenter + Vector3.new(0, 1.25, 0)), Color3.fromRGB(200, 200, 215), Enum.Material.Marble)
	cylinder(folder, Vector3.new(14, 0.4, 14), CFrame.new(LobbyCenter + Vector3.new(0, 2.4, 0)), Color3.fromRGB(80, 170, 255), Enum.Material.Glass).Transparency = 0.3
	cylinder(folder, Vector3.new(3, 8, 3), CFrame.new(LobbyCenter + Vector3.new(0, 4, 0)), Color3.fromRGB(200, 200, 215), Enum.Material.Marble)
	local top = ball(folder, 4, LobbyCenter + Vector3.new(0, 9, 0), Color3.fromRGB(150, 230, 255), Enum.Material.Neon)
	local fountain = Instance.new("ParticleEmitter")
	fountain.Color = ColorSequence.new(Color3.fromRGB(150, 220, 255))
	fountain.LightEmission = 0.6
	fountain.Rate = 60
	fountain.Lifetime = NumberRange.new(1, 1.4)
	fountain.Speed = NumberRange.new(12, 16)
	fountain.SpreadAngle = Vector2.new(25, 25)
	fountain.Acceleration = Vector3.new(0, -30, 0)
	fountain.Size = NumberSequence.new(0.5, 0.1)
	fountain.EmissionDirection = Enum.NormalId.Top
	fountain.Parent = top

	-- Spawn (schoene runde Plattform mit Leucht-Ring)
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "LobbySpawn"
	spawn.Anchored = true
	spawn.Shape = Enum.PartType.Cylinder
	spawn.Size = Vector3.new(1, 14, 14)
	spawn.CFrame = CFrame.new(LobbySpawn + Vector3.new(0, 0.5, 0)) * CFrame.Angles(0, 0, math.rad(90))
	spawn.Color = Color3.fromRGB(255, 255, 255)
	spawn.Material = Enum.Material.Marble
	spawn.Duration = 0
	spawn.Neutral = true
	spawn.Parent = folder
	local decal = spawn:FindFirstChildOfClass("Decal")
	if decal then
		decal:Destroy()
	end
	-- andere Spawn-Punkte (z.B. aus der Baseplate-Vorlage) entfernen,
	-- damit man immer in der Lobby startet
	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA("SpawnLocation") and d ~= spawn then
			d:Destroy()
		end
	end
	cylinder(folder, Vector3.new(15.5, 0.6, 15.5), CFrame.new(LobbySpawn + Vector3.new(0, 0.6, 0)), Color3.fromRGB(120, 220, 255), Enum.Material.Neon).CanCollide = false

	-- Laternen
	for i = 1, 8 do
		local a = (i / 8) * math.pi * 2 + 0.2
		local pos = LobbyCenter + Vector3.new(math.cos(a) * (r - 8), 0, math.sin(a) * (r - 8))
		cylinder(folder, Vector3.new(1, 10, 1), CFrame.new(pos + Vector3.new(0, 5, 0)), Color3.fromRGB(50, 50, 60), Enum.Material.Metal)
		local lamp = ball(folder, 2.2, pos + Vector3.new(0, 10.5, 0), Color3.fromRGB(255, 230, 160), Enum.Material.Neon)
		local l = Instance.new("PointLight")
		l.Range = 18
		l.Color = Color3.fromRGB(255, 220, 150)
		l.Parent = lamp
	end

	-- eigene Lobby-Deko aus der Toolbox (Modelle > Deko > Lobby)
	local lobbyDeko = getModelFolder("Deko", "Lobby")
	if lobbyDeko then
		local rng = Random.new(42)
		local list = lobbyDeko:GetChildren()
		for i = 1, math.min(#list * 3, 12) do
			local a = rng:NextNumber(0, math.pi * 2)
			local pos = LobbyCenter + Vector3.new(math.cos(a) * (r - 14), 0, math.sin(a) * (r - 14))
			placeOnGround(list[(i - 1) % #list + 1], pos, 1).Parent = folder
		end
	end

	-- Titel
	local titlePart = makePart({ Size = Vector3.new(1, 1, 1), Position = LobbyCenter + Vector3.new(0, 22, 0), Transparency = 1, CanCollide = false, CanQuery = false, Parent = folder })
	makeBillboard(titlePart, Config.GameName, Color3.fromRGB(255, 220, 80), 0, 800, 90)

	-- Portale im Halbkreis
	local count = #Config.Zones
	for i, zone in ipairs(Config.Zones) do
		local a = math.pi + (i / (count + 1)) * math.pi
		local pos = LobbyCenter + Vector3.new(math.cos(a) * (r - 18), 0, math.sin(a) * (r - 18))
		local title = zone.Name
		if zone.Price > 0 then
			title = zone.Name .. "\n" .. Config.FormatNumber(zone.Price) .. " Kristalle"
		end
		buildPortal(folder, CFrame.lookAt(pos, Vector3.new(LobbyCenter.X, 0, LobbyCenter.Z)), zone.Decor, title, function(player)
			tryEnterZone(player, zone.Name)
		end)
	end
end

Lighting.ClockTime = 14
Lighting.Brightness = 2
Lighting.OutdoorAmbient = Color3.fromRGB(140, 140, 160)

local function randomZonePosition(zoneName, margin)
	local center = ZoneCenters[zoneName]
	local arrival = spawnPoint(zoneName)
	local half = Config.ZoneSize / 2 - (margin or 12)
	for _ = 1, 30 do
		local pos = center + Vector3.new(math.random(-half, half), 0, math.random(-half, half))
		if (pos - arrival).Magnitude > Config.SafeZoneRadius + 12 then
			return pos
		end
	end
	return center
end

-- ============================================================
--  EFFEKTE (kein Blut! Nur Sterne und Glitzer)
-- ============================================================
local function poofEffect(position, color, big)
	local p = makePart({ Size = Vector3.new(1, 1, 1), Position = position, Transparency = 1, CanCollide = false, CanQuery = false, Parent = EffectFolder })
	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	emitter.Color = ColorSequence.new(color or Color3.new(1, 1, 1), Color3.new(1, 1, 1))
	emitter.Size = NumberSequence.new(big and 3 or 1.5, 0)
	emitter.Lifetime = NumberRange.new(0.6, 1.2)
	emitter.Speed = NumberRange.new(big and 25 or 12, big and 40 or 20)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.LightEmission = 1
	emitter.Enabled = false
	emitter.Parent = p
	emitter:Emit(big and 120 or 35)
	task.delay(2, function()
		p:Destroy()
	end)
end

-- ============================================================
--  ZIELE: KRISTALLE, MONSTER, BOSSE
--  Alle Ziele sind Models in workspace.Targets mit Attributen.
-- ============================================================
local HitBy = {}     -- [model] = { [player] = true }
local LastHit = {}   -- [model] = { [player] = os.clock() } fuer Monster-Angriffe

local function addHPBar(main, width, height, offsetY, color)
	local bb = Instance.new("BillboardGui")
	bb.Name = "HPBar"
	bb.Size = UDim2.new(width / 25, 0, height / 25, 0)
	bb.StudsOffset = Vector3.new(0, offsetY, 0)
	bb.MaxDistance = width > 150 and 300 or 60
	bb.LightInfluence = 0
	bb.Parent = main

	local back = Instance.new("Frame")
	back.Name = "Back"
	back.Size = UDim2.new(1, 0, 1, 0)
	back.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	back.Parent = bb
	Instance.new("UICorner", back).CornerRadius = UDim.new(0, 6)

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.new(1, 0, 1, 0)
	fill.BackgroundColor3 = color
	fill.Parent = back
	Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 6)

	local txt = Instance.new("TextLabel")
	txt.Name = "Amount"
	txt.Size = UDim2.new(1, 0, 1, 0)
	txt.BackgroundTransparency = 1
	txt.TextColor3 = Color3.new(1, 1, 1)
	txt.TextStrokeTransparency = 0
	txt.Font = Enum.Font.FredokaOne
	txt.TextScaled = true
	txt.ZIndex = 2
	txt.Parent = back
end

local function updateHPBar(model)
	local main = model.PrimaryPart
	local bb = main and main:FindFirstChild("HPBar")
	if not bb then
		return
	end
	local hp = model:GetAttribute("HP")
	local maxHp = model:GetAttribute("MaxHP")
	bb.Back.Fill.Size = UDim2.new(math.clamp(hp / maxHp, 0, 1), 0, 1, 0)
	bb.Back.Amount.Text = Config.FormatNumber(hp) .. " / " .. Config.FormatNumber(maxHp)
end

local function setupTarget(model, main, kind, typeName, zoneName, hp, reward)
	model.PrimaryPart = main
	model:SetAttribute("IsTarget", true)
	model:SetAttribute("Kind", kind)
	model:SetAttribute("Type", typeName)
	model:SetAttribute("Zone", zoneName)
	model:SetAttribute("HP", hp)
	model:SetAttribute("MaxHP", hp)
	model:SetAttribute("Reward", reward)
	HitBy[model] = {}
	LastHit[model] = {}
end

-- ---------- Kristalle ----------
local function createCrystal(zoneName, crystalType, position, isGiant)
	local info = Config.Crystals[crystalType]
	local zone = Config.GetZone(zoneName)
	local size, hp, reward, color = info.Size, info.HP, info.Reward, info.Color
	if isGiant then
		size = 14
		reward = zone.GiantReward
		hp = reward * 3
		color = Color3.fromRGB(255, 255, 255)
	end

	local model = Instance.new("Model")
	model.Name = isGiant and "Riesenkristall" or crystalType
	local main = makePart({
		Name = "Main",
		Size = Vector3.new(size * 0.7, size * 1.3, size * 0.7),
		CFrame = CFrame.new(position + Vector3.new(0, size * 0.6, 0)) * CFrame.Angles(math.rad(10), math.rad(math.random(0, 360)), math.rad(8)),
		Color = color,
		Material = isGiant and Enum.Material.Glass or Enum.Material.Neon,
		Transparency = isGiant and 0.2 or 0,
		Parent = model,
	})
	setupTarget(model, main, isGiant and "Giant" or "Crystal", crystalType, zoneName, hp, reward)

	if isGiant then
		local light = Instance.new("PointLight")
		light.Range = 30
		light.Brightness = 3
		light.Parent = main
		Instance.new("Sparkles").Parent = main
		makeBillboard(main, "RIESENKRISTALL", Color3.fromRGB(150, 230, 255), size * 0.9 + 4, 300)
		addHPBar(main, 260, 40, size * 0.9 + 1, Color3.fromRGB(120, 220, 255))
	else
		addHPBar(main, 110, 22, size * 0.9 + 1, Color3.fromRGB(90, 230, 120))
	end
	model.Parent = TargetFolder
	updateHPBar(model)
	return model
end

local function spawnRandomCrystal(zone)
	local crystalType = (math.random() < 0.7) and zone.Crystals[1] or zone.Crystals[2]
	createCrystal(zone.Name, crystalType, randomZonePosition(zone.Name), false)
end

-- ---------- Monster ----------
-- Suesse, bunte Monster aus Bloecken (ohne Blut)
local function createMonster(zoneName, monsterType, position, kind, customInfo)
	local info = customInfo or (kind == "Boss" and Config.Bosses[monsterType] or Config.Monsters[monsterType])
	local s = info.Size

	local model = Instance.new("Model")
	model.Name = monsterType
	local main = makePart({
		Name = "Main",
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(s, s, s),
		CFrame = CFrame.new(position + Vector3.new(0, s / 2, 0)),
		Color = info.Color,
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
		Parent = model,
	})

	-- Eigenes Modell aus der Toolbox? (ServerStorage > Modelle > Monster > Name)
	local templates = getModelFolder("Monster")
	local template = templates and templates:FindFirstChild(monsterType)
	if template then
		main.Transparency = 1
		attachVisual(main, template, s * 1.4)
	else
		local function add(size, offset, color, material, shape)
		local p = makePart({
			Size = size,
			CFrame = main.CFrame * offset,
			Color = color,
			Material = material or Enum.Material.SmoothPlastic,
			Shape = shape or Enum.PartType.Block,
			Parent = model,
		})
		weldTo(main, p)
		return p
	end
	-- Augen (weiss mit schwarzer Pupille)
	add(Vector3.new(s * 0.25, s * 0.25, 0.2), CFrame.new(-s * 0.22, s * 0.15, -s / 2 - 0.05), Color3.new(1, 1, 1))
	add(Vector3.new(s * 0.25, s * 0.25, 0.2), CFrame.new(s * 0.22, s * 0.15, -s / 2 - 0.05), Color3.new(1, 1, 1))
	add(Vector3.new(s * 0.1, s * 0.1, 0.2), CFrame.new(-s * 0.22, s * 0.15, -s / 2 - 0.15), Color3.new(0, 0, 0))
	add(Vector3.new(s * 0.1, s * 0.1, 0.2), CFrame.new(s * 0.22, s * 0.15, -s / 2 - 0.15), Color3.new(0, 0, 0))
	-- Hoerner
	add(Vector3.new(s * 0.15, s * 0.35, s * 0.15), CFrame.new(-s * 0.3, s * 0.65, 0), info.Color:Lerp(Color3.new(0, 0, 0), 0.4))
	add(Vector3.new(s * 0.15, s * 0.35, s * 0.15), CFrame.new(s * 0.3, s * 0.65, 0), info.Color:Lerp(Color3.new(0, 0, 0), 0.4))
	-- Fuesse
	add(Vector3.new(s * 0.3, s * 0.2, s * 0.4), CFrame.new(-s * 0.25, -s * 0.55, 0), info.Color:Lerp(Color3.new(0, 0, 0), 0.3))
	add(Vector3.new(s * 0.3, s * 0.2, s * 0.4), CFrame.new(s * 0.25, -s * 0.55, 0), info.Color:Lerp(Color3.new(0, 0, 0), 0.3))
	if kind == "Boss" or kind == "MegaBoss" then
		-- Krone
		add(Vector3.new(s * 0.6, s * 0.2, s * 0.6), CFrame.new(0, s * 0.6, 0), Color3.fromRGB(255, 210, 40), Enum.Material.Neon)
	end
	end -- Ende: Monster aus Bloecken

	setupTarget(model, main, kind, monsterType, zoneName, info.HP, info.Reward)
	model:SetAttribute("Damage", info.Damage)
	model:SetAttribute("Speed", info.Speed)
	model:SetAttribute("HomeX", position.X)
	model:SetAttribute("HomeZ", position.Z)
	model:SetAttribute("GroundY", position.Y + s / 2)

	local isBig = kind ~= "Monster"
	local nameColor = isBig and Color3.fromRGB(255, 210, 40) or Color3.new(1, 1, 1)
	local title = (kind == "MegaBoss") and ("ADMIN-BOSS: " .. monsterType) or (kind == "Boss" and ("BOSS: " .. monsterType) or monsterType)
	makeBillboard(main, title, nameColor, s * 0.9 + (isBig and 5 or 2.5), isBig and 320 or 140, isBig and 50 or 26)
	addHPBar(main, isBig and 280 or 110, isBig and 34 or 18, s * 0.9 + (isBig and 2 or 1), isBig and Color3.fromRGB(255, 90, 90) or Color3.fromRGB(255, 120, 120))
	model.Parent = TargetFolder
	updateHPBar(model)
	return model
end

local function spawnRandomMonster(zone)
	local monsterType = (math.random() < 0.65) and zone.Monsters[1] or zone.Monsters[2]
	createMonster(zone.Name, monsterType, randomZonePosition(zone.Name, 20), "Monster")
end

local function spawnBoss(zone)
	local pos = ZoneCenters[zone.Name] + Vector3.new(0, 0, -70)
	createMonster(zone.Name, zone.Boss, pos, "Boss")
	notifyAll("BOSS " .. zone.Boss .. " ist in der Welt " .. zone.Name .. " aufgetaucht!", Color3.fromRGB(255, 210, 40))
end

for _, zone in ipairs(Config.Zones) do
	for _ = 1, Config.CrystalsPerZone do
		spawnRandomCrystal(zone)
	end
	for _ = 1, Config.MonstersPerZone do
		spawnRandomMonster(zone)
	end
	createMonster(zone.Name, zone.Boss, ZoneCenters[zone.Name] + Vector3.new(0, 0, -70), "Boss")
end

-- ---------- Truhen ----------
local createChest -- weiter unten

-- ---------- Ziel besiegt ----------
local function defeatTarget(model)
	local hitBy = HitBy[model] or {}
	HitBy[model] = nil
	LastHit[model] = nil
	local kind = model:GetAttribute("Kind")
	local typeName = model:GetAttribute("Type")
	local zoneName = model:GetAttribute("Zone")
	local reward = model:GetAttribute("Reward")
	local zone = Config.GetZone(zoneName)
	local pos = model.PrimaryPart.Position
	local isBig = kind ~= "Crystal" and kind ~= "Monster"

	local info = nil
	if kind == "Monster" then
		info = Config.Monsters[typeName]
	elseif kind == "Boss" then
		info = Config.Bosses[typeName]
	end

	for player in pairs(hitBy) do
		local data = PlayerData[player]
		if player.Parent == Players and data then
			local gained = addCrystals(player, reward)
			RE.HitEffect:FireClient(player, pos, gained, isBig)
			if kind == "Monster" or kind == "Boss" or kind == "MegaBoss" then
				data.Kills = data.Kills + 1
			end
			-- Schwert-Beute
			if info and info.Drops then
				for _, drop in ipairs(info.Drops) do
					if math.random() * 100 <= drop.Chance then
						if giveSword(player, drop.Sword) then
							notify(player, "BEUTE: " .. drop.Sword .. "!", Color3.fromRGB(255, 210, 40))
							local sw = Config.GetSword(drop.Sword)
							if Config.Rarities[sw.Rarity].Order >= 4 then
								notifyAll(player.Name .. " hat " .. drop.Sword .. " erbeutet!", Config.Rarities[sw.Rarity].Color)
							end
						end
					end
				end
			end
			-- Boss-Truhe: jeder Mitkaempfer bekommt ein Pet
			if kind == "Boss" or kind == "MegaBoss" then
				local luck = (kind == "MegaBoss") and 6 or 3
				local template, chance = rollPet(zone.Egg, luck)
				local pet = givePet(player, template)
				if pet then
					RE.HatchResult:FireClient(player, pet, chance, "Boss-Truhe")
					announceRare(player, pet)
				end
				notify(player, "Boss besiegt! +" .. Config.FormatNumber(gained) .. " Kristalle", Color3.fromRGB(255, 210, 40))
			elseif kind == "Giant" then
				notify(player, "Riesenkristall zerstoert! +" .. Config.FormatNumber(gained) .. " Kristalle", Color3.fromRGB(150, 230, 255))
			end
			sendData(player)
		end
	end

	poofEffect(pos, model.PrimaryPart.Color, isBig)
	model:Destroy()

	if kind == "Crystal" then
		task.delay(3, function()
			spawnRandomCrystal(zone)
		end)
	elseif kind == "Monster" then
		task.delay(5, function()
			spawnRandomMonster(zone)
		end)
	elseif kind == "Boss" then
		notifyAll("Boss " .. typeName .. " wurde besiegt! Er kommt in " .. Config.BossRespawn .. " Sekunden wieder.", Color3.fromRGB(255, 210, 40))
		task.delay(Config.BossRespawn, function()
			spawnBoss(zone)
		end)
	end
end

local function damageTarget(model, amount, player)
	if not model.Parent or not model:GetAttribute("IsTarget") then
		return
	end
	local hp = model:GetAttribute("HP")
	if hp <= 0 then
		return
	end
	HitBy[model] = HitBy[model] or {}
	HitBy[model][player] = true
	hp = hp - amount
	model:SetAttribute("HP", math.max(hp, 0))
	updateHPBar(model)
	if hp <= 0 then
		defeatTarget(model)
	end
end

-- Spieler schlaegt zu
local lastAttack = {}
RE.Attack.OnServerEvent:Connect(function(player, model)
	local data = PlayerData[player]
	if not data or typeof(model) ~= "Instance" or model.Parent ~= TargetFolder or not model.PrimaryPart then
		return
	end
	local now = os.clock()
	if lastAttack[player] and now - lastAttack[player] < Config.HitCooldown then
		return
	end
	lastAttack[player] = now
	if not data.Zones[model:GetAttribute("Zone")] then
		notify(player, "Schalte diese Welt zuerst frei!", RED)
		return
	end
	local root = getRoot(player)
	if not root then
		return
	end
	local main = model.PrimaryPart
	if (root.Position - main.Position).Magnitude > Config.HitRange + main.Size.Magnitude / 2 then
		return
	end
	damageTarget(model, getSwordDamage(player), player)
end)

-- ============================================================
--  MONSTER-KI (laufen zu Spielern und schlagen zu)
-- ============================================================
local function inSafeZone(position)
	for name in pairs(ZoneCenters) do
		local sp = spawnPoint(name)
		local d = Vector3.new(position.X - sp.X, 0, position.Z - sp.Z).Magnitude
		if d < Config.SafeZoneRadius then
			return true
		end
	end
	return false
end

local lastMonsterAttack = {} -- [model] = os.clock()

task.spawn(function()
	local dt = 0.1
	while true do
		dt = task.wait(0.1)
		local now = os.clock()
		for _, model in ipairs(TargetFolder:GetChildren()) do
			local kind = model:GetAttribute("Kind")
			local main = model.PrimaryPart
			if main and (kind == "Monster" or kind == "Boss" or kind == "MegaBoss") then
				local zoneName = model:GetAttribute("Zone")
				local aggro = (kind == "Monster") and 35 or 70
				local reach = main.Size.X / 2 + 4
				-- naechsten Spieler suchen
				local targetRoot, bestDist = nil, aggro
				for _, p in ipairs(Players:GetPlayers()) do
					local root = getRoot(p)
					local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
					if root and hum and hum.Health > 0 and not inSafeZone(root.Position) and zoneAt(root.Position) == zoneName then
						local d = (root.Position - main.Position).Magnitude
						if d < bestDist then
							targetRoot, bestDist = root, d
						end
					end
				end

				local groundY = model:GetAttribute("GroundY")
				local goal
				if targetRoot then
					goal = Vector3.new(targetRoot.Position.X, groundY, targetRoot.Position.Z)
				else
					goal = Vector3.new(model:GetAttribute("HomeX"), groundY, model:GetAttribute("HomeZ"))
				end
				local flat = Vector3.new(goal.X - main.Position.X, 0, goal.Z - main.Position.Z)
				local dist = flat.Magnitude
				local pos = Vector3.new(main.Position.X, groundY, main.Position.Z)
				local moving = false
				if dist > reach then
					local step = math.min(model:GetAttribute("Speed") * dt, dist - reach)
					local newPos = pos + flat.Unit * step
					-- nicht in die sichere Zone laufen
					if not inSafeZone(newPos) then
						pos = newPos
						moving = true
					end
				end
				-- beim Laufen leicht hin und her watscheln (statt hoch und runter huepfen)
				local waddle = moving and CFrame.Angles(0, 0, math.rad(math.sin(now * 9) * 7)) or CFrame.new()
				if dist > 0.5 then
					model:PivotTo(CFrame.lookAt(pos, Vector3.new(goal.X, pos.Y, goal.Z)) * waddle)
				else
					local look = main.CFrame.LookVector
					local flatLook = Vector3.new(look.X, 0, look.Z)
					if flatLook.Magnitude > 0.01 then
						model:PivotTo(CFrame.lookAt(pos, pos + flatLook))
					else
						model:PivotTo(CFrame.new(pos))
					end
				end

				-- Angreifen
				if targetRoot and bestDist <= reach + 3 then
					local last = lastMonsterAttack[model] or 0
					if now - last > 1.5 then
						lastMonsterAttack[model] = now
						local hum = targetRoot.Parent:FindFirstChildOfClass("Humanoid")
						if hum then
							hum:TakeDamage(model:GetAttribute("Damage"))
						end
					end
				end
			end
		end
		-- Aufraeumen
		for model in pairs(lastMonsterAttack) do
			if not model.Parent then
				lastMonsterAttack[model] = nil
			end
		end
	end
end)

-- ============================================================
--  TRUHEN (geben Pets!)
-- ============================================================
createChest = function(zoneName, position, golden)
	local zone = Config.GetZone(zoneName)
	local model = Instance.new("Model")
	model.Name = golden and "Goldtruhe" or "Truhe"
	local woodColor = golden and Color3.fromRGB(255, 200, 40) or Color3.fromRGB(130, 80, 40)
	local base = makePart({ Name = "Base", Size = Vector3.new(5, 3, 3.5), Position = position + Vector3.new(0, 1.5, 0), Color = woodColor, Material = golden and Enum.Material.Neon or Enum.Material.Wood, Parent = model })
	local lid = makePart({ Name = "Lid", Size = Vector3.new(5.2, 1.2, 3.7), Position = position + Vector3.new(0, 3.6, 0), Color = woodColor:Lerp(Color3.new(0, 0, 0), 0.2), Material = golden and Enum.Material.Neon or Enum.Material.Wood, Parent = model })
	makePart({ Name = "Band", Size = Vector3.new(0.6, 4.4, 3.8), Position = position + Vector3.new(0, 2.2, 0), Color = Color3.fromRGB(255, 220, 80), Material = Enum.Material.Metal, Parent = model })
	makePart({ Name = "Lock", Size = Vector3.new(0.8, 0.8, 0.3), Position = position + Vector3.new(0, 3, -1.95), Color = Color3.fromRGB(255, 240, 150), Material = Enum.Material.Neon, Parent = model })
	model.PrimaryPart = base
	model:SetAttribute("Zone", zoneName)
	model:SetAttribute("Golden", golden == true)

	makeBillboard(lid, golden and "GOLDTRUHE" or "Truhe", golden and Color3.fromRGB(255, 220, 80) or Color3.new(1, 1, 1), 3, 160, 34)
	local sparkles = Instance.new("Sparkles")
	sparkles.SparkleColor = golden and Color3.fromRGB(255, 230, 100) or Color3.fromRGB(200, 200, 255)
	sparkles.Parent = lid

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Oeffnen"
	prompt.ObjectText = golden and "Goldtruhe" or "Truhe"
	prompt.HoldDuration = 0.6
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = base

	prompt.Triggered:Connect(function(player)
		local data = PlayerData[player]
		if not data or not model.Parent then
			return
		end
		if not data.Zones[zoneName] then
			notify(player, "Schalte zuerst die Welt " .. zoneName .. " frei!", RED)
			return
		end
		model.Parent = nil -- sofort weg, damit sie nur einer bekommt
		local luck = golden and 6 or Config.ChestLuck
		local template, chance = rollPet(zone.Egg, luck)
		local pet = givePet(player, template)
		local gained = addCrystals(player, zone.ChestCrystals * (golden and 5 or 1))
		RE.HitEffect:FireClient(player, position, gained, golden)
		if pet then
			RE.HatchResult:FireClient(player, pet, chance, golden and "Goldtruhe" or "Truhe")
			announceRare(player, pet)
		end
		poofEffect(position + Vector3.new(0, 2, 0), woodColor, golden)
		model:Destroy()
		sendData(player)
	end)

	model.Parent = ChestFolder
	return model
end

-- Truhen nachspawnen
task.spawn(function()
	while true do
		for _, zone in ipairs(Config.Zones) do
			local count = 0
			for _, c in ipairs(ChestFolder:GetChildren()) do
				if c:GetAttribute("Zone") == zone.Name and not c:GetAttribute("Golden") then
					count = count + 1
				end
			end
			if count < Config.ChestsPerZone then
				createChest(zone.Name, randomZonePosition(zone.Name), false)
			end
		end
		task.wait(Config.ChestRespawn)
	end
end)

-- ============================================================
--  RIESENKRISTALL-EVENT
-- ============================================================
local function spawnGiant(zone, position)
	local giant = createCrystal(zone.Name, zone.Crystals[2], position, true)
	notifyAll("Ein RIESENKRISTALL ist in der Welt " .. zone.Name .. " erschienen! Holt eure Party!", Color3.fromRGB(150, 230, 255))
	task.delay(Config.GiantLifetime, function()
		if giant.Parent then
			HitBy[giant] = nil
			giant:Destroy()
		end
	end)
	return giant
end

task.spawn(function()
	while true do
		task.wait(Config.GiantInterval)
		local existing = false
		for _, m in ipairs(TargetFolder:GetChildren()) do
			if m:GetAttribute("Kind") == "Giant" then
				existing = true
			end
		end
		if not existing and #Players:GetPlayers() > 0 then
			local options = {}
			for _, zone in ipairs(Config.Zones) do
				for _, p in ipairs(Players:GetPlayers()) do
					local d = PlayerData[p]
					if d and d.Zones[zone.Name] then
						table.insert(options, zone)
						break
					end
				end
			end
			if #options > 0 then
				local zone = options[math.random(1, #options)]
				spawnGiant(zone, ZoneCenters[zone.Name] + Vector3.new(math.random(-60, 60), 0, math.random(-90, -40)))
			end
		end
	end
end)

-- ============================================================
--  PETS (anzeigen + automatisch angreifen)
-- ============================================================
local PetModels = {}   -- [player] = { [petId] = part }
local PetTargets = {}  -- [player] = model

local function createPetModel(player, pet, id)
	local rarityColor = Config.Rarities[pet.Rarity].Color
	local shiny = Config.Rarities[pet.Rarity].Order >= 4
	local body = makePart({
		Name = "Pet_" .. id,
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(2.2, 2.2, 2.2),
		Color = rarityColor,
		Material = shiny and Enum.Material.Neon or Enum.Material.SmoothPlastic,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		Parent = PetFolder,
	})
	local root = getRoot(player)
	if root then
		body.CFrame = root.CFrame
	end
	-- Eigenes Modell aus der Toolbox? (ServerStorage > Modelle > Pets > Name)
	local templates = getModelFolder("Pets")
	local template = templates and templates:FindFirstChild(pet.Name)
	if template then
		body.Transparency = 1
		local visual = attachVisual(body, template, 3)
		visual.Parent = body
		for _, d in ipairs(visual:GetDescendants()) do
			if d:IsA("BasePart") then
				d.CanQuery = false
			end
		end
	else
		local function attach(size, offset, color, shape)
			local p = makePart({ Size = size, Color = color, Shape = shape or Enum.PartType.Ball, CanQuery = false, CanTouch = false, CFrame = body.CFrame * offset, Parent = body })
			weldTo(body, p)
		end
		attach(Vector3.new(0.45, 0.45, 0.45), CFrame.new(-0.45, 0.3, -0.95), Color3.new(0, 0, 0))
		attach(Vector3.new(0.45, 0.45, 0.45), CFrame.new(0.45, 0.3, -0.95), Color3.new(0, 0, 0))
		attach(Vector3.new(0.6, 0.9, 0.3), CFrame.new(-0.6, 1.1, 0), rarityColor, Enum.PartType.Block)
		attach(Vector3.new(0.6, 0.9, 0.3), CFrame.new(0.6, 1.1, 0), rarityColor, Enum.PartType.Block)
	end
	if pet.Rarity == "Admin" then
		local sp = Instance.new("Sparkles")
		sp.SparkleColor = rarityColor
		sp.Parent = body
	end
	makeBillboard(body, pet.Name, rarityColor, 2.2, 140, 24)
	return body
end

refreshPetVisuals = function(player)
	local data = PlayerData[player]
	PetModels[player] = PetModels[player] or {}
	local models = PetModels[player]
	for id, part in pairs(models) do
		if not data or not isEquipped(data, id) then
			part:Destroy()
			models[id] = nil
		end
	end
	if not data then
		return
	end
	for _, id in ipairs(data.Equipped) do
		if not models[id] and data.Pets[id] then
			models[id] = createPetModel(player, data.Pets[id], id)
		end
	end
end

RunService.Heartbeat:Connect(function(dt)
	local t = os.clock()
	for player, models in pairs(PetModels) do
		local root = getRoot(player)
		local data = PlayerData[player]
		if root and data then
			local target = PetTargets[player]
			if target and (not target.Parent or not target.PrimaryPart) then
				target = nil
				PetTargets[player] = nil
			end
			local count = #data.Equipped
			for i, id in ipairs(data.Equipped) do
				local part = models[id]
				if part then
					local goal
					if target then
						local tp = target.PrimaryPart
						local angle = (i / count) * math.pi * 2 + t * 2
						local radius = tp.Size.X / 2 + 2.5
						local pos = tp.Position + Vector3.new(math.cos(angle) * radius, -tp.Size.Y / 2 + 1.5 + math.abs(math.sin(t * 10 + i)) * 1.2, math.sin(angle) * radius)
						goal = CFrame.lookAt(pos, tp.Position)
					else
						local side = (i - (count + 1) / 2) * 3.5
						local pos = (root.CFrame * CFrame.new(side, 0, 6)).Position
						pos = Vector3.new(pos.X, root.Position.Y - 1.5 + math.sin(t * 4 + i) * 0.4, pos.Z)
						goal = CFrame.lookAt(pos, pos + root.CFrame.LookVector)
					end
					part.CFrame = part.CFrame:Lerp(goal, math.clamp(dt * 8, 0, 1))
				end
			end
		end
	end
end)

task.spawn(function()
	while true do
		task.wait(Config.PetHitInterval)
		for _, player in ipairs(Players:GetPlayers()) do
			local data = PlayerData[player]
			local root = getRoot(player)
			if data and root and #data.Equipped > 0 then
				local target = PetTargets[player]
				if target and (not target.Parent or not target.PrimaryPart or (target.PrimaryPart.Position - root.Position).Magnitude > Config.PetRange) then
					target = nil
				end
				if not target then
					local best, bestDist = nil, Config.PetRange
					for _, m in ipairs(TargetFolder:GetChildren()) do
						if m.PrimaryPart and data.Zones[m:GetAttribute("Zone")] then
							local d = (m.PrimaryPart.Position - root.Position).Magnitude
							if d < bestDist then
								best, bestDist = m, d
							end
						end
					end
					target = best
				end
				PetTargets[player] = target
				if target then
					damageTarget(target, getPetPower(player), player)
				end
			end
		end
	end
end)

-- ============================================================
--  SCHWERT IN DER HAND
-- ============================================================
attachSword = function(player)
	local char = player.Character
	local data = PlayerData[player]
	if not char or not data then
		return
	end
	local old = char:FindFirstChild("SwordVisual")
	if old then
		old:Destroy()
	end
	local item = data.EquippedSword and data.Swords[data.EquippedSword]
	if not item then
		return
	end
	local sword = Config.GetSword(item.Name)
	local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
	if not sword or not hand then
		return
	end
	local grip = hand.CFrame * CFrame.new(0, -hand.Size.Y / 2, 0) * CFrame.Angles(-math.pi / 2, 0, 0)

	local function finishParts(model)
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") then
				d.Anchored = false
				d.CanCollide = false
				d.CanQuery = false
				d.CanTouch = false
				d.Massless = true
			end
		end
	end

	-- Eigenes Schwert aus der Toolbox? (ServerStorage > Modelle > Schwerter > Name)
	local templates = getModelFolder("Schwerter")
	local template = templates and templates:FindFirstChild(sword.Name)
	if template then
		local model = cloneAsModel(template)
		model.Name = "SwordVisual"
		local handle = model:FindFirstChild("Handle")
		finishParts(model)
		if template:IsA("Tool") and handle and handle:IsA("BasePart") then
			-- richtige Haltung wie bei einem echten Roblox-Tool
			local attachment = hand:FindFirstChild("RightGripAttachment")
			local weld = Instance.new("Weld")
			weld.Part0 = hand
			weld.Part1 = handle
			weld.C0 = attachment and attachment.CFrame or CFrame.new(0, -hand.Size.Y / 2, 0) * CFrame.Angles(-math.pi / 2, 0, 0)
			weld.C1 = template.Grip
			weld.Parent = handle
			model.Parent = char
		else
			scaleModelTo(model, 5)
			local cf = model:GetBoundingBox()
			model:PivotTo(grip * CFrame.new(0, 2.2, 0) * cf:ToObjectSpace(model:GetPivot()))
			for _, d in ipairs(model:GetDescendants()) do
				if d:IsA("BasePart") then
					local w = Instance.new("WeldConstraint")
					w.Part0 = hand
					w.Part1 = d
					w.Parent = d
				end
			end
			model.Parent = char
		end
		return
	end

	-- Schwert aus Bloecken: Griff, Knauf, Parierstange, Klinge und Spitze
	local model = Instance.new("Model")
	model.Name = "SwordVisual"
	local rarity = Config.Rarities[sword.Rarity]
	local shiny = rarity.Order >= 3
	local bladeMat = shiny and Enum.Material.Neon or Enum.Material.Metal
	local function piece(size, offset, color, material, shape)
		local p = Instance.new("Part")
		p.Shape = shape or Enum.PartType.Block
		p.Size = size
		p.CFrame = grip * offset
		p.Color = color
		p.Material = material
		p.Parent = model
		local w = Instance.new("WeldConstraint")
		w.Part0 = hand
		w.Part1 = p
		w.Parent = p
		return p
	end
	piece(Vector3.new(0.3, 1.1, 0.3), CFrame.new(0, 0, 0), Color3.fromRGB(60, 40, 25), Enum.Material.Fabric)
	piece(Vector3.new(0.45, 0.45, 0.45), CFrame.new(0, -0.65, 0), rarity.Color, Enum.Material.Neon, Enum.PartType.Ball)
	piece(Vector3.new(1.6, 0.25, 0.4), CFrame.new(0, 0.65, 0), Color3.fromRGB(255, 205, 60), Enum.Material.Metal)
	piece(Vector3.new(0.4, 3.4, 0.12), CFrame.new(0, 2.5, 0), sword.Color, bladeMat)
	local tip = Instance.new("WedgePart")
	tip.Size = Vector3.new(0.12, 0.6, 0.2)
	tip.CFrame = grip * CFrame.new(0, 4.5, 0.1) * CFrame.Angles(0, math.rad(90), 0)
	tip.Color = sword.Color
	tip.Material = bladeMat
	tip.Parent = model
	local tw = Instance.new("WeldConstraint")
	tw.Part0 = hand
	tw.Part1 = tip
	tw.Parent = tip
	if shiny then
		local light = Instance.new("PointLight")
		light.Color = sword.Color
		light.Range = 8
		light.Brightness = 1.5
		light.Parent = model:FindFirstChildWhichIsA("BasePart")
	end
	finishParts(model)
	model.Parent = char
end

-- ============================================================
--  EIER
-- ============================================================
local lastEgg = {}
local function buyEgg(player, eggName)
	local data = PlayerData[player]
	local egg = Config.Eggs[eggName]
	if not data or not egg then
		return
	end
	local now = os.clock()
	if lastEgg[player] and now - lastEgg[player] < 0.8 then
		return
	end
	lastEgg[player] = now
	if not data.Zones[egg.Zone] then
		notify(player, "Schalte zuerst die Welt " .. egg.Zone .. " frei!", RED)
		return
	end
	if countTable(data.Pets) >= Config.MaxPets then
		notify(player, "Dein Pet-Inventar ist voll!", RED)
		return
	end
	if data.Crystals < egg.Price then
		notify(player, "Nicht genug Kristalle! Du brauchst " .. Config.FormatNumber(egg.Price) .. ".", RED)
		return
	end
	data.Crystals = data.Crystals - egg.Price
	local template, chance = rollPet(eggName, 1)
	local pet = givePet(player, template)
	data.EggsHatched = data.EggsHatched + 1
	RE.HatchResult:FireClient(player, pet, chance, eggName)
	announceRare(player, pet)
	sendData(player)
end

for prompt, eggName in pairs(EggPrompts) do
	prompt.Triggered:Connect(function(player)
		buyEgg(player, eggName)
	end)
end

-- ============================================================
--  PETS & SCHWERTER VERWALTEN
-- ============================================================
local function isInTrade(player, kind, id)
	local s = Trades[player]
	if not s then
		return false
	end
	for _, offered in ipairs(s.Offer[player][kind]) do
		if offered == id then
			return true
		end
	end
	return false
end

RE.EquipPet.OnServerEvent:Connect(function(player, id)
	local data = PlayerData[player]
	if not data or type(id) ~= "string" or not data.Pets[id] or isEquipped(data, id) then
		return
	end
	if #data.Equipped >= Config.MaxEquippedPets then
		notify(player, "Du kannst nur " .. Config.MaxEquippedPets .. " Pets ausruesten.", RED)
		return
	end
	table.insert(data.Equipped, id)
	refreshPetVisuals(player)
	sendData(player)
end)

RE.UnequipPet.OnServerEvent:Connect(function(player, id)
	local data = PlayerData[player]
	if not data or type(id) ~= "string" then
		return
	end
	local eq, index = isEquipped(data, id)
	if eq then
		table.remove(data.Equipped, index)
		refreshPetVisuals(player)
		sendData(player)
	end
end)

RE.DeletePet.OnServerEvent:Connect(function(player, id)
	local data = PlayerData[player]
	if not data or type(id) ~= "string" or not data.Pets[id] then
		return
	end
	if isInTrade(player, "Pets", id) then
		notify(player, "Dieses Pet ist gerade im Trade.", RED)
		return
	end
	local eq, index = isEquipped(data, id)
	if eq then
		table.remove(data.Equipped, index)
	end
	data.Pets[id] = nil
	refreshPetVisuals(player)
	sendData(player)
end)

RE.EquipBest.OnServerEvent:Connect(function(player)
	local data = PlayerData[player]
	if not data then
		return
	end
	local list = {}
	for id, pet in pairs(data.Pets) do
		table.insert(list, { id = id, power = pet.Power })
	end
	table.sort(list, function(a, b)
		return a.power > b.power
	end)
	data.Equipped = {}
	for i = 1, math.min(Config.MaxEquippedPets, #list) do
		table.insert(data.Equipped, list[i].id)
	end
	refreshPetVisuals(player)
	sendData(player)
end)

RE.BuySword.OnServerEvent:Connect(function(player, name)
	local data = PlayerData[player]
	if not data or type(name) ~= "string" then
		return
	end
	local sword = Config.GetSword(name)
	if not sword or not sword.Price then
		return
	end
	if data.Crystals < sword.Price then
		notify(player, "Nicht genug Kristalle!", RED)
		return
	end
	data.Crystals = data.Crystals - sword.Price
	if giveSword(player, name) then
		notify(player, "Gekauft: " .. name .. "!", GREEN)
	else
		data.Crystals = data.Crystals + sword.Price
	end
	sendData(player)
end)

RE.EquipSword.OnServerEvent:Connect(function(player, id)
	local data = PlayerData[player]
	if not data or type(id) ~= "string" or not data.Swords[id] then
		return
	end
	data.EquippedSword = id
	attachSword(player)
	sendData(player)
end)

local function equipBestSword(data)
	local bestId, bestDmg = nil, -1
	for id, item in pairs(data.Swords) do
		local s = Config.GetSword(item.Name)
		if s and s.Damage > bestDmg then
			bestId, bestDmg = id, s.Damage
		end
	end
	data.EquippedSword = bestId
end

RE.DeleteSword.OnServerEvent:Connect(function(player, id)
	local data = PlayerData[player]
	if not data or type(id) ~= "string" or not data.Swords[id] then
		return
	end
	if isInTrade(player, "Swords", id) then
		notify(player, "Dieses Schwert ist gerade im Trade.", RED)
		return
	end
	data.Swords[id] = nil
	if data.EquippedSword == id then
		equipBestSword(data)
		attachSword(player)
	end
	sendData(player)
end)

-- ============================================================
--  WELTEN, TELEPORT, REBIRTH
-- ============================================================
local function teleportTo(player, position)
	local root = getRoot(player)
	if root then
		root.CFrame = CFrame.new(position + Vector3.new(0, 4, 0))
	end
end

RE.UnlockZone.OnServerEvent:Connect(function(player, zoneName)
	local data = PlayerData[player]
	if not data or type(zoneName) ~= "string" then
		return
	end
	local zone, index = Config.GetZone(zoneName)
	if not zone or data.Zones[zoneName] then
		return
	end
	local previous = Config.Zones[index - 1]
	if previous and not data.Zones[previous.Name] then
		notify(player, "Schalte zuerst " .. previous.Name .. " frei!", RED)
		return
	end
	if data.Crystals < zone.Price then
		notify(player, "Nicht genug Kristalle!", RED)
		return
	end
	data.Crystals = data.Crystals - zone.Price
	data.Zones[zoneName] = true
	data.LastZone = zoneName
	notify(player, "Neue Welt freigeschaltet: " .. zoneName .. "!", GREEN)
	teleportTo(player, spawnPoint(zoneName))
	sendData(player)
end)

RE.Teleport.OnServerEvent:Connect(function(player, zoneName)
	if zoneName == "Lobby" then
		teleportTo(player, LobbySpawn)
		return
	end
	local data = PlayerData[player]
	if not data or type(zoneName) ~= "string" or not data.Zones[zoneName] or not ZoneCenters[zoneName] then
		return
	end
	data.LastZone = zoneName
	teleportTo(player, spawnPoint(zoneName))
end)

-- Portal in der Lobby betreten
tryEnterZone = function(player, zoneName)
	local data = PlayerData[player]
	local zone, index = Config.GetZone(zoneName)
	if not data or not zone then
		return
	end
	if data.Zones[zoneName] then
		data.LastZone = zoneName
		teleportTo(player, spawnPoint(zoneName))
		return
	end
	local previous = Config.Zones[index - 1]
	if previous and not data.Zones[previous.Name] then
		notify(player, "Gesperrt! Schalte zuerst die Welt " .. previous.Name .. " frei.", RED)
	else
		notify(player, "Gesperrt! Kaufe " .. zoneName .. " fuer " .. Config.FormatNumber(zone.Price) .. " Kristalle im Welten-Menue.", Color3.fromRGB(255, 200, 100))
	end
end

RE.Rebirth.OnServerEvent:Connect(function(player)
	local data = PlayerData[player]
	if not data then
		return
	end
	local cost = Config.GetRebirthCost(data.Rebirths)
	if data.Crystals < cost then
		notify(player, "Du brauchst " .. Config.FormatNumber(cost) .. " Kristalle fuer einen Rebirth.", RED)
		return
	end
	data.Rebirths = data.Rebirths + 1
	data.Crystals = 0
	data.Zones = { Wald = true }
	data.LastZone = "Wald"
	notify(player, "REBIRTH! Ab jetzt x" .. (1 + data.Rebirths * Config.RebirthBonus) .. " Kristalle!", Color3.fromRGB(255, 200, 40))
	notifyAll(player.Name .. " hat Rebirth " .. data.Rebirths .. " erreicht!", Color3.fromRGB(255, 200, 40))
	teleportTo(player, LobbySpawn)
	sendData(player)
end)

-- ============================================================
--  PARTY
-- ============================================================
local PendingInvites = {}

local function sendPartyUpdate(partyId)
	local party = Parties[partyId]
	if not party then
		return
	end
	local names = {}
	for _, m in ipairs(party.Members) do
		table.insert(names, m.Name)
	end
	for _, m in ipairs(party.Members) do
		RE.PartyUpdate:FireClient(m, { InParty = true, Leader = party.Leader.Name, Members = names })
		sendData(m)
	end
end

local function leaveParty(player)
	local id = PlayerParty[player]
	if not id then
		return
	end
	PlayerParty[player] = nil
	local party = Parties[id]
	if not party then
		return
	end
	for i, m in ipairs(party.Members) do
		if m == player then
			table.remove(party.Members, i)
			break
		end
	end
	if player.Parent == Players then
		RE.PartyUpdate:FireClient(player, { InParty = false })
		sendData(player)
	end
	if #party.Members <= 1 then
		for _, m in ipairs(party.Members) do
			PlayerParty[m] = nil
			RE.PartyUpdate:FireClient(m, { InParty = false })
			notify(m, "Die Party wurde aufgeloest.", GRAY)
			sendData(m)
		end
		Parties[id] = nil
	else
		if party.Leader == player then
			party.Leader = party.Members[1]
		end
		for _, m in ipairs(party.Members) do
			notify(m, player.Name .. " hat die Party verlassen.", GRAY)
		end
		sendPartyUpdate(id)
	end
end

RE.PartyInvite.OnServerEvent:Connect(function(player, target)
	if typeof(target) ~= "Instance" or not target:IsA("Player") or target == player or target.Parent ~= Players then
		return
	end
	if PlayerParty[target] then
		notify(player, target.Name .. " ist schon in einer Party.", RED)
		return
	end
	if partySize(player) >= Config.MaxPartySize then
		notify(player, "Deine Party ist voll.", RED)
		return
	end
	PendingInvites[target] = PendingInvites[target] or {}
	PendingInvites[target][player] = true
	RE.PartyInviteReceived:FireClient(target, player)
	notify(player, "Einladung an " .. target.Name .. " gesendet!", Color3.fromRGB(100, 200, 255))
end)

RE.PartyRespond.OnServerEvent:Connect(function(player, inviter, accept)
	if typeof(inviter) ~= "Instance" or not inviter:IsA("Player") then
		return
	end
	local pending = PendingInvites[player]
	if not pending or not pending[inviter] then
		return
	end
	pending[inviter] = nil
	if not accept then
		if inviter.Parent == Players then
			notify(inviter, player.Name .. " hat die Einladung abgelehnt.", GRAY)
		end
		return
	end
	if inviter.Parent ~= Players then
		return
	end
	if PlayerParty[player] then
		leaveParty(player)
	end
	local id = PlayerParty[inviter]
	if not id then
		id = nextPartyId
		nextPartyId = nextPartyId + 1
		Parties[id] = { Leader = inviter, Members = { inviter } }
		PlayerParty[inviter] = id
	end
	local party = Parties[id]
	if #party.Members >= Config.MaxPartySize then
		notify(player, "Die Party ist leider voll.", RED)
		return
	end
	table.insert(party.Members, player)
	PlayerParty[player] = id
	for _, m in ipairs(party.Members) do
		notify(m, player.Name .. " ist der Party beigetreten! (+" .. math.floor(Config.PartyBonus * 100) .. "% Kristalle)", GREEN)
	end
	sendPartyUpdate(id)
end)

RE.PartyLeave.OnServerEvent:Connect(function(player)
	leaveParty(player)
end)

RE.PartyTeleport.OnServerEvent:Connect(function(player, targetName)
	if type(targetName) ~= "string" then
		return
	end
	local target = Players:FindFirstChild(targetName)
	local id = PlayerParty[player]
	if not target or not id or PlayerParty[target] ~= id then
		return
	end
	local targetRoot = getRoot(target)
	local data = PlayerData[player]
	if targetRoot and data then
		local zoneName = zoneAt(targetRoot.Position)
		if zoneName and not data.Zones[zoneName] then
			notify(player, "Du hast die Welt " .. zoneName .. " noch nicht freigeschaltet.", RED)
			return
		end
		teleportTo(player, targetRoot.Position + Vector3.new(3, 0, 3))
	end
end)

-- ============================================================
--  TRADING (Pets UND Schwerter)
-- ============================================================
local PendingTrades = {}

local function offerForClient(data, offer)
	local list = {}
	for _, id in ipairs(offer.Pets) do
		local pet = data.Pets[id]
		if pet then
			table.insert(list, { Kind = "Pet", Id = id, Name = pet.Name, Rarity = pet.Rarity, Power = pet.Power })
		end
	end
	for _, id in ipairs(offer.Swords) do
		local item = data.Swords[id]
		local sword = item and Config.GetSword(item.Name)
		if sword then
			table.insert(list, { Kind = "Sword", Id = id, Name = sword.Name, Rarity = sword.Rarity, Power = sword.Damage })
		end
	end
	return list
end

local function sendTradeUpdate(session)
	for _, p in ipairs({ session.A, session.B }) do
		local other = (p == session.A) and session.B or session.A
		RE.TradeUpdate:FireClient(p, {
			Active = true,
			Partner = other.Name,
			MyOffer = offerForClient(PlayerData[p], session.Offer[p]),
			TheirOffer = offerForClient(PlayerData[other], session.Offer[other]),
			MyAccepted = session.Accepted[p] == true,
			TheirAccepted = session.Accepted[other] == true,
		})
	end
end

local function endTrade(session, message)
	for _, p in ipairs({ session.A, session.B }) do
		if Trades[p] == session then
			Trades[p] = nil
		end
		if p.Parent == Players then
			RE.TradeUpdate:FireClient(p, { Active = false })
			if message then
				notify(p, message, GRAY)
			end
		end
	end
end

local function executeTrade(session)
	local A, B = session.A, session.B
	local dA, dB = PlayerData[A], PlayerData[B]
	if not dA or not dB then
		endTrade(session, "Trade abgebrochen.")
		return
	end
	local oA, oB = session.Offer[A], session.Offer[B]
	-- alles pruefen
	for _, side in ipairs({ { oA, dA }, { oB, dB } }) do
		for _, id in ipairs(side[1].Pets) do
			if not side[2].Pets[id] then
				endTrade(session, "Trade abgebrochen (Pet fehlt).")
				return
			end
		end
		for _, id in ipairs(side[1].Swords) do
			if not side[2].Swords[id] then
				endTrade(session, "Trade abgebrochen (Schwert fehlt).")
				return
			end
		end
	end
	if countTable(dA.Pets) - #oA.Pets + #oB.Pets > Config.MaxPets
		or countTable(dB.Pets) - #oB.Pets + #oA.Pets > Config.MaxPets
		or countTable(dA.Swords) - #oA.Swords + #oB.Swords > Config.MaxSwords
		or countTable(dB.Swords) - #oB.Swords + #oA.Swords > Config.MaxSwords then
		endTrade(session, "Trade abgebrochen: Ein Inventar ist zu voll.")
		return
	end

	local function takeItems(data, offer)
		local pets, swords = {}, {}
		for _, id in ipairs(offer.Pets) do
			table.insert(pets, data.Pets[id])
			data.Pets[id] = nil
			local eq, index = isEquipped(data, id)
			if eq then
				table.remove(data.Equipped, index)
			end
		end
		for _, id in ipairs(offer.Swords) do
			table.insert(swords, data.Swords[id])
			data.Swords[id] = nil
			if data.EquippedSword == id then
				data.EquippedSword = nil
			end
		end
		return pets, swords
	end

	local function putItems(data, pets, swords)
		for _, pet in ipairs(pets) do
			data.Pets[newId(data)] = pet
		end
		for _, item in ipairs(swords) do
			data.Swords[newId(data)] = item
		end
		if not data.EquippedSword then
			equipBestSword(data)
		end
	end

	local petsA, swordsA = takeItems(dA, oA)
	local petsB, swordsB = takeItems(dB, oB)
	putItems(dB, petsA, swordsA)
	putItems(dA, petsB, swordsB)

	endTrade(session, nil)
	notify(A, "Trade mit " .. B.Name .. " erfolgreich!", GREEN)
	notify(B, "Trade mit " .. A.Name .. " erfolgreich!", GREEN)
	for _, p in ipairs({ A, B }) do
		refreshPetVisuals(p)
		attachSword(p)
		sendData(p)
		task.spawn(saveData, p)
	end
end

RE.TradeRequest.OnServerEvent:Connect(function(player, target)
	if typeof(target) ~= "Instance" or not target:IsA("Player") or target == player or target.Parent ~= Players then
		return
	end
	if Trades[player] or Trades[target] then
		notify(player, "Einer von euch ist schon in einem Trade.", RED)
		return
	end
	PendingTrades[target] = PendingTrades[target] or {}
	PendingTrades[target][player] = true
	RE.TradeRequestReceived:FireClient(target, player)
	notify(player, "Trade-Anfrage an " .. target.Name .. " gesendet!", Color3.fromRGB(100, 200, 255))
end)

RE.TradeRespond.OnServerEvent:Connect(function(player, requester, accept)
	if typeof(requester) ~= "Instance" or not requester:IsA("Player") then
		return
	end
	local pending = PendingTrades[player]
	if not pending or not pending[requester] then
		return
	end
	pending[requester] = nil
	if not accept then
		if requester.Parent == Players then
			notify(requester, player.Name .. " hat den Trade abgelehnt.", GRAY)
		end
		return
	end
	if requester.Parent ~= Players or Trades[player] or Trades[requester] then
		notify(player, "Trade nicht moeglich.", RED)
		return
	end
	local session = {
		A = requester,
		B = player,
		Offer = { [requester] = { Pets = {}, Swords = {} }, [player] = { Pets = {}, Swords = {} } },
		Accepted = {},
	}
	Trades[requester] = session
	Trades[player] = session
	sendTradeUpdate(session)
end)

RE.TradeSetOffer.OnServerEvent:Connect(function(player, petIds, swordIds)
	local session = Trades[player]
	local data = PlayerData[player]
	if not session or not data or type(petIds) ~= "table" or type(swordIds) ~= "table" then
		return
	end
	local pets, swords, seen = {}, {}, {}
	local total = 0
	for _, id in ipairs(petIds) do
		if type(id) == "string" and data.Pets[id] and not seen["p" .. id] and total < Config.MaxTradeItems then
			seen["p" .. id] = true
			total = total + 1
			table.insert(pets, id)
		end
	end
	for _, id in ipairs(swordIds) do
		if type(id) == "string" and data.Swords[id] and not seen["s" .. id] and total < Config.MaxTradeItems then
			seen["s" .. id] = true
			total = total + 1
			table.insert(swords, id)
		end
	end
	session.Offer[player] = { Pets = pets, Swords = swords }
	session.Accepted = {} -- bei Aenderung muessen beide neu bestaetigen
	sendTradeUpdate(session)
end)

RE.TradeAccept.OnServerEvent:Connect(function(player)
	local session = Trades[player]
	if not session then
		return
	end
	session.Accepted[player] = true
	if session.Accepted[session.A] and session.Accepted[session.B] then
		executeTrade(session)
	else
		sendTradeUpdate(session)
	end
end)

RE.TradeCancel.OnServerEvent:Connect(function(player)
	local session = Trades[player]
	if session then
		endTrade(session, "Der Trade wurde abgebrochen.")
	end
end)

-- ============================================================
--  ADMIN ABUSE
-- ============================================================
local function broadcastAdminState()
	RE.AdminState:FireAllClients(AdminState)
	for _, p in ipairs(Players:GetPlayers()) do
		sendData(p)
	end
end

local function applyFunStuff(player)
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = AdminState.Speed and 45 or 16
		hum.JumpPower = AdminState.LowGravity and 70 or 50
	end
end

local function applyFunStuffAll()
	workspace.Gravity = AdminState.LowGravity and 60 or 196.2
	for _, p in ipairs(Players:GetPlayers()) do
		applyFunStuff(p)
	end
end

local abuseRound = 0

local function stopAbuse()
	AdminState.Active = false
	AdminState.Announced = false
	AdminState.Boost = 1
	AdminState.LowGravity = false
	AdminState.Speed = false
	applyFunStuffAll()
	broadcastAdminState()
	notifyAll("Admin Abuse ist vorbei! Danke fuers Mitmachen!", Color3.fromRGB(255, 80, 255))
end

local function startAbuse(admin)
	abuseRound = abuseRound + 1
	local round = abuseRound
	AdminState.Announced = false
	AdminState.Active = true
	AdminState.EndAt = workspace:GetServerTimeNow() + Config.AdminAbuseDuration
	AdminState.Boost = math.max(AdminState.Boost, Config.AdminAbuseBoost)
	broadcastAdminState()
	RE.BigMessage:FireAllClients("ADMIN ABUSE STARTET JETZT!", admin and admin.Name or "Admin")
	task.delay(Config.AdminAbuseDuration, function()
		if AdminState.Active and abuseRound == round then
			stopAbuse()
		end
	end)
end

local function adminZone(admin)
	local root = getRoot(admin)
	local zoneName = root and zoneAt(root.Position)
	return Config.GetZone(zoneName or "Wald")
end

local AdminActions = {}

AdminActions.Announce = function(admin, seconds)
	seconds = tonumber(seconds) or 60
	seconds = math.clamp(math.floor(seconds), 10, 1800)
	if AdminState.Active then
		notify(admin, "Admin Abuse laeuft schon!", RED)
		return
	end
	abuseRound = abuseRound + 1
	local round = abuseRound
	AdminState.Announced = true
	AdminState.StartAt = workspace:GetServerTimeNow() + seconds
	broadcastAdminState()
	RE.BigMessage:FireAllClients("ADMIN ABUSE in " .. seconds .. " Sekunden! Bleibt online!", admin.Name)
	task.delay(seconds, function()
		if AdminState.Announced and abuseRound == round then
			startAbuse(admin)
		end
	end)
end

AdminActions.Start = function(admin)
	startAbuse(admin)
end

AdminActions.Stop = function()
	abuseRound = abuseRound + 1
	stopAbuse()
end

AdminActions.Boost = function(admin, amount)
	amount = tonumber(amount) or 1
	AdminState.Boost = math.clamp(amount, 1, 100)
	broadcastAdminState()
	notifyAll("ADMIN: x" .. AdminState.Boost .. " Kristalle fuer ALLE!", Color3.fromRGB(255, 80, 255))
end

AdminActions.LowGravity = function()
	AdminState.LowGravity = not AdminState.LowGravity
	applyFunStuffAll()
	broadcastAdminState()
	notifyAll(AdminState.LowGravity and "ADMIN: Mond-Schwerkraft AN!" or "ADMIN: Schwerkraft wieder normal.", Color3.fromRGB(255, 80, 255))
end

AdminActions.Speed = function()
	AdminState.Speed = not AdminState.Speed
	applyFunStuffAll()
	broadcastAdminState()
	notifyAll(AdminState.Speed and "ADMIN: Super-Speed fuer alle!" or "ADMIN: Speed wieder normal.", Color3.fromRGB(255, 80, 255))
end

AdminActions.CrystalRain = function(admin)
	local zone = adminZone(admin)
	local value = Config.Crystals[zone.Crystals[2]].Reward * 4
	notifyAll("ADMIN: KRISTALL-REGEN in der Welt " .. zone.Name .. "! Lauf durch die Kristalle!", Color3.fromRGB(150, 230, 255))
	task.spawn(function()
		for _ = 1, 60 do
			local pos = randomZonePosition(zone.Name, 15) + Vector3.new(0, 70, 0)
			local drop = makePart({
				Name = "KristallDrop",
				Size = Vector3.new(1.6, 2.6, 1.6),
				Position = pos,
				Color = Color3.fromHSV(math.random(), 0.7, 1),
				Material = Enum.Material.Neon,
				Anchored = false,
				CanCollide = true,
				Parent = EffectFolder,
			})
			local taken = false
			drop.Touched:Connect(function(hit)
				if taken then
					return
				end
				local p = Players:GetPlayerFromCharacter(hit.Parent)
				if p and PlayerData[p] then
					taken = true
					local gained = addCrystals(p, value)
					RE.HitEffect:FireClient(p, drop.Position, gained, false)
					sendData(p)
					drop:Destroy()
				end
			end)
			task.delay(45, function()
				if drop.Parent then
					drop:Destroy()
				end
			end)
			task.wait(0.15)
		end
	end)
end

AdminActions.ChestRain = function(admin)
	local zone = adminZone(admin)
	notifyAll("ADMIN: GOLDTRUHEN-REGEN in der Welt " .. zone.Name .. "!", Color3.fromRGB(255, 210, 40))
	for _ = 1, 10 do
		createChest(zone.Name, randomZonePosition(zone.Name), true)
	end
end

AdminActions.Giant = function(admin)
	local zone = adminZone(admin)
	local root = getRoot(admin)
	local pos = root and Vector3.new(root.Position.X, 0, root.Position.Z) + root.CFrame.LookVector * 25 or ZoneCenters[zone.Name]
	pos = Vector3.new(pos.X, 0, pos.Z)
	spawnGiant(zone, pos)
end

AdminActions.MegaBoss = function(admin)
	local zone = adminZone(admin)
	local base = Config.Bosses[zone.Boss]
	local info = {
		HP = base.HP * 25,
		Reward = base.Reward * 10,
		Damage = base.Damage,
		Speed = 6,
		Size = 26,
		Color = Color3.fromRGB(255, 80, 255),
	}
	createMonster(zone.Name, "Admin-Titan", ZoneCenters[zone.Name] + Vector3.new(0, 0, -60), "MegaBoss", info)
	RE.BigMessage:FireAllClients("ADMIN-TITAN in " .. zone.Name .. "! Alle zusammen angreifen!", admin.Name)
end

AdminActions.GivePet = function(admin, petName)
	local template = nil
	for _, p in ipairs(Config.AdminPets) do
		if p.Name == petName then
			template = p
		end
	end
	if not template then
		return
	end
	for _, p in ipairs(Players:GetPlayers()) do
		local pet = givePet(p, template)
		if pet then
			RE.HatchResult:FireClient(p, pet, 100, "Geschenk vom Admin")
			sendData(p)
		end
	end
	notifyAll("ADMIN hat ALLEN ein " .. petName .. " geschenkt!", Color3.fromRGB(255, 80, 255))
end

AdminActions.GiveSword = function(admin, swordName)
	if type(swordName) ~= "string" or not Config.GetSword(swordName) then
		return
	end
	for _, p in ipairs(Players:GetPlayers()) do
		if giveSword(p, swordName) then
			sendData(p)
		end
	end
	notifyAll("ADMIN hat ALLEN ein " .. swordName .. " geschenkt!", Color3.fromRGB(255, 80, 255))
end

AdminActions.GiveCrystals = function(admin, amount)
	amount = math.clamp(tonumber(amount) or 0, 0, 1e12)
	for _, p in ipairs(Players:GetPlayers()) do
		local data = PlayerData[p]
		if data then
			data.Crystals = data.Crystals + amount
			sendData(p)
		end
	end
	notifyAll("ADMIN hat allen " .. Config.FormatNumber(amount) .. " Kristalle geschenkt!", Color3.fromRGB(255, 80, 255))
end

AdminActions.TeleportAll = function(admin)
	local root = getRoot(admin)
	if not root then
		return
	end
	for i, p in ipairs(Players:GetPlayers()) do
		if p ~= admin then
			local angle = i * 0.8
			teleportTo(p, root.Position + Vector3.new(math.cos(angle) * 8, 0, math.sin(angle) * 8))
		end
	end
	notifyAll("ADMIN hat alle zu sich teleportiert!", Color3.fromRGB(255, 80, 255))
end

AdminActions.Message = function(admin, text)
	if type(text) ~= "string" then
		return
	end
	text = string.sub(text, 1, 120)
	if #text == 0 then
		return
	end
	-- Roblox-Regel: Text von Spielern MUSS gefiltert werden
	local ok, filtered = pcall(function()
		local result = TextService:FilterStringAsync(text, admin.UserId, Enum.TextFilterContext.PublicChat)
		return result:GetNonChatStringForBroadcastAsync()
	end)
	if ok and filtered then
		RE.BigMessage:FireAllClients(filtered, admin.Name)
	else
		notify(admin, "Nachricht konnte nicht gefiltert werden. Versuch es nochmal.", RED)
	end
end

local lastAdminAction = {}
RE.Admin.OnServerEvent:Connect(function(player, action, arg)
	if not isAdmin(player) then
		return
	end
	if type(action) ~= "string" or not AdminActions[action] then
		return
	end
	local now = os.clock()
	if lastAdminAction[player] and now - lastAdminAction[player] < 0.5 then
		return
	end
	lastAdminAction[player] = now
	AdminActions[action](player, arg)
end)

-- ============================================================
--  SPIELER BETRITT / VERLAESST DAS SPIEL
-- ============================================================
local function onCharacterAdded(player, char)
	local data = PlayerData[player]
	local hum = char:WaitForChild("Humanoid", 10)
	local root = char:WaitForChild("HumanoidRootPart", 10)
	if not hum or not root or not data then
		return
	end
	task.wait(0.3)
	-- Man spawnt immer in der sicheren Lobby (SpawnLocation dort)
	refreshPetVisuals(player)
	attachSword(player)
	applyFunStuff(player)
	sendData(player)
end

local function onPlayerAdded(player)
	local data = loadData(player)
	PlayerData[player] = data

	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	local crystals = Instance.new("NumberValue")
	crystals.Name = "Kristalle"
	crystals.Parent = ls
	local rebirths = Instance.new("IntValue")
	rebirths.Name = "Rebirths"
	rebirths.Parent = ls
	ls.Parent = player

	player.CharacterAdded:Connect(function(char)
		onCharacterAdded(player, char)
	end)
	if player.Character then
		task.spawn(onCharacterAdded, player, player.Character)
	end

	sendData(player)
	RE.AdminState:FireClient(player, AdminState)
	notify(player, "Willkommen bei " .. Config.GameName .. "! Klicke auf Kristalle und Monster!", Color3.new(1, 1, 1))
	if isAdmin(player) then
		notify(player, "Du bist ADMIN! Klicke links auf den ADMIN-Knopf.", Color3.fromRGB(255, 80, 255))
	end
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(onPlayerAdded, p)
end

-- Welt merken, in der der Spieler gerade ist
task.spawn(function()
	while true do
		task.wait(5)
		for _, p in ipairs(Players:GetPlayers()) do
			local data = PlayerData[p]
			local root = getRoot(p)
			if data and root then
				local z = zoneAt(root.Position)
				if z and data.Zones[z] then
					data.LastZone = z
				end
			end
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	local session = Trades[player]
	if session then
		endTrade(session, player.Name .. " hat das Spiel verlassen. Trade abgebrochen.")
	end
	leaveParty(player)
	PendingInvites[player] = nil
	PendingTrades[player] = nil
	saveData(player)

	if PetModels[player] then
		for _, part in pairs(PetModels[player]) do
			part:Destroy()
		end
	end
	PetModels[player] = nil
	PetTargets[player] = nil
	PlayerData[player] = nil
	lastAttack[player] = nil
	lastEgg[player] = nil
	lastAdminAction[player] = nil
	touchCooldown[player] = nil
	for _, hitBy in pairs(HitBy) do
		hitBy[player] = nil
	end
end)

task.spawn(function()
	while true do
		task.wait(120)
		for _, p in ipairs(Players:GetPlayers()) do
			task.spawn(saveData, p)
		end
	end
end)

game:BindToClose(function()
	for _, p in ipairs(Players:GetPlayers()) do
		saveData(p)
	end
	task.wait(2)
end)

print(Config.GameName .. " Server gestartet!")
