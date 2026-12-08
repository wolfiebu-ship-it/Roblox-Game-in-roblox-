-- ============================================================
--  PET EXPEDITION SIMULATOR - Server
--  (Script in ServerScriptService, Name: "GameServer")
--  Baut die Welt, speichert Daten, Kristalle, Eier, Pets,
--  Party, Trading, Rebirth und Riesenkristall-Event.
-- ============================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

-- ============================================================
--  REMOTES (Verbindung zwischen Server und Spieler)
-- ============================================================
local Remotes = Instance.new("Folder")
Remotes.Name = "Remotes"
Remotes.Parent = ReplicatedStorage

local RE = {}
local remoteNames = {
	-- Spieler -> Server
	"Mine", "BuyEgg", "EquipPet", "UnequipPet", "DeletePet", "EquipBest",
	"BuyPickaxe", "UnlockZone", "Teleport", "Rebirth",
	"PartyInvite", "PartyRespond", "PartyLeave", "PartyTeleport",
	"TradeRequest", "TradeRespond", "TradeSetOffer", "TradeAccept", "TradeCancel",
	-- Server -> Spieler
	"DataUpdate", "Notify", "HatchResult", "PartyInviteReceived", "PartyUpdate",
	"TradeRequestReceived", "TradeUpdate", "MineEffect",
}
for _, name in ipairs(remoteNames) do
	local e = Instance.new("RemoteEvent")
	e.Name = name
	e.Parent = Remotes
	RE[name] = e
end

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
	store = DataStoreService:GetDataStore("PetExpedition_v1")
end)

local PlayerData = {}   -- [player] = data
local Parties = {}      -- [partyId] = { Leader = player, Members = { player, ... } }
local PlayerParty = {}  -- [player] = partyId
local nextPartyId = 1

