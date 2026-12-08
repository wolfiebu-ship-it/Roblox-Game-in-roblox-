-- ============================================================
--  PET EXPEDITION SIMULATOR - INSTALLER
--  Alles kopieren -> in Roblox Studio unten in die COMMAND BAR
--  einfuegen -> Enter druecken. Fertig!
--  (Diese Datei wird automatisch aus dem Ordner src/ erzeugt.)
-- ============================================================
local RS = game:GetService("ReplicatedStorage")
local SSS = game:GetService("ServerScriptService")
local SPS = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
local function make(className, name, parent, source)
	local old = parent:FindFirstChild(name)
	if old then old:Destroy() end
	local s = Instance.new(className)
	s.Name = name
	s.Source = source
	s.Parent = parent
end
make("ModuleScript", "Config", RS, [======[
-- ============================================================
--  PET EXPEDITION SIMULATOR - Config
--  (ModuleScript in ReplicatedStorage, Name: "Config")
--  Hier kannst du ganz einfach Zahlen, Pets, Welten usw. aendern!
-- ============================================================

local Config = {}

Config.GameName = "Pet Expedition Simulator"

-- ============================================================
--  ADMINS
--  Trage hier deine Roblox-UserId ein (steht in der Adresszeile
--  deines Roblox-Profils, z.B. roblox.com/users/123456789/profile).
--  Der Besitzer des Spiels ist automatisch Admin.
--  In Roblox Studio (beim Testen) ist jeder Admin.
-- ============================================================
Config.Admins = {
	-- 123456789,
}

Config.AdminAbuseDuration = 600   -- Admin Abuse dauert 10 Minuten
Config.AdminAbuseBoost = 3        -- waehrend Admin Abuse: x3 Kristalle fuer alle

-- Start-Werte fuer neue Spieler
Config.StartCrystals = 0

-- Kampf / Abbauen
Config.HitRange = 22           -- wie nah man am Ziel sein muss (Studs)
Config.HitCooldown = 0.3       -- Sekunden zwischen zwei Schlaegen
Config.PetHitInterval = 1      -- Pets greifen jede Sekunde an
Config.PetRange = 40           -- Pets suchen Ziele in diesem Umkreis
Config.SafeZoneRadius = 28     -- rund um den Spawn greifen Monster nicht an

-- Pets / Schwerter
Config.MaxEquippedPets = 4
Config.MaxPets = 80
Config.MaxSwords = 50
Config.MaxTradeItems = 8       -- maximal so viele Sachen pro Seite im Trade

-- Party
Config.MaxPartySize = 4
Config.PartyBonus = 0.20       -- +20% Kristalle in einer Party

-- Rebirth
Config.RebirthBaseCost = 25000
Config.RebirthBonus = 0.5      -- jeder Rebirth: +50% Kristalle fuer immer

function Config.GetRebirthCost(rebirths)
	return Config.RebirthBaseCost * (rebirths + 1) * (rebirths + 1)
end

-- Events
Config.GiantInterval = 90      -- alle X Sekunden ein Riesenkristall
Config.GiantLifetime = 120
Config.BossRespawn = 60        -- Boss kommt X Sekunden nach dem Sieg wieder
Config.ChestsPerZone = 2
Config.ChestRespawn = 40
Config.ChestLuck = 2           -- Truhen haben bessere Chancen als Eier

-- Seltenheiten
Config.Rarities = {
	Normal    = { Color = Color3.fromRGB(200, 200, 200), Order = 1 },
	Selten    = { Color = Color3.fromRGB(80, 170, 255),  Order = 2 },
	Episch    = { Color = Color3.fromRGB(180, 90, 255),  Order = 3 },
	Legendaer = { Color = Color3.fromRGB(255, 200, 40),  Order = 4 },
	Mythisch  = { Color = Color3.fromRGB(255, 60, 120),  Order = 5 },
	Admin     = { Color = Color3.fromRGB(255, 80, 255),  Order = 6 },
}

-- ============================================================
--  SCHWERTER (Schaden gegen Monster UND Kristalle)
--  Price = im Shop kaufbar. Ohne Price: nur als Beute von Monstern!
-- ============================================================
Config.Swords = {
	{ Name = "Holzschwert",    Damage = 1,     Rarity = "Normal",    Price = 0,     Color = Color3.fromRGB(150, 100, 50) },
	{ Name = "Steinschwert",   Damage = 3,     Rarity = "Normal",    Price = 150,   Color = Color3.fromRGB(140, 140, 140) },
	{ Name = "Eisenschwert",   Damage = 10,    Rarity = "Normal",    Price = 1500,  Color = Color3.fromRGB(210, 210, 220) },
	{ Name = "Goldschwert",    Damage = 35,    Rarity = "Selten",    Price = 12000, Color = Color3.fromRGB(255, 210, 50) },
	{ Name = "Diamantschwert", Damage = 120,   Rarity = "Episch",    Price = 90000, Color = Color3.fromRGB(100, 240, 255) },
	{ Name = "Kaktusklinge",   Damage = 20,    Rarity = "Selten",    Color = Color3.fromRGB(60, 170, 60) },
	{ Name = "Eiszapfen",      Damage = 220,   Rarity = "Episch",    Color = Color3.fromRGB(170, 230, 255) },
	{ Name = "Lavaklinge",     Damage = 900,   Rarity = "Legendaer", Color = Color3.fromRGB(255, 100, 20) },
	{ Name = "Drachenklinge",  Damage = 4000,  Rarity = "Mythisch",  Color = Color3.fromRGB(255, 40, 110) },
	{ Name = "Admin-Klinge",   Damage = 20000, Rarity = "Admin",     Color = Color3.fromRGB(255, 80, 255) },
}

function Config.GetSword(name)
	for index, s in ipairs(Config.Swords) do
		if s.Name == name then
			return s, index
		end
	end
	return nil, nil
end

-- ============================================================
--  KRISTALLE
-- ============================================================
Config.Crystals = {
	Moosstein     = { HP = 5,     Reward = 2,    Color = Color3.fromRGB(90, 200, 90),   Size = 3 },
	Waldkristall  = { HP = 15,    Reward = 6,    Color = Color3.fromRGB(40, 255, 120),  Size = 4 },
	Sandstein     = { HP = 60,    Reward = 25,   Color = Color3.fromRGB(230, 190, 100), Size = 3.5 },
	Bernstein     = { HP = 150,   Reward = 60,   Color = Color3.fromRGB(255, 150, 30),  Size = 4.5 },
	Eiskristall   = { HP = 500,   Reward = 200,  Color = Color3.fromRGB(150, 230, 255), Size = 4 },
	Saphir        = { HP = 1200,  Reward = 480,  Color = Color3.fromRGB(40, 90, 255),   Size = 5 },
	Magmastein    = { HP = 4000,  Reward = 1500, Color = Color3.fromRGB(255, 80, 20),   Size = 4.5 },
	Rubin         = { HP = 10000, Reward = 4000, Color = Color3.fromRGB(230, 20, 60),   Size = 5.5 },
}

-- ============================================================
--  MONSTER (kein Blut! Sie verschwinden in einer Sternchen-Wolke)
--  Damage = so viel Schaden machen sie dem Spieler
--  Drops = Schwert-Beute mit Chance in %
-- ============================================================
Config.Monsters = {
	Schleim    = { HP = 8,     Reward = 4,    Damage = 4,  Speed = 8,  Size = 3,   Color = Color3.fromRGB(90, 220, 90),   Drops = { { Sword = "Steinschwert", Chance = 3 } } },
	Pilzling   = { HP = 20,    Reward = 9,    Damage = 6,  Speed = 9,  Size = 3.5, Color = Color3.fromRGB(220, 80, 80),   Drops = { { Sword = "Steinschwert", Chance = 5 } } },
	Skorpion   = { HP = 120,   Reward = 45,   Damage = 10, Speed = 12, Size = 4,   Color = Color3.fromRGB(210, 170, 80),  Drops = { { Sword = "Kaktusklinge", Chance = 3 } } },
	Mumie      = { HP = 250,   Reward = 90,   Damage = 14, Speed = 8,  Size = 4.5, Color = Color3.fromRGB(235, 225, 190), Drops = { { Sword = "Kaktusklinge", Chance = 5 } } },
	Schneemann = { HP = 1000,  Reward = 350,  Damage = 18, Speed = 9,  Size = 5,   Color = Color3.fromRGB(245, 250, 255), Drops = { { Sword = "Eiszapfen", Chance = 2 } } },
	Eisgolem   = { HP = 2200,  Reward = 700,  Damage = 24, Speed = 7,  Size = 6,   Color = Color3.fromRGB(120, 190, 255), Drops = { { Sword = "Eiszapfen", Chance = 4 } } },
	Feuergeist = { HP = 8000,  Reward = 2600, Damage = 28, Speed = 14, Size = 4.5, Color = Color3.fromRGB(255, 130, 30),  Drops = { { Sword = "Lavaklinge", Chance = 1.5 } } },
	Lavagolem  = { HP = 18000, Reward = 6000, Damage = 35, Speed = 7,  Size = 7,   Color = Color3.fromRGB(150, 40, 20),   Drops = { { Sword = "Lavaklinge", Chance = 3 } } },
}

-- Bosse: Jeder, der mitkaempft, bekommt die Belohnung + eine Boss-Truhe (Pet)!
Config.Bosses = {
	Koenigsschleim = { HP = 400,    Reward = 600,    Damage = 15, Speed = 7, Size = 12, Color = Color3.fromRGB(40, 255, 40),   Drops = { { Sword = "Kaktusklinge", Chance = 25 } } },
	Pharao         = { HP = 6000,   Reward = 8000,   Damage = 25, Speed = 7, Size = 12, Color = Color3.fromRGB(255, 215, 0),   Drops = { { Sword = "Eiszapfen", Chance = 15 } } },
	Frostkoenig    = { HP = 50000,  Reward = 70000,  Damage = 35, Speed = 7, Size = 14, Color = Color3.fromRGB(100, 220, 255), Drops = { { Sword = "Lavaklinge", Chance = 10 } } },
	Vulkandrache   = { HP = 400000, Reward = 600000, Damage = 50, Speed = 8, Size = 16, Color = Color3.fromRGB(200, 30, 30),   Drops = { { Sword = "Drachenklinge", Chance = 5 } } },
}

-- ============================================================
--  WELTEN
-- ============================================================
Config.Zones = {
	{ Name = "Wald",   Price = 0,      Ground = Color3.fromRGB(70, 150, 60),   Decor = Color3.fromRGB(40, 110, 40),   Crystals = { "Moosstein", "Waldkristall" }, Monsters = { "Schleim", "Pilzling" },      Boss = "Koenigsschleim", Egg = "Waldei",    ChestCrystals = 30,     GiantReward = 1500 },
	{ Name = "Wueste", Price = 2500,   Ground = Color3.fromRGB(230, 200, 120), Decor = Color3.fromRGB(90, 160, 70),   Crystals = { "Sandstein", "Bernstein" },    Monsters = { "Skorpion", "Mumie" },        Boss = "Pharao",         Egg = "Wuestenei", ChestCrystals = 400,    GiantReward = 15000 },
	{ Name = "Eis",    Price = 30000,  Ground = Color3.fromRGB(220, 240, 255), Decor = Color3.fromRGB(180, 220, 255), Crystals = { "Eiskristall", "Saphir" },    Monsters = { "Schneemann", "Eisgolem" },   Boss = "Frostkoenig",    Egg = "Eisei",     ChestCrystals = 3500,   GiantReward = 120000 },
	{ Name = "Vulkan", Price = 250000, Ground = Color3.fromRGB(60, 40, 40),    Decor = Color3.fromRGB(255, 90, 20),   Crystals = { "Magmastein", "Rubin" },       Monsters = { "Feuergeist", "Lavagolem" },  Boss = "Vulkandrache",   Egg = "Vulkanei",  ChestCrystals = 30000,  GiantReward = 900000 },
}
Config.CrystalsPerZone = 12
Config.MonstersPerZone = 7
Config.ZoneSize = 220
Config.ZoneSpacing = 420

function Config.GetZone(name)
	for index, zone in ipairs(Config.Zones) do
		if zone.Name == name then
			return zone, index
		end
	end
	return nil, nil
end

-- ============================================================
--  EIER (und Truhen benutzen dieselben Pets, aber mit mehr Glueck)
--  Power = Schaden pro Sekunde des Pets
-- ============================================================
Config.Eggs = {
	Waldei = {
		Zone = "Wald", Price = 50, Color = Color3.fromRGB(120, 200, 90),
		Pets = {
			{ Name = "Hund",      Rarity = "Normal",    Power = 1,  Chance = 50 },
			{ Name = "Katze",     Rarity = "Normal",    Power = 2,  Chance = 30 },
			{ Name = "Fuchs",     Rarity = "Selten",    Power = 4,  Chance = 15 },
			{ Name = "Hirsch",    Rarity = "Episch",    Power = 9,  Chance = 4.5 },
			{ Name = "Waldgeist", Rarity = "Legendaer", Power = 25, Chance = 0.5 },
		},
	},
	Wuestenei = {
		Zone = "Wueste", Price = 1500, Color = Color3.fromRGB(240, 210, 120),
		Pets = {
			{ Name = "Kamel",        Rarity = "Normal",    Power = 15,  Chance = 50 },
			{ Name = "Echse",        Rarity = "Normal",    Power = 22,  Chance = 30 },
			{ Name = "Wuestenfuchs", Rarity = "Selten",    Power = 45,  Chance = 15 },
			{ Name = "Sphinx",       Rarity = "Episch",    Power = 100, Chance = 4.5 },
			{ Name = "Sonnenvogel",  Rarity = "Legendaer", Power = 260, Chance = 0.5 },
		},
	},
	Eisei = {
		Zone = "Eis", Price = 15000, Color = Color3.fromRGB(170, 220, 255),
		Pets = {
			{ Name = "Pinguin",      Rarity = "Normal",    Power = 150,  Chance = 50 },
			{ Name = "Robbe",        Rarity = "Normal",    Power = 220,  Chance = 30 },
			{ Name = "Eisbaer",      Rarity = "Selten",    Power = 450,  Chance = 15 },
			{ Name = "Yeti",         Rarity = "Episch",    Power = 1000, Chance = 4.5 },
			{ Name = "Frostphoenix", Rarity = "Legendaer", Power = 2800, Chance = 0.5 },
		},
	},
	Vulkanei = {
		Zone = "Vulkan", Price = 120000, Color = Color3.fromRGB(255, 100, 40),
		Pets = {
			{ Name = "Feuersalamander", Rarity = "Normal",    Power = 1500,  Chance = 50 },
			{ Name = "Magmakaefer",     Rarity = "Selten",    Power = 3000,  Chance = 35 },
			{ Name = "Hoellenhund",     Rarity = "Episch",    Power = 7000,  Chance = 12 },
			{ Name = "Lavadrache",      Rarity = "Legendaer", Power = 18000, Chance = 2.9 },
			{ Name = "Ur-Drache",       Rarity = "Mythisch",  Power = 60000, Chance = 0.1 },
		},
	},
}

-- Exklusive Pets, die NUR der Admin beim Admin Abuse verschenken kann
Config.AdminPets = {
	{ Name = "Regenbogen-Einhorn", Rarity = "Admin", Power = 5000 },
	{ Name = "Admin-Drache",       Rarity = "Admin", Power = 100000 },
}

-- Grosse Zahlen schoen anzeigen (1500 -> 1.5K)
function Config.FormatNumber(n)
	n = math.floor(tonumber(n) or 0)
	if n >= 1e12 then
		return string.format("%.1fT", n / 1e12)
	elseif n >= 1e9 then
		return string.format("%.1fB", n / 1e9)
	elseif n >= 1e6 then
		return string.format("%.1fM", n / 1e6)
	elseif n >= 1e3 then
		return string.format("%.1fK", n / 1e3)
	end
	return tostring(n)
end

return Config
]======])
make("Script", "GameServer", SSS, [======[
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
	if RunService:IsStudio() then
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
	if #data.Equipped < Config.MaxEquippedPets then
		table.insert(data.Equipped, id)
		refreshPetVisuals(player)
	end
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
	-- automatisch ausruesten, wenn es besser ist
	local new = Config.GetSword(swordName)
	if new.Damage > getSwordDamage(player) then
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

local function makeBillboard(parent, text, color, offsetY, sizeX, sizeY)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.new(0, sizeX or 200, 0, sizeY or 50)
	bb.StudsOffset = Vector3.new(0, offsetY or 3, 0)
	bb.MaxDistance = 150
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

local function zoneAt(position)
	for name, center in pairs(ZoneCenters) do
		local d = position - center
		if math.abs(d.X) <= Config.ZoneSize / 2 + 5 and math.abs(d.Z) <= Config.ZoneSize / 2 + 5 then
			return name
		end
	end
	return nil
end

local function spawnPoint(zoneName)
	return ZoneCenters[zoneName] + Vector3.new(0, 0, 20)
end

local function buildDecor(parent, pos, zone)
	if zone.Name == "Wueste" then
		makePart({ Size = Vector3.new(2, 10, 2), Position = pos + Vector3.new(0, 5, 0), Color = zone.Decor, Material = Enum.Material.Grass, Parent = parent })
		makePart({ Size = Vector3.new(4, 1.5, 1.5), Position = pos + Vector3.new(1.5, 6, 0), Color = zone.Decor, Material = Enum.Material.Grass, Parent = parent })
		makePart({ Size = Vector3.new(1.5, 3, 1.5), Position = pos + Vector3.new(3, 7.5, 0), Color = zone.Decor, Material = Enum.Material.Grass, Parent = parent })
	elseif zone.Name == "Vulkan" then
		makePart({ Size = Vector3.new(4, 12, 4), Position = pos + Vector3.new(0, 6, 0), Color = Color3.fromRGB(40, 30, 30), Material = Enum.Material.Basalt, Parent = parent })
		makePart({ Size = Vector3.new(4.2, 1, 4.2), Position = pos + Vector3.new(0, 12, 0), Color = zone.Decor, Material = Enum.Material.Neon, Parent = parent })
	else
		makePart({ Size = Vector3.new(2, 10, 2), Position = pos + Vector3.new(0, 5, 0), Color = Color3.fromRGB(110, 75, 40), Material = Enum.Material.Wood, Parent = parent })
		makePart({ Shape = Enum.PartType.Ball, Size = Vector3.new(9, 9, 9), Position = pos + Vector3.new(0, 12, 0), Color = zone.Decor, Material = Enum.Material.Grass, Parent = parent })
	end
end

local EggPrompts = {}

local function buildEggStand(parent, center, zone)
	local egg = Config.Eggs[zone.Egg]
	local standPos = center + Vector3.new(-18, 0, 10)
	makePart({ Name = "EggStand", Size = Vector3.new(12, 2, 12), Position = standPos + Vector3.new(0, 1, 0), Color = Color3.fromRGB(80, 60, 120), Parent = parent })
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
	makeBillboard(eggPart, zone.Egg .. "\n" .. Config.FormatNumber(egg.Price) .. " Kristalle", Color3.new(1, 1, 1), 6, 220)

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Ei kaufen"
	prompt.ObjectText = zone.Egg .. " (" .. Config.FormatNumber(egg.Price) .. ")"
	prompt.HoldDuration = 0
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

	local h = 60
	local walls = {
		{ Vector3.new(size, h, 2), Vector3.new(0, h / 2, size / 2) },
		{ Vector3.new(size, h, 2), Vector3.new(0, h / 2, -size / 2) },
		{ Vector3.new(2, h, size), Vector3.new(size / 2, h / 2, 0) },
		{ Vector3.new(2, h, size), Vector3.new(-size / 2, h / 2, 0) },
	}
	for _, w in ipairs(walls) do
		makePart({ Name = "Wall", Size = w[1], Position = center + w[2], Transparency = 1, CanQuery = false, Parent = folder })
		makePart({ Name = "Border", Size = Vector3.new(w[1].X, 2, w[1].Z), Position = center + Vector3.new(w[2].X, 1, w[2].Z), Color = zone.Decor, Material = Enum.Material.Neon, Parent = folder })
	end

	if index == 1 then
		local spawn = Instance.new("SpawnLocation")
		spawn.Name = "Spawn"
		spawn.Anchored = true
		spawn.Size = Vector3.new(12, 1, 12)
		spawn.Position = spawnPoint(zone.Name) + Vector3.new(0, 0.5, 0)
		spawn.Color = Color3.fromRGB(255, 255, 255)
		spawn.Material = Enum.Material.Neon
		spawn.Duration = 0
		spawn.Parent = folder
	else
		makePart({ Name = "Pad", Size = Vector3.new(12, 1, 12), Position = spawnPoint(zone.Name) + Vector3.new(0, 0.5, 0), Color = zone.Decor, Material = Enum.Material.Neon, Parent = folder })
	end

	-- Sichere Zone (Kreis)
	makePart({
		Name = "SafeZone",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.2, Config.SafeZoneRadius * 2, Config.SafeZoneRadius * 2),
		CFrame = CFrame.new(spawnPoint(zone.Name) + Vector3.new(0, 0.05, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		Color = Color3.fromRGB(120, 255, 160),
		Transparency = 0.6,
		Material = Enum.Material.Neon,
		CanCollide = false,
		CanQuery = false,
		Parent = folder,
	})

	local sign = makePart({ Name = "Sign", Size = Vector3.new(16, 6, 1), Position = center + Vector3.new(0, 10, 45), Color = Color3.fromRGB(40, 40, 60), Parent = folder })
	makeBillboard(sign, "Welt: " .. zone.Name .. "\n(Sichere Zone)", Color3.new(1, 1, 1), 0, 300, 70)

	local rng = Random.new(index * 1000)
	for _ = 1, 22 do
		local x = rng:NextNumber(-size / 2 + 8, size / 2 - 8)
		local z = rng:NextNumber(-size / 2 + 8, size / 2 - 8)
		if (Vector3.new(x, 0, z) - Vector3.new(0, 0, 20)).Magnitude > Config.SafeZoneRadius + 10 then
			buildDecor(folder, center + Vector3.new(x, 0, z), zone)
		end
	end

	buildEggStand(folder, center, zone)
end

for index, zone in ipairs(Config.Zones) do
	buildZone(zone, index)
end

Lighting.ClockTime = 14
Lighting.Brightness = 2
Lighting.OutdoorAmbient = Color3.fromRGB(140, 140, 160)

local function randomZonePosition(zoneName, margin)
	local center = ZoneCenters[zoneName]
	local half = Config.ZoneSize / 2 - (margin or 12)
	for _ = 1, 30 do
		local offset = Vector3.new(math.random(-half, half), 0, math.random(-half, half))
		if (offset - Vector3.new(0, 0, 20)).Magnitude > Config.SafeZoneRadius + 8 then
			return center + offset
		end
	end
	return center + Vector3.new(half, 0, -half)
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
	bb.Size = UDim2.new(0, width, 0, height)
	bb.StudsOffset = Vector3.new(0, offsetY, 0)
	bb.MaxDistance = width > 150 and 300 or 80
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
		Size = Vector3.new(s, s, s),
		CFrame = CFrame.new(position + Vector3.new(0, s / 2, 0)),
		Color = info.Color,
		Material = (kind == "Boss") and Enum.Material.Neon or Enum.Material.SmoothPlastic,
		CanCollide = false,
		Parent = model,
	})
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
				local hop = math.abs(math.sin(now * 8)) * 0.6
				local pos = Vector3.new(main.Position.X, groundY + hop, main.Position.Z)
				if dist > reach then
					local step = math.min(model:GetAttribute("Speed") * dt, dist - reach)
					pos = pos + flat.Unit * step
					-- nicht in die sichere Zone laufen
					if inSafeZone(pos) then
						pos = Vector3.new(main.Position.X, groundY + hop, main.Position.Z)
					end
				end
				if dist > 0.5 then
					model:PivotTo(CFrame.lookAt(pos, Vector3.new(goal.X, pos.Y, goal.Z)))
				else
					model:PivotTo(CFrame.new(pos) * (main.CFrame - main.Position))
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
	local function attach(size, offset, color, shape)
		local p = makePart({ Size = size, Color = color, Shape = shape or Enum.PartType.Ball, CanQuery = false, CanTouch = false, CFrame = body.CFrame * offset, Parent = body })
		weldTo(body, p)
	end
	attach(Vector3.new(0.45, 0.45, 0.45), CFrame.new(-0.45, 0.3, -0.95), Color3.new(0, 0, 0))
	attach(Vector3.new(0.45, 0.45, 0.45), CFrame.new(0.45, 0.3, -0.95), Color3.new(0, 0, 0))
	attach(Vector3.new(0.6, 0.9, 0.3), CFrame.new(-0.6, 1.1, 0), rarityColor, Enum.PartType.Block)
	attach(Vector3.new(0.6, 0.9, 0.3), CFrame.new(0.6, 1.1, 0), rarityColor, Enum.PartType.Block)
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
	local model = Instance.new("Model")
	model.Name = "SwordVisual"
	local grip = hand.CFrame * CFrame.new(0, -hand.Size.Y / 2, 0) * CFrame.Angles(-math.pi / 2, 0, 0)
	local shiny = Config.Rarities[sword.Rarity].Order >= 3
	local parts = {
		{ Vector3.new(0.35, 1.2, 0.35), CFrame.new(0, 0, 0), Color3.fromRGB(70, 45, 25), Enum.Material.Wood },
		{ Vector3.new(1.4, 0.25, 0.45), CFrame.new(0, 0.7, 0), Color3.fromRGB(255, 210, 60), Enum.Material.Metal },
		{ Vector3.new(0.35, 3.6, 0.15), CFrame.new(0, 2.6, 0), sword.Color, shiny and Enum.Material.Neon or Enum.Material.Metal },
	}
	for _, info in ipairs(parts) do
		local p = Instance.new("Part")
		p.Size = info[1]
		p.CFrame = grip * info[2]
		p.Color = info[3]
		p.Material = info[4]
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		p.Parent = model
		local w = Instance.new("WeldConstraint")
		w.Part0 = hand
		w.Part1 = p
		w.Parent = p
	end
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
	local data = PlayerData[player]
	if not data or type(zoneName) ~= "string" or not data.Zones[zoneName] or not ZoneCenters[zoneName] then
		return
	end
	data.LastZone = zoneName
	teleportTo(player, spawnPoint(zoneName))
end)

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
	teleportTo(player, spawnPoint("Wald"))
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
	-- in der letzten Welt wieder spawnen
	if data.LastZone and data.Zones[data.LastZone] and data.LastZone ~= "Wald" then
		teleportTo(player, spawnPoint(data.LastZone))
	end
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
]======])
make("LocalScript", "GameClient", SPS, [======[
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
--  RIESEN-NACHRICHT VOM ADMIN
-- ============================================================
local bigMsgFrame = new("Frame", {
	Size = UDim2.new(0, 760, 0, 200),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.42, 0),
	BackgroundColor3 = Color3.fromRGB(20, 0, 30),
	BackgroundTransparency = 0.25,
	Visible = false,
	ZIndex = 20,
	Parent = gui,
}, { corner(20) })
local bigMsgStroke = stroke(COLORS.Pink, 5)
bigMsgStroke.Parent = bigMsgFrame
scaled(bigMsgFrame)
local bigMsgFrom = label({ Size = UDim2.new(1, -20, 0, 40), Position = UDim2.new(0, 10, 0, 8), Text = "", ZIndex = 21, MaxText = 30, TextColor3 = COLORS.Pink, Parent = bigMsgFrame })
local bigMsgText = label({ Size = UDim2.new(1, -30, 1, -56), Position = UDim2.new(0, 15, 0, 48), Text = "", ZIndex = 21, MaxText = 80, TextWrapped = true, Parent = bigMsgFrame })
local bigMsgId = 0

R("BigMessage").OnClientEvent:Connect(function(text, fromName)
	bigMsgId = bigMsgId + 1
	local myId = bigMsgId
	bigMsgFrom.Text = "ADMIN " .. tostring(fromName) .. ":"
	bigMsgText.Text = text
	bigMsgFrame.Visible = true
	bigMsgFrame.Size = UDim2.new(0, 100, 0, 40)
	TweenService:Create(bigMsgFrame, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Size = UDim2.new(0, 760, 0, 200) }):Play()
	task.delay(6, function()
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
	Position = UDim2.new(0.5, -55, 0, 40),
	BackgroundColor3 = Color3.fromRGB(240, 240, 220),
	ZIndex = 11,
	Parent = hatchFrame,
}, { new("UICorner", { CornerRadius = UDim.new(0.5, 0) }), stroke(Color3.new(0, 0, 0), 3) })
local hatchName = label({ Size = UDim2.new(1, -20, 0, 40), Position = UDim2.new(0, 10, 0, 190), Text = "", ZIndex = 11, MaxText = 34, Parent = hatchFrame })
local hatchInfo = label({ Size = UDim2.new(1, -20, 0, 40), Position = UDim2.new(0, 10, 0, 236), Text = "", ZIndex = 11, MaxText = 20, Parent = hatchFrame })
local hatchQueue = {}
local hatching = false

local function playHatch()
	if hatching or #hatchQueue == 0 then
		return
	end
	hatching = true
	local entry = table.remove(hatchQueue, 1)
	local pet = entry.Pet
	local color = Config.Rarities[pet.Rarity].Color
	hatchFrame.Visible = true
	hatchSource.Text = tostring(entry.Source or "")
	hatchEgg.BackgroundColor3 = Color3.fromRGB(240, 240, 220)
	hatchEgg.Rotation = 0
	hatchName.Text = "..."
	hatchName.TextColor3 = COLORS.White
	hatchInfo.Text = ""
	for i = 1, 6 do
		local tw = TweenService:Create(hatchEgg, TweenInfo.new(0.08), { Rotation = (i % 2 == 0) and 15 or -15 })
		tw:Play()
		tw.Completed:Wait()
	end
	hatchEgg.Rotation = 0
	hatchEgg.BackgroundColor3 = color
	hatchName.Text = pet.Name
	hatchName.TextColor3 = color
	hatchInfo.Text = pet.Rarity .. "  |  Power " .. Config.FormatNumber(pet.Power) .. "  |  " .. tostring(entry.Chance) .. "%"
	task.wait(2)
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
	infoText("Neue Welten = staerkere Monster, bessere Kristalle, Eier und Truhen!", COLORS.Yellow, 40)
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
		bigMsgText.TextColor3 = Color3.new(1, 1, 1):Lerp(rainbow, 0.5)
	end
end)

-- ============================================================
--  ANGREIFEN (Klicken / Tippen / Auto)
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

-- kleine Schwung-Animation fuer das Schwert (nur Optik)
local function swingEffect()
	local char = player.Character
	local sword = char and char:FindFirstChild("SwordVisual")
	if not sword then
		return
	end
	for _, p in ipairs(sword:GetChildren()) do
		if p:IsA("BasePart") then
			local old = p.Transparency
			p.Transparency = 0.5
			task.delay(0.08, function()
				if p.Parent then
					p.Transparency = old
				end
			end)
		end
	end
end

local function tryAttack(model)
	if model and model.Parent == TargetFolder then
		R("Attack"):FireServer(model)
		swingEffect()
		return true
	end
	return false
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		tryAttack(findTarget(mouse.Target))
	end
end)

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
]======])
local bp = workspace:FindFirstChild("Baseplate")
if bp then bp:Destroy() end
print("FERTIG! Pet Expedition Simulator ist installiert. Klicke jetzt auf PLAY!")