local function defaultData()
	return {
		Crystals = Config.StartCrystals,
		Total = 0,
		Rebirths = 0,
		Pets = {},        -- ["1"] = { Name, Rarity, Power }
		Equipped = {},    -- { "1", "5", ... }
		Pickaxe = Config.Pickaxes[1].Name,
		Zones = { Wald = true },
		NextPetId = 1,
		EggsHatched = 0,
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
		data = defaults
	else
		for key, value in pairs(defaults) do
			if data[key] == nil then
				data[key] = value
			end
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
	return mult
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

local function countPets(data)
	local n = 0
	for _ in pairs(data.Pets) do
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

local refreshPetVisuals -- wird weiter unten definiert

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
	RE.DataUpdate:FireClient(player, data, getMultiplier(player), getPetPower(player))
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

-- ============================================================
--  WELT BAUEN
-- ============================================================
local World = Instance.new("Folder")
World.Name = "World"
World.Parent = workspace

local CrystalFolder = Instance.new("Folder")
CrystalFolder.Name = "Crystals"
CrystalFolder.Parent = workspace

local PetFolder = Instance.new("Folder")
PetFolder.Name = "PetVisuals"
PetFolder.Parent = workspace

local ZoneCenters = {} -- [zoneName] = Vector3

local function makePart(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in pairs(props) do
		p[k] = v
	end
	return p
end

local function makeBillboard(parent, text, color, offsetY, sizeX)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.new(0, sizeX or 200, 0, 50)
	bb.StudsOffset = Vector3.new(0, offsetY or 3, 0)
	bb.AlwaysOnTop = false
	bb.MaxDistance = 120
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

local function buildTree(parent, pos, zone)
	local style = zone.Name
	if style == "Wueste" then
		-- Kaktus
		makePart({ Size = Vector3.new(2, 10, 2), Position = pos + Vector3.new(0, 5, 0), Color = zone.Decor, Material = Enum.Material.Grass, Parent = parent })
		makePart({ Size = Vector3.new(4, 1.5, 1.5), Position = pos + Vector3.new(1.5, 6, 0), Color = zone.Decor, Material = Enum.Material.Grass, Parent = parent })
		makePart({ Size = Vector3.new(1.5, 3, 1.5), Position = pos + Vector3.new(3, 7.5, 0), Color = zone.Decor, Material = Enum.Material.Grass, Parent = parent })
	elseif style == "Vulkan" then
		-- Lavasaeule
		makePart({ Size = Vector3.new(4, 12, 4), Position = pos + Vector3.new(0, 6, 0), Color = Color3.fromRGB(40, 30, 30), Material = Enum.Material.Basalt, Parent = parent })
		makePart({ Size = Vector3.new(4.2, 1, 4.2), Position = pos + Vector3.new(0, 12, 0), Color = zone.Decor, Material = Enum.Material.Neon, Parent = parent })
	else
		-- Baum (im Eis: verschneit)
		makePart({ Size = Vector3.new(2, 10, 2), Position = pos + Vector3.new(0, 5, 0), Color = Color3.fromRGB(110, 75, 40), Material = Enum.Material.Wood, Parent = parent })
		makePart({ Shape = Enum.PartType.Ball, Size = Vector3.new(9, 9, 9), Position = pos + Vector3.new(0, 12, 0), Color = zone.Decor, Material = Enum.Material.Grass, Parent = parent })
	end
end

local function buildEggStand(parent, center, zone)
	local egg = Config.Eggs[zone.Egg]
	local standPos = center + Vector3.new(0, 0, -30)

	makePart({ Name = "EggStand", Size = Vector3.new(14, 2, 14), Position = standPos + Vector3.new(0, 1, 0), Color = Color3.fromRGB(80, 60, 120), Material = Enum.Material.SmoothPlastic, Parent = parent })

	local eggPart = makePart({
		Name = zone.Egg,
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(6, 6, 6),
		Position = standPos + Vector3.new(0, 6, 0),
		Color = egg.Color,
		Material = Enum.Material.SmoothPlastic,
		Parent = parent,
	})
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Scale = Vector3.new(1, 1.3, 1)
	mesh.Parent = eggPart

	makeBillboard(eggPart, zone.Egg .. "\n" .. Config.FormatNumber(egg.Price) .. " Kristalle", Color3.new(1, 1, 1), 6, 220)

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Ei kaufen"
	prompt.ObjectText = zone.Egg .. " (" .. Config.FormatNumber(egg.Price) .. ")"
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 14
	prompt.RequiresLineOfSight = false
	prompt.Parent = eggPart
	prompt:SetAttribute("EggName", zone.Egg)

	-- Ei dreht sich langsam
	task.spawn(function()
		local base = eggPart.CFrame
		local t = 0
		while eggPart.Parent do
			t = t + task.wait(0.05)
			eggPart.CFrame = base * CFrame.new(0, math.sin(t * 2) * 0.5, 0) * CFrame.Angles(0, t, 0)
		end
	end)

	return prompt
end

local EggPrompts = {}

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

	-- Unsichtbare Waende, damit niemand runterfaellt
	local h = 40
	local walls = {
		{ Vector3.new(size, h, 2), Vector3.new(0, h / 2, size / 2) },
		{ Vector3.new(size, h, 2), Vector3.new(0, h / 2, -size / 2) },
		{ Vector3.new(2, h, size), Vector3.new(size / 2, h / 2, 0) },
		{ Vector3.new(2, h, size), Vector3.new(-size / 2, h / 2, 0) },
	}
	for _, w in ipairs(walls) do
		makePart({ Name = "Wall", Size = w[1], Position = center + w[2], Transparency = 1, Parent = folder })
	end
	-- Sichtbarer Rand
	for _, w in ipairs(walls) do
		makePart({ Name = "Border", Size = Vector3.new(w[1].X, 2, w[1].Z), Position = center + Vector3.new(w[2].X, 1, w[2].Z), Color = zone.Decor, Material = Enum.Material.Neon, Parent = folder })
	end

	-- Spawnpunkt
	local spawn
	if index == 1 then
		spawn = Instance.new("SpawnLocation")
		spawn.Name = "Spawn"
		spawn.Anchored = true
		spawn.Size = Vector3.new(12, 1, 12)
		spawn.Position = center + Vector3.new(0, 0.5, 20)
		spawn.Color = Color3.fromRGB(255, 255, 255)
		spawn.Material = Enum.Material.Neon
		spawn.Duration = 0
		spawn.Parent = folder
	else
		spawn = makePart({ Name = "TeleportPad", Size = Vector3.new(12, 1, 12), Position = center + Vector3.new(0, 0.5, 20), Color = zone.Decor, Material = Enum.Material.Neon, Parent = folder })
	end

	-- Schild mit Weltname
	local sign = makePart({ Name = "Sign", Size = Vector3.new(16, 6, 1), Position = center + Vector3.new(0, 10, 40), Color = Color3.fromRGB(40, 40, 60), Parent = folder })
	makeBillboard(sign, "Welt: " .. zone.Name, Color3.fromRGB(255, 255, 255), 0, 300)

	-- Deko
	local rng = Random.new(index * 1000)
	for _ = 1, 22 do
		local x = rng:NextNumber(-size / 2 + 8, size / 2 - 8)
		local z = rng:NextNumber(-size / 2 + 8, size / 2 - 8)
		if math.abs(x) > 25 or math.abs(z) > 50 then
			buildTree(folder, center + Vector3.new(x, 0, z), zone)
		end
	end

	-- Eier-Stand
	local prompt = buildEggStand(folder, center, zone)
	EggPrompts[prompt] = zone.Egg
end

for index, zone in ipairs(Config.Zones) do
	buildZone(zone, index)
end

-- Beleuchtung etwas schoener
local Lighting = game:GetService("Lighting")
Lighting.ClockTime = 14
Lighting.Brightness = 2
Lighting.OutdoorAmbient = Color3.fromRGB(140, 140, 160)

-- ============================================================
--  KRISTALLE
-- ============================================================
local CrystalHitBy = {} -- [crystalPart] = { [player] = true }

local function updateCrystalBar(crystal)
	local bb = crystal:FindFirstChild("HPBar")
	if not bb then
		return
	end
	local hp = crystal:GetAttribute("HP")
	local maxHp = crystal:GetAttribute("MaxHP")
	local fill = bb.Back.Fill
	fill.Size = UDim2.new(math.clamp(hp / maxHp, 0, 1), 0, 1, 0)
	bb.Back.Text.Text = Config.FormatNumber(hp) .. " / " .. Config.FormatNumber(maxHp)
end

local function createCrystal(zoneName, crystalType, position, isGiant)
	local info = Config.Crystals[crystalType]
	local zone = Config.GetZone(zoneName)
	local size = info.Size
	local hp = info.HP
	local reward = info.Reward
	local color = info.Color
	if isGiant then
		size = 14
		reward = zone.GiantReward
		hp = reward * 3
		color = Color3.fromRGB(255, 255, 255)
	end

	local crystal = makePart({
		Name = isGiant and "Riesenkristall" or crystalType,
		Size = Vector3.new(size * 0.7, size * 1.3, size * 0.7),
		CFrame = CFrame.new(position + Vector3.new(0, size * 0.6, 0)) * CFrame.Angles(math.rad(10), math.rad(math.random(0, 360)), math.rad(8)),
		Color = color,
		Material = isGiant and Enum.Material.Glass or Enum.Material.Neon,
		Transparency = isGiant and 0.2 or 0,
		Parent = CrystalFolder,
	})
	crystal:SetAttribute("IsCrystal", true)
	crystal:SetAttribute("Zone", zoneName)
	crystal:SetAttribute("Type", crystalType)
	crystal:SetAttribute("HP", hp)
	crystal:SetAttribute("MaxHP", hp)
	crystal:SetAttribute("Reward", reward)
	crystal:SetAttribute("Giant", isGiant == true)

	if isGiant then
		local light = Instance.new("PointLight")
		light.Range = 30
		light.Brightness = 3
		light.Color = Color3.fromRGB(200, 240, 255)
		light.Parent = crystal
		local sparkles = Instance.new("Sparkles")
		sparkles.Parent = crystal
	end

	-- Lebensbalken
	local bb = Instance.new("BillboardGui")
	bb.Name = "HPBar"
	bb.Size = UDim2.new(0, isGiant and 260 or 110, 0, isGiant and 40 or 22)
	bb.StudsOffset = Vector3.new(0, size * 0.9 + 1, 0)
	bb.MaxDistance = isGiant and 250 or 70
	bb.Parent = crystal

	local back = Instance.new("Frame")
	back.Name = "Back"
	back.Size = UDim2.new(1, 0, 1, 0)
	back.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	back.Parent = bb
	Instance.new("UICorner", back).CornerRadius = UDim.new(0, 6)

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.new(1, 0, 1, 0)
	fill.BackgroundColor3 = isGiant and Color3.fromRGB(120, 220, 255) or Color3.fromRGB(90, 230, 120)
	fill.Parent = back
	Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 6)

	local txt = Instance.new("TextLabel")
	txt.Name = "Text"
	txt.Size = UDim2.new(1, 0, 1, 0)
	txt.BackgroundTransparency = 1
	txt.TextColor3 = Color3.new(1, 1, 1)
	txt.TextStrokeTransparency = 0
	txt.Font = Enum.Font.FredokaOne
	txt.TextScaled = true
	txt.ZIndex = 2
	txt.Parent = back

	if isGiant then
		makeBillboard(crystal, "RIESENKRISTALL", Color3.fromRGB(150, 230, 255), size * 0.9 + 4, 300)
	end

	updateCrystalBar(crystal)
	CrystalHitBy[crystal] = {}
	return crystal
end

local function randomZonePosition(zoneName)
	local center = ZoneCenters[zoneName]
	local half = Config.ZoneSize / 2 - 12
	for _ = 1, 20 do
		local x = math.random(-half, half)
		local z = math.random(-half, half)
		-- nicht auf dem Spawn / Eier-Stand
		if not (math.abs(x) < 15 and z > -40 and z < 30) then
			return center + Vector3.new(x, 0, z)
		end
	end
	return center + Vector3.new(half, 0, half)
end

local function spawnRandomCrystal(zone)
	local types = zone.Crystals
	-- seltener Kristall-Typ kommt seltener
	local crystalType = (math.random() < 0.7) and types[1] or types[2]
	createCrystal(zone.Name, crystalType, randomZonePosition(zone.Name), false)
end

for _, zone in ipairs(Config.Zones) do
	for _ = 1, Config.CrystalsPerZone do
		spawnRandomCrystal(zone)
	end
end

local function breakCrystal(crystal)
	local hitBy = CrystalHitBy[crystal] or {}
	CrystalHitBy[crystal] = nil
	local reward = crystal:GetAttribute("Reward")
	local zoneName = crystal:GetAttribute("Zone")
	local isGiant = crystal:GetAttribute("Giant")

	for player in pairs(hitBy) do
		if player.Parent == Players and PlayerData[player] then
			local gained = addCrystals(player, reward)
			RE.MineEffect:FireClient(player, crystal.Position, gained, isGiant)
			if isGiant then
				notify(player, "Riesenkristall zerstoert! +" .. Config.FormatNumber(gained) .. " Kristalle", Color3.fromRGB(150, 230, 255))
			end
			sendData(player)
		end
	end

	crystal:Destroy()

	if not isGiant then
		task.delay(3, function()
			local zone = Config.GetZone(zoneName)
			if zone then
				spawnRandomCrystal(zone)
			end
		end)
	end
end

local function damageCrystal(crystal, amount, player)
	if not crystal.Parent or not crystal:GetAttribute("IsCrystal") then
		return
	end
	local hp = crystal:GetAttribute("HP")
	if hp <= 0 then
		return
	end
	CrystalHitBy[crystal] = CrystalHitBy[crystal] or {}
	CrystalHitBy[crystal][player] = true
	hp = hp - amount
	crystal:SetAttribute("HP", math.max(hp, 0))
	updateCrystalBar(crystal)
	if hp <= 0 then
		breakCrystal(crystal)
	end
end

-- Spieler klickt auf Kristall
local lastMine = {}
RE.Mine.OnServerEvent:Connect(function(player, crystal)
	local data = PlayerData[player]
	if not data or typeof(crystal) ~= "Instance" or not crystal:IsDescendantOf(CrystalFolder) then
		return
	end
	local now = os.clock()
	if lastMine[player] and now - lastMine[player] < Config.MineCooldown then
		return
	end
	lastMine[player] = now

	local zoneName = crystal:GetAttribute("Zone")
	if not data.Zones[zoneName] then
		return
	end
	local root = getRoot(player)
	if not root or (root.Position - crystal.Position).Magnitude > Config.MineRange + crystal.Size.Y then
		return
	end
	local pick = Config.GetPickaxe(data.Pickaxe)
	damageCrystal(crystal, pick.Power, player)
end)

-- ============================================================
--  RIESENKRISTALL-EVENT
-- ============================================================
task.spawn(function()
	while true do
		task.wait(Config.GiantInterval)
		local existing = false
		for _, c in ipairs(CrystalFolder:GetChildren()) do
			if c:GetAttribute("Giant") then
				existing = true
			end
		end
		if not existing and #Players:GetPlayers() > 0 then
			-- Welt auswaehlen, die mindestens ein Spieler offen hat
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
				local pos = ZoneCenters[zone.Name] + Vector3.new(math.random(-50, 50), 0, math.random(-80, -50))
				local giant = createCrystal(zone.Name, zone.Crystals[2], pos, true)
				notifyAll("Ein RIESENKRISTALL ist in der Welt " .. zone.Name .. " erschienen! Holt eure Party!", Color3.fromRGB(150, 230, 255))
				task.delay(Config.GiantLifetime, function()
					if giant.Parent then
						CrystalHitBy[giant] = nil
						giant:Destroy()
						notifyAll("Der Riesenkristall ist verschwunden...", Color3.fromRGB(200, 200, 200))
					end
				end)
			end
		end
	end
end)

-- ============================================================
--  PETS (anzeigen + automatisch abbauen)
-- ============================================================
local PetModels = {}   -- [player] = { [petId] = part }
local PetTargets = {}  -- [player] = crystal oder nil

local function createPetModel(player, pet, id)
	local rarityColor = Config.Rarities[pet.Rarity].Color
	local body = makePart({
		Name = "Pet_" .. id,
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(2.2, 2.2, 2.2),
		Color = rarityColor,
		Material = (pet.Rarity == "Legendaer" or pet.Rarity == "Mythisch") and Enum.Material.Neon or Enum.Material.SmoothPlastic,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		Parent = PetFolder,
	})
	local root = getRoot(player)
	if root then
		body.CFrame = root.CFrame
	end

	-- Augen + Ohren (bewegen sich mit dem Koerper)
	local function attach(size, offset, color, shape)
		local p = Instance.new("Part")
		p.Size = size
		p.Color = color
		p.Shape = shape or Enum.PartType.Ball
		p.Material = Enum.Material.SmoothPlastic
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		p.Anchored = false
		p.CFrame = body.CFrame * offset
		p.Parent = body
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = body
		weld.Part1 = p
		weld.Parent = p
	end
	attach(Vector3.new(0.45, 0.45, 0.45), CFrame.new(-0.45, 0.3, -0.95), Color3.new(0, 0, 0))
	attach(Vector3.new(0.45, 0.45, 0.45), CFrame.new(0.45, 0.3, -0.95), Color3.new(0, 0, 0))
	attach(Vector3.new(0.6, 0.9, 0.3), CFrame.new(-0.6, 1.1, 0), rarityColor, Enum.PartType.Block)
	attach(Vector3.new(0.6, 0.9, 0.3), CFrame.new(0.6, 1.1, 0), rarityColor, Enum.PartType.Block)

	makeBillboard(body, pet.Name, rarityColor, 2.2, 120).Size = UDim2.new(0, 120, 0, 24)
	return body
end

refreshPetVisuals = function(player)
	local data = PlayerData[player]
	PetModels[player] = PetModels[player] or {}
	local models = PetModels[player]
	-- alte entfernen
	for id, part in pairs(models) do
		if not data or not isEquipped(data, id) then
			part:Destroy()
			models[id] = nil
		end
	end
	if not data then
		return
	end
	-- neue erstellen
	for _, id in ipairs(data.Equipped) do
		if not models[id] and data.Pets[id] then
			models[id] = createPetModel(player, data.Pets[id], id)
		end
	end
end

-- Pets bewegen (jedes Frame weich hinterher)
RunService.Heartbeat:Connect(function(dt)
	local t = os.clock()
	for player, models in pairs(PetModels) do
		local root = getRoot(player)
		local data = PlayerData[player]
		if root and data then
			local target = PetTargets[player]
			if target and not target.Parent then
				target = nil
				PetTargets[player] = nil
			end
			local count = #data.Equipped
			for i, id in ipairs(data.Equipped) do
				local part = models[id]
				if part then
					local goal
					if target then
						local angle = (i / count) * math.pi * 2 + t * 2
						local radius = target.Size.X / 2 + 2.5
						local pos = target.Position + Vector3.new(math.cos(angle) * radius, -target.Size.Y / 2 + 1.5 + math.abs(math.sin(t * 10 + i)) * 1.2, math.sin(angle) * radius)
						goal = CFrame.lookAt(pos, target.Position)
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

-- Pets bauen automatisch Kristalle ab
task.spawn(function()
	while true do
		task.wait(Config.PetMineInterval)
		for _, player in ipairs(Players:GetPlayers()) do
			local data = PlayerData[player]
			local root = getRoot(player)
			if data and root and #data.Equipped > 0 then
				local target = PetTargets[player]
				if target and (not target.Parent or (target.Position - root.Position).Magnitude > Config.PetMineRange) then
					target = nil
				end
				if not target then
					local best, bestDist = nil, Config.PetMineRange
					for _, c in ipairs(CrystalFolder:GetChildren()) do
						if data.Zones[c:GetAttribute("Zone")] then
							local d = (c.Position - root.Position).Magnitude
							if d < bestDist then
								best, bestDist = c, d
							end
						end
					end
					target = best
				end
				PetTargets[player] = target
				if target then
					damageCrystal(target, getPetPower(player), player)
				end
			end
		end
	end
end)

-- ============================================================
--  EIER KAUFEN
-- ============================================================
local function rollPet(eggName)
	local egg = Config.Eggs[eggName]
	local roll = math.random() * 100
	local sum = 0
	for _, pet in ipairs(egg.Pets) do
		sum = sum + pet.Chance
		if roll <= sum then
			return pet
		end
	end
	return egg.Pets[1]
end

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
		notify(player, "Du musst zuerst die Welt " .. egg.Zone .. " freischalten!", Color3.fromRGB(255, 100, 100))
		return
	end
	if countPets(data) >= Config.MaxPets then
		notify(player, "Dein Inventar ist voll! Loesche ein paar Pets.", Color3.fromRGB(255, 100, 100))
		return
	end
	if data.Crystals < egg.Price then
		notify(player, "Nicht genug Kristalle! Du brauchst " .. Config.FormatNumber(egg.Price) .. ".", Color3.fromRGB(255, 100, 100))
		return
	end

	data.Crystals = data.Crystals - egg.Price
	local template = rollPet(eggName)
	local id = tostring(data.NextPetId)
	data.NextPetId = data.NextPetId + 1
	data.Pets[id] = { Name = template.Name, Rarity = template.Rarity, Power = template.Power }
	data.EggsHatched = data.EggsHatched + 1

	if #data.Equipped < Config.MaxEquippedPets then
		table.insert(data.Equipped, id)
		refreshPetVisuals(player)
	end

	RE.HatchResult:FireClient(player, data.Pets[id], template.Chance)
	if template.Rarity == "Legendaer" or template.Rarity == "Mythisch" then
		notifyAll(player.Name .. " hat ein " .. template.Rarity .. " " .. template.Name .. " geschluepft!", Config.Rarities[template.Rarity].Color)
	end
	sendData(player)
end

RE.BuyEgg.OnServerEvent:Connect(function(player, eggName)
	if type(eggName) == "string" then
		buyEgg(player, eggName)
	end
end)

for prompt, eggName in pairs(EggPrompts) do
	prompt.Triggered:Connect(function(player)
		buyEgg(player, eggName)
	end)
end

-- ============================================================
--  PETS VERWALTEN
-- ============================================================
RE.EquipPet.OnServerEvent:Connect(function(player, id)
	local data = PlayerData[player]
	if not data or type(id) ~= "string" or not data.Pets[id] then
		return
	end
	if isEquipped(data, id) then
		return
	end
	if #data.Equipped >= Config.MaxEquippedPets then
		notify(player, "Du kannst nur " .. Config.MaxEquippedPets .. " Pets gleichzeitig ausruesten.", Color3.fromRGB(255, 100, 100))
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

local Trades = {} -- [player] = session (weiter unten)

local function isInTradeOffer(player, id)
	local s = Trades[player]
	if not s then
		return false
	end
	for _, offered in ipairs(s.Offer[player]) do
		if offered == id then
			return true
		end
	end
	return false
end

RE.DeletePet.OnServerEvent:Connect(function(player, id)
	local data = PlayerData[player]
	if not data or type(id) ~= "string" or not data.Pets[id] then
		return
	end
	if isInTradeOffer(player, id) then
		notify(player, "Dieses Pet ist gerade im Trade.", Color3.fromRGB(255, 100, 100))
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

-- ============================================================
--  SPITZHACKEN, WELTEN, TELEPORT, REBIRTH
-- ============================================================
RE.BuyPickaxe.OnServerEvent:Connect(function(player, name)
	local data = PlayerData[player]
	if not data or type(name) ~= "string" then
		return
	end
	local pick, index = nil, nil
	for i, p in ipairs(Config.Pickaxes) do
		if p.Name == name then
			pick, index = p, i
		end
	end
	if not pick then
		return
	end
	local _, currentIndex = Config.GetPickaxe(data.Pickaxe)
	if index <= currentIndex then
		notify(player, "Du hast schon eine bessere Spitzhacke.", Color3.fromRGB(255, 200, 100))
		return
	end
	if data.Crystals < pick.Price then
		notify(player, "Nicht genug Kristalle!", Color3.fromRGB(255, 100, 100))
		return
	end
	data.Crystals = data.Crystals - pick.Price
	data.Pickaxe = pick.Name
	notify(player, "Neue Spitzhacke: " .. pick.Name .. "!", Color3.fromRGB(100, 255, 150))
	sendData(player)
end)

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
		notify(player, "Schalte zuerst " .. previous.Name .. " frei!", Color3.fromRGB(255, 100, 100))
		return
	end
	if data.Crystals < zone.Price then
		notify(player, "Nicht genug Kristalle!", Color3.fromRGB(255, 100, 100))
		return
	end
	data.Crystals = data.Crystals - zone.Price
	data.Zones[zoneName] = true
	notify(player, "Neue Welt freigeschaltet: " .. zoneName .. "!", Color3.fromRGB(100, 255, 150))
	teleportTo(player, ZoneCenters[zoneName] + Vector3.new(0, 0, 20))
	sendData(player)
end)

RE.Teleport.OnServerEvent:Connect(function(player, zoneName)
	local data = PlayerData[player]
	if not data or type(zoneName) ~= "string" or not data.Zones[zoneName] or not ZoneCenters[zoneName] then
		return
	end
	teleportTo(player, ZoneCenters[zoneName] + Vector3.new(0, 0, 20))
end)

RE.Rebirth.OnServerEvent:Connect(function(player)
	local data = PlayerData[player]
	if not data then
		return
	end
	local cost = Config.GetRebirthCost(data.Rebirths)
	if data.Crystals < cost then
		notify(player, "Du brauchst " .. Config.FormatNumber(cost) .. " Kristalle fuer einen Rebirth.", Color3.fromRGB(255, 100, 100))
		return
	end
	data.Rebirths = data.Rebirths + 1
	data.Crystals = 0
	data.Zones = { Wald = true }
	data.Pickaxe = Config.Pickaxes[1].Name
	notify(player, "REBIRTH! Du bekommst jetzt fuer immer x" .. (1 + data.Rebirths * Config.RebirthBonus) .. " Kristalle!", Color3.fromRGB(255, 200, 40))
	notifyAll(player.Name .. " hat Rebirth " .. data.Rebirths .. " erreicht!", Color3.fromRGB(255, 200, 40))
	teleportTo(player, ZoneCenters.Wald + Vector3.new(0, 0, 20))
	sendData(player)
end)

-- ============================================================
--  PARTY
-- ============================================================
local PendingInvites = {} -- [target] = { [inviter] = true }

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
	if party then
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
				notify(m, "Die Party wurde aufgeloest.", Color3.fromRGB(200, 200, 200))
				sendData(m)
			end
			Parties[id] = nil
		else
			if party.Leader == player then
				party.Leader = party.Members[1]
			end
			for _, m in ipairs(party.Members) do
				notify(m, player.Name .. " hat die Party verlassen.", Color3.fromRGB(200, 200, 200))
			end
			sendPartyUpdate(id)
		end
	end
end

RE.PartyInvite.OnServerEvent:Connect(function(player, target)
	if typeof(target) ~= "Instance" or not target:IsA("Player") or target == player or target.Parent ~= Players then
		return
	end
	if PlayerParty[target] then
		notify(player, target.Name .. " ist schon in einer Party.", Color3.fromRGB(255, 100, 100))
		return
	end
	if partySize(player) >= Config.MaxPartySize then
		notify(player, "Deine Party ist voll.", Color3.fromRGB(255, 100, 100))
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
			notify(inviter, player.Name .. " hat die Einladung abgelehnt.", Color3.fromRGB(200, 200, 200))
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
		notify(player, "Die Party ist leider voll.", Color3.fromRGB(255, 100, 100))
		return
	end
	table.insert(party.Members, player)
	PlayerParty[player] = id
	for _, m in ipairs(party.Members) do
		notify(m, player.Name .. " ist der Party beigetreten! (+" .. math.floor(Config.PartyBonus * 100) .. "% Kristalle)", Color3.fromRGB(100, 255, 150))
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
	if targetRoot then
		-- nur in Welten, die man selbst offen hat
		local data = PlayerData[player]
		for zoneName, center in pairs(ZoneCenters) do
			local diff = targetRoot.Position - center
			if math.abs(diff.X) < Config.ZoneSize / 2 and math.abs(diff.Z) < Config.ZoneSize / 2 then
				if not data.Zones[zoneName] then
					notify(player, "Du hast die Welt " .. zoneName .. " noch nicht freigeschaltet.", Color3.fromRGB(255, 100, 100))
					return
				end
			end
		end
		teleportTo(player, targetRoot.Position + Vector3.new(3, 0, 3))
	end
end)

-- ============================================================
--  TRADING
-- ============================================================
local PendingTrades = {} -- [target] = { [requester] = true }

local function petListForClient(data, ids)
	local list = {}
	for _, id in ipairs(ids) do
		local pet = data.Pets[id]
		if pet then
			table.insert(list, { Id = id, Name = pet.Name, Rarity = pet.Rarity, Power = pet.Power })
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
			MyOffer = petListForClient(PlayerData[p], session.Offer[p]),
			TheirOffer = petListForClient(PlayerData[other], session.Offer[other]),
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
				notify(p, message, Color3.fromRGB(200, 200, 200))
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
	-- alles pruefen
	for _, side in ipairs({ { A, dA }, { B, dB } }) do
		for _, id in ipairs(session.Offer[side[1]]) do
			if not side[2].Pets[id] then
				endTrade(session, "Trade abgebrochen (Pet fehlt).")
				return
			end
		end
	end
	if countPets(dA) - #session.Offer[A] + #session.Offer[B] > Config.MaxPets
		or countPets(dB) - #session.Offer[B] + #session.Offer[A] > Config.MaxPets then
		endTrade(session, "Trade abgebrochen: Ein Inventar ist zu voll.")
		return
	end

	local function movePets(fromData, toData, ids)
		local moved = {}
		for _, id in ipairs(ids) do
			table.insert(moved, fromData.Pets[id])
			fromData.Pets[id] = nil
			local eq, index = isEquipped(fromData, id)
			if eq then
				table.remove(fromData.Equipped, index)
			end
		end
		return moved
	end

	local fromA = movePets(dA, dB, session.Offer[A])
	local fromB = movePets(dB, dA, session.Offer[B])

	local function givePets(data, pets)
		for _, pet in ipairs(pets) do
			local id = tostring(data.NextPetId)
			data.NextPetId = data.NextPetId + 1
			data.Pets[id] = pet
		end
	end
	givePets(dB, fromA)
	givePets(dA, fromB)

	endTrade(session, nil)
	notify(A, "Trade mit " .. B.Name .. " erfolgreich!", Color3.fromRGB(100, 255, 150))
	notify(B, "Trade mit " .. A.Name .. " erfolgreich!", Color3.fromRGB(100, 255, 150))
	refreshPetVisuals(A)
	refreshPetVisuals(B)
	sendData(A)
	sendData(B)
	task.spawn(saveData, A)
	task.spawn(saveData, B)
end

RE.TradeRequest.OnServerEvent:Connect(function(player, target)
	if typeof(target) ~= "Instance" or not target:IsA("Player") or target == player or target.Parent ~= Players then
		return
	end
	if Trades[player] or Trades[target] then
		notify(player, "Einer von euch ist schon in einem Trade.", Color3.fromRGB(255, 100, 100))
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
			notify(requester, player.Name .. " hat den Trade abgelehnt.", Color3.fromRGB(200, 200, 200))
		end
		return
	end
	if requester.Parent ~= Players or Trades[player] or Trades[requester] then
		notify(player, "Trade nicht moeglich.", Color3.fromRGB(255, 100, 100))
		return
	end
	local session = {
		A = requester,
		B = player,
		Offer = { [requester] = {}, [player] = {} },
		Accepted = {},
	}
	Trades[requester] = session
	Trades[player] = session
	sendTradeUpdate(session)
end)

RE.TradeSetOffer.OnServerEvent:Connect(function(player, ids)
	local session = Trades[player]
	local data = PlayerData[player]
	if not session or not data or type(ids) ~= "table" then
		return
	end
	local clean, seen = {}, {}
	for _, id in ipairs(ids) do
		if type(id) == "string" and data.Pets[id] and not seen[id] and #clean < Config.MaxTradePets then
			seen[id] = true
			table.insert(clean, id)
		end
	end
	session.Offer[player] = clean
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
--  SPIELER BETRITT / VERLAESST DAS SPIEL
-- ============================================================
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

	player.CharacterAdded:Connect(function()
		task.wait(0.5)
		refreshPetVisuals(player)
		sendData(player)
	end)
	if player.Character then
		refreshPetVisuals(player)
	end

	sendData(player)
	notify(player, "Willkommen bei " .. Config.GameName .. "! Klicke auf Kristalle zum Abbauen.", Color3.fromRGB(255, 255, 255))
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(onPlayerAdded, p)
end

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
	lastMine[player] = nil
	lastEgg[player] = nil
	for crystal, hitBy in pairs(CrystalHitBy) do
		hitBy[player] = nil
	end
end)

-- Automatisch alle 2 Minuten speichern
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
