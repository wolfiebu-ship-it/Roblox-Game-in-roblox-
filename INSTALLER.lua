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
Config.HitRange = 12           -- Reichweite vom Schwert (Studs, plus Groesse vom Monster)
Config.SwingCooldown = 0.45    -- Pause zwischen zwei Schwert-Schlaegen
Config.HitCooldown = 0.3       -- Sekunden zwischen zwei Schlaegen
Config.PetHitInterval = 1      -- Pets greifen jede Sekunde an
Config.PetRange = 40           -- Pets suchen Ziele in diesem Umkreis
Config.SafeZoneRadius = 30     -- rund um das Portal in jeder Welt greifen Monster nicht an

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
	Schleim    = { Look = "Blob",  HP = 8,     Reward = 4,    Damage = 4,  Speed = 8,  Size = 6,   Color = Color3.fromRGB(90, 220, 90),   Drops = { { Sword = "Steinschwert", Chance = 3 } } },
	Pilzling   = { Look = "Pilz",  HP = 20,    Reward = 9,    Damage = 6,  Speed = 9,  Size = 7,   Color = Color3.fromRGB(220, 80, 80),   Drops = { { Sword = "Steinschwert", Chance = 5 } } },
	Skorpion   = { Look = "Skorpion", HP = 120,   Reward = 45,   Damage = 10, Speed = 12, Size = 7,   Color = Color3.fromRGB(210, 170, 80),  Drops = { { Sword = "Kaktusklinge", Chance = 3 } } },
	Mumie      = { Look = "Golem", HP = 250,   Reward = 90,   Damage = 14, Speed = 8,  Size = 8,   Color = Color3.fromRGB(235, 225, 190), Drops = { { Sword = "Kaktusklinge", Chance = 5 } } },
	Schneemann = { Look = "Schneemann", HP = 1000,  Reward = 350,  Damage = 18, Speed = 9,  Size = 9,   Color = Color3.fromRGB(245, 250, 255), Drops = { { Sword = "Eiszapfen", Chance = 2 } } },
	Eisgolem   = { Look = "Golem", HP = 2200,  Reward = 700,  Damage = 24, Speed = 7,  Size = 11,  Color = Color3.fromRGB(120, 190, 255), Drops = { { Sword = "Eiszapfen", Chance = 4 } } },
	Feuergeist = { Look = "Geist", HP = 8000,  Reward = 2600, Damage = 28, Speed = 14, Size = 8,   Color = Color3.fromRGB(255, 130, 30),  Drops = { { Sword = "Lavaklinge", Chance = 1.5 } } },
	Lavagolem  = { Look = "Golem", HP = 18000, Reward = 6000, Damage = 35, Speed = 7,  Size = 13,  Color = Color3.fromRGB(150, 40, 20),   Drops = { { Sword = "Lavaklinge", Chance = 3 } } },
}

-- Bosse: Jeder, der mitkaempft, bekommt die Belohnung + eine Boss-Truhe (Pet)!
Config.Bosses = {
	Koenigsschleim = { Look = "Blob",   HP = 400,    Reward = 600,    Damage = 15, Speed = 7, Size = 18, Color = Color3.fromRGB(40, 255, 40),   Drops = { { Sword = "Kaktusklinge", Chance = 25 } } },
	Pharao         = { Look = "Golem",  HP = 6000,   Reward = 8000,   Damage = 25, Speed = 7, Size = 20, Color = Color3.fromRGB(255, 215, 0),   Drops = { { Sword = "Eiszapfen", Chance = 15 } } },
	Frostkoenig    = { Look = "Beast",  HP = 50000,  Reward = 70000,  Damage = 35, Speed = 7, Size = 22, Color = Color3.fromRGB(100, 220, 255), Drops = { { Sword = "Lavaklinge", Chance = 10 } } },
	Vulkandrache   = { Look = "Drache", HP = 400000, Reward = 600000, Damage = 50, Speed = 8, Size = 24, Color = Color3.fromRGB(200, 30, 30),   Drops = { { Sword = "Drachenklinge", Chance = 5 } } },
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
Config.CrystalsPerZone = 24
Config.MonstersPerZone = 14
Config.ZoneSize = 420          -- Groesse jeder Welt (viel Platz!)
Config.ZoneSpacing = 800       -- Abstand zwischen den Welten
Config.LobbyPosition = Vector3.new(0, 0, -900) -- die sichere Lobby mit den Portalen
Config.LobbySize = 160

-- Eier: so lange muss man gedrueckt halten (Sekunden)
Config.EggHoldTime = 0.5

-- ============================================================
--  EIGENE 3D-MODELLE (aus der Toolbox)
--  Im Explorer unter ServerStorage > Modelle gibt es Ordner.
--  Zieh Modelle aus der Toolbox dort hinein:
--    Modelle > Deko > Wald / Wueste / Eis / Vulkan  (Baeume, Steine ... beliebig viele)
--    Modelle > Monster   (Modell genau so nennen wie das Monster, z.B. "Schleim")
--    Modelle > Pets      (Modell genau so nennen wie das Pet, z.B. "Hund")
--    Modelle > Schwerter (Modell/Tool genau so nennen wie das Schwert, z.B. "Goldschwert")
--  Was fehlt, wird automatisch aus Bloecken gebaut.
--  Skripte in Toolbox-Modellen werden zur Sicherheit automatisch geloescht.
-- ============================================================
Config.ModelFolderName = "Modelle"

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

-- ============================================================
--  AUSSEHEN DER PETS (damit sie wie echte Tiere aussehen)
--  Shape: Quad (4 Beine), Bird (Vogel), Golem, Geist, Dragon, Bug, Seal
--  Extras: Horn, Antlers, Hump, Ears ("Spitz", "Rund", "Lang", "Klein"),
--          Mane (Regenbogen = true), Beak, Tail ("Lang", "Buschig", "Kurz"), Wings, Glow
-- ============================================================
Config.PetLooks = {
	Hund            = { Shape = "Quad",  Ears = "Lang",  Tail = "Kurz",    Snout = true, Color = Color3.fromRGB(190, 130, 70) },
	Katze           = { Shape = "Quad",  Ears = "Spitz", Tail = "Lang",    Color = Color3.fromRGB(150, 150, 160), Whiskers = true },
	Fuchs           = { Shape = "Quad",  Ears = "Spitz", Tail = "Buschig", Snout = true, Color = Color3.fromRGB(235, 120, 40), TailTip = Color3.fromRGB(255, 255, 255) },
	Hirsch          = { Shape = "Quad",  Ears = "Klein", Tail = "Kurz",    Antlers = true, Tall = true, Color = Color3.fromRGB(160, 100, 55) },
	Waldgeist       = { Shape = "Geist", Antlers = true, Glow = true,      Color = Color3.fromRGB(120, 255, 160) },
	Kamel           = { Shape = "Quad",  Ears = "Klein", Tail = "Kurz",    Hump = true, Tall = true, Color = Color3.fromRGB(210, 170, 110) },
	Echse           = { Shape = "Quad",  Tail = "Lang",  Low = true,       Color = Color3.fromRGB(110, 190, 80) },
	Wuestenfuchs    = { Shape = "Quad",  Ears = "Gross", Tail = "Buschig", Snout = true, Color = Color3.fromRGB(240, 210, 150) },
	Sphinx          = { Shape = "Quad",  Ears = "Klein", Tail = "Lang",    Mane = true, Crown = true, Color = Color3.fromRGB(230, 190, 90) },
	Sonnenvogel     = { Shape = "Bird",  Wings = true,   Beak = true,      Glow = true, Color = Color3.fromRGB(255, 200, 40) },
	Pinguin         = { Shape = "Bird",  Beak = true,    Upright = true,   Color = Color3.fromRGB(40, 40, 50), Belly = Color3.fromRGB(255, 255, 255) },
	Robbe           = { Shape = "Seal",  Whiskers = true, Color = Color3.fromRGB(150, 160, 175) },
	Eisbaer         = { Shape = "Quad",  Ears = "Rund",  Tail = "Kurz",    Snout = true, Big = true, Color = Color3.fromRGB(245, 248, 255) },
	Yeti            = { Shape = "Golem", Horn = true,    Color = Color3.fromRGB(230, 240, 255) },
	Frostphoenix    = { Shape = "Bird",  Wings = true,   Beak = true,      Glow = true, Color = Color3.fromRGB(120, 210, 255) },
	Feuersalamander = { Shape = "Quad",  Tail = "Lang",  Low = true,       Spots = true, Color = Color3.fromRGB(255, 120, 30) },
	Magmakaefer     = { Shape = "Bug",   Glow = true,    Color = Color3.fromRGB(200, 60, 20) },
	Hoellenhund     = { Shape = "Quad",  Ears = "Spitz", Tail = "Lang",    Snout = true, Horn = true, Glow = true, Color = Color3.fromRGB(60, 30, 30) },
	Lavadrache      = { Shape = "Dragon", Wings = true,  Horn = true,      Glow = true, Color = Color3.fromRGB(230, 70, 20) },
	["Ur-Drache"]   = { Shape = "Dragon", Wings = true,  Horn = true,      Glow = true, Big = true, Color = Color3.fromRGB(120, 40, 200) },
	["Regenbogen-Einhorn"] = { Shape = "Quad", Ears = "Spitz", Tail = "Lang", Horn = true, Mane = true, Rainbow = true, Tall = true, Color = Color3.fromRGB(255, 255, 255) },
	["Admin-Drache"] = { Shape = "Dragon", Wings = true, Horn = true, Glow = true, Big = true, Color = Color3.fromRGB(255, 60, 200) },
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
	"TradeRequestReceived", "TradeUpdate", "HitEffect", "AdminState", "BigMessage", "DamagePop",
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
-- Grosse, krasse Monster aus vielen Teilen (aber ohne Blut!)
local MonsterStyles = {
	Schleim        = { Eye = Color3.fromRGB(255, 255, 120) },
	Koenigsschleim = { Eye = Color3.fromRGB(255, 80, 80) },
	Pilzling       = { Eye = Color3.fromRGB(255, 240, 80) },
	Skorpion       = { Eye = Color3.fromRGB(255, 40, 40), Sting = Color3.fromRGB(190, 60, 255) },
	Mumie          = { Material = Enum.Material.Fabric, Eye = Color3.fromRGB(80, 255, 120), Bandage = true },
	Pharao         = { Material = Enum.Material.Metal, Eye = Color3.fromRGB(80, 200, 255), Pharao = true },
	Schneemann     = { Material = Enum.Material.Snow, Eye = Color3.fromRGB(60, 200, 255), Spikes = Color3.fromRGB(170, 240, 255) },
	Eisgolem       = { Material = Enum.Material.Ice, Eye = Color3.fromRGB(80, 230, 255), Spikes = Color3.fromRGB(190, 245, 255) },
	Frostkoenig    = { Eye = Color3.fromRGB(80, 230, 255), Spikes = Color3.fromRGB(190, 245, 255) },
	Feuergeist     = { Eye = Color3.fromRGB(255, 255, 200) },
	Lavagolem      = { Material = Enum.Material.Basalt, Eye = Color3.fromRGB(255, 230, 60), Spikes = Color3.fromRGB(255, 120, 20), Cracks = Color3.fromRGB(255, 120, 20) },
	Vulkandrache   = { Material = Enum.Material.Slate, Eye = Color3.fromRGB(255, 230, 60), Spikes = Color3.fromRGB(255, 120, 20), Belly = Color3.fromRGB(255, 140, 40), Wing = Color3.fromRGB(120, 20, 20) },
	["Admin-Titan"] = { Eye = Color3.fromRGB(255, 255, 255), Spikes = Color3.fromRGB(80, 255, 255), Cracks = Color3.fromRGB(255, 255, 255) },
}

local function buildMonsterBody(model, main, info, monsterType, kind)
	local s = info.Size
	local c = info.Color
	local look = info.Look or "Golem"
	local style = MonsterStyles[monsterType] or {}
	local mat = style.Material or Enum.Material.SmoothPlastic
	local dark = c:Lerp(Color3.new(0, 0, 0), 0.45)
	local light = c:Lerp(Color3.new(1, 1, 1), 0.35)
	local eyeColor = style.Eye or Color3.fromRGB(255, 60, 40)
	local BLACK = Color3.fromRGB(25, 20, 25)
	local WHITE = Color3.fromRGB(250, 250, 240)
	local IVORY = Color3.fromRGB(235, 225, 200)
	local NEON = Enum.Material.Neon
	local PLAIN = Enum.Material.SmoothPlastic
	local BALL = Enum.PartType.Ball
	local CYL = Enum.PartType.Cylinder

	local function V(x, y, z)
		return Vector3.new(x, y, z) * s
	end
	local function at(x, y, z, rx, ry, rz)
		return CFrame.new(x * s, y * s, z * s) * CFrame.Angles(math.rad(rx or 0), math.rad(ry or 0), math.rad(rz or 0))
	end
	local function add(size, offset, color, material, shape, transparency)
		local p = makePart({
			Size = size,
			CFrame = main.CFrame * offset,
			Color = color,
			Material = material or mat,
			Shape = shape or Enum.PartType.Block,
			Transparency = transparency or 0,
			CanCollide = false,
			CanTouch = false,
			Parent = model,
		})
		weldTo(main, p)
		return p
	end
	-- leuchtende, boese Augen mit Augenbrauen
	local function angryEyes(y, z, spread, size, color)
		for _, side in ipairs({ -1, 1 }) do
			add(V(size, size * 0.7, 0.03), at(side * spread, y, z), color, NEON)
			add(V(size * 1.4, size * 0.28, 0.04), at(side * spread, y + size * 0.55, z - 0.005, 0, 0, side * 18), BLACK, PLAIN)
		end
	end
	-- Maul mit Zaehnen
	local function teethMouth(y, z, w, h)
		add(V(w, h, 0.03), at(0, y, z), BLACK, PLAIN)
		local n = 4
		for i = 1, n do
			local x = -w / 2 + (i - 0.5) * w / n
			add(V(w / n * 0.55, h * 0.45, 0.035), at(x, y + h * 0.28, z - 0.004), WHITE, PLAIN)
		end
		add(V(w / n * 0.5, h * 0.5, 0.035), at(-w * 0.3, y - h * 0.26, z - 0.004), WHITE, PLAIN)
		add(V(w / n * 0.5, h * 0.5, 0.035), at(w * 0.3, y - h * 0.26, z - 0.004), WHITE, PLAIN)
	end
	local function glow(color, range)
		local l = Instance.new("PointLight")
		l.Color = color
		l.Range = range or s * 1.5
		l.Brightness = 2
		l.Parent = main
	end

	local topY, headZ = 0.5, 0

	if look == "Blob" then
		-- Riesiger, glibberiger Schleim mit Zaehnen
		add(V(1, 1, 1), at(0, 0, 0), c, Enum.Material.Glass, BALL, 0.15)
		add(V(0.6, 0.6, 0.6), at(0, -0.05, 0.05), dark, NEON, BALL, 0.3)
		add(V(0.14, 1.3, 1.3), at(0, -0.45, 0, 0, 0, 90), c, Enum.Material.Glass, CYL, 0.25)
		angryEyes(0.13, -0.47, 0.17, 0.17, eyeColor)
		teethMouth(-0.1, -0.47, 0.4, 0.14)
		for i = 1, 5 do
			local a = math.rad(i * 72)
			add(V(0.14, 0.14, 0.14), at(math.cos(a) * 0.55, -0.38, math.sin(a) * 0.55), c, Enum.Material.Glass, BALL, 0.2)
		end
		topY = 0.5
	elseif look == "Pilz" then
		-- Boeser Pilz mit grosser Kappe
		local stem = Color3.fromRGB(240, 225, 200)
		add(V(0.6, 0.7, 0.7), at(0, -0.2, 0, 0, 0, 90), stem, PLAIN, CYL)
		add(V(1.2, 1.2, 1.2), at(0, 0.42, 0), c, PLAIN, BALL)
		add(V(0.08, 1.1, 1.1), at(0, -0.12, 0, 0, 0, 90), stem:Lerp(c, 0.3), PLAIN, CYL)
		local spots = { { 0, 1, 0 }, { 0.6, 0.6, -0.5 }, { -0.6, 0.5, -0.6 }, { 0.7, 0.3, 0.6 }, { -0.5, 0.7, 0.5 }, { 0.1, 0.4, -0.9 }, { -0.8, 0.2, 0 } }
		for _, d in ipairs(spots) do
			local dir = Vector3.new(d[1], d[2], d[3]).Unit
			add(V(0.22, 0.22, 0.22), at(dir.X * 0.57, 0.42 + dir.Y * 0.57, dir.Z * 0.57), WHITE, PLAIN, BALL)
		end
		angryEyes(-0.24, -0.36, 0.12, 0.11, eyeColor)
		teethMouth(-0.38, -0.36, 0.24, 0.07)
		for _, side in ipairs({ -1, 1 }) do
			add(V(0.18, 0.18, 0.18), at(side * 0.4, -0.26, -0.05), stem, PLAIN, BALL)
		end
		topY = 1.02
	elseif look == "Skorpion" then
		-- Riesen-Skorpion mit Scheren und Stachel
		add(V(0.55, 0.28, 0.8), at(0, -0.28, 0.05), c, mat)
		for i = 1, 3 do
			add(V(0.5, 0.04, 0.12), at(0, -0.13, -0.15 + i * 0.18), dark, mat)
		end
		add(V(0.45, 0.24, 0.3), at(0, -0.3, -0.45), dark, mat)
		add(V(0.07, 0.07, 0.03), at(-0.1, -0.22, -0.61), eyeColor, NEON)
		add(V(0.07, 0.07, 0.03), at(0.1, -0.22, -0.61), eyeColor, NEON)
		add(V(0.05, 0.05, 0.03), at(-0.17, -0.25, -0.61), eyeColor, NEON)
		add(V(0.05, 0.05, 0.03), at(0.17, -0.25, -0.61), eyeColor, NEON)
		for _, side in ipairs({ -1, 1 }) do
			for i = 1, 3 do
				add(V(0.45, 0.07, 0.07), at(side * 0.42, -0.38, -0.2 + i * 0.18, 0, 0, -side * 25), dark, mat)
			end
			add(V(0.12, 0.12, 0.42), at(side * 0.3, -0.3, -0.68, 0, side * -20, 0), c, mat)
			add(V(0.2, 0.14, 0.28), at(side * 0.4, -0.3, -0.95, 0, side * 15, 0), dark, mat)
			add(V(0.12, 0.12, 0.24), at(side * 0.26, -0.3, -0.95, 0, -side * 20, 0), dark, mat)
		end
		local tail = { { 0.55, -0.15 }, { 0.7, 0.08 }, { 0.72, 0.32 }, { 0.6, 0.52 } }
		for i, t in ipairs(tail) do
			local sz = 0.22 - i * 0.015
			add(V(sz, sz, sz), at(0, t[2], t[1], -i * 30, 0, 0), c, mat)
		end
		add(V(0.16, 0.16, 0.16), at(0, 0.6, 0.42), style.Sting or eyeColor, NEON, BALL)
		glow(style.Sting or eyeColor, s)
		topY, headZ = 0.72, 0.05
	elseif look == "Schneemann" then
		-- Boeser Schneemann mit Eis-Stacheln
		add(V(0.62, 0.62, 0.62), at(0, -0.19, 0), c, mat, BALL)
		add(V(0.48, 0.48, 0.48), at(0, 0.25, 0), c, mat, BALL)
		add(V(0.38, 0.38, 0.38), at(0, 0.6, 0), c, mat, BALL)
		angryEyes(0.64, -0.18, 0.07, 0.07, eyeColor)
		add(V(0.22, 0.06, 0.06), at(0, 0.58, -0.27, 0, 90, 0), Color3.fromRGB(255, 140, 30), PLAIN, CYL)
		teethMouth(0.5, -0.16, 0.14, 0.045)
		for _, y in ipairs({ 0.32, 0.2 }) do
			add(V(0.06, 0.06, 0.06), at(0, y, -0.235), BLACK, PLAIN, BALL)
		end
		local brown = Color3.fromRGB(100, 65, 35)
		for _, side in ipairs({ -1, 1 }) do
			add(V(0.5, 0.05, 0.05), at(side * 0.42, 0.32, 0, 0, 0, side * 30), brown, Enum.Material.Wood)
			add(V(0.15, 0.04, 0.04), at(side * 0.6, 0.5, 0, 0, 0, side * 75), brown, Enum.Material.Wood)
		end
		for i = 1, 6 do
			local a = math.rad(i * 60)
			add(V(0.05, 0.16, 0.05), at(math.cos(a) * 0.12, 0.8, math.sin(a) * 0.12, math.sin(a) * 15, 0, -math.cos(a) * 15), style.Spikes or WHITE, NEON)
		end
		glow(eyeColor, s)
		topY = 0.88
	elseif look == "Beast" then
		-- Riesiges Biest mit Hoernern, Krallen und Zaehnen
		for _, side in ipairs({ -1, 1 }) do
			add(V(0.24, 0.25, 0.28), at(side * 0.2, -0.38, 0.05), dark, mat)
		end
		add(V(0.8, 0.55, 0.6), at(0, 0, 0.05), c, mat)
		add(V(0.5, 0.38, 0.03), at(0, -0.02, -0.255), light, mat)
		add(V(0.5, 0.4, 0.42), at(0, 0.38, -0.15), c, mat)
		add(V(0.3, 0.16, 0.12), at(0, 0.3, -0.41), light, mat)
		angryEyes(0.47, -0.365, 0.12, 0.09, eyeColor)
		teethMouth(0.3, -0.475, 0.26, 0.08)
		for _, side in ipairs({ -1, 1 }) do
			add(V(0.1, 0.25, 0.1), at(side * 0.2, 0.65, -0.12, 0, 0, -side * 30), IVORY, PLAIN)
			add(V(0.08, 0.2, 0.08), at(side * 0.33, 0.82, -0.12, 0, 0, -side * 55), IVORY, PLAIN)
			add(V(0.3, 0.3, 0.3), at(side * 0.4, 0.25, 0.05), dark, mat, BALL)
			add(V(0.22, 0.6, 0.24), at(side * 0.5, -0.05, -0.1, 0, 0, side * 6), c, mat)
			for k = -1, 1 do
				add(V(0.05, 0.12, 0.05), at(side * 0.54 + k * 0.07, -0.38, -0.2), WHITE, PLAIN)
			end
		end
		if style.Spikes then
			for i = 0, 2 do
				add(V(0.08, 0.22, 0.08), at(0, 0.3 - i * 0.12, 0.3 + i * 0.05, 30, 0, 0), style.Spikes, NEON)
			end
		end
		glow(eyeColor, s)
		topY, headZ = 0.6, -0.15
	elseif look == "Geist" then
		-- Schwebender Feuergeist
		add(V(0.85, 0.85, 0.85), at(0, 0.12, 0), c, NEON, BALL, 0.15)
		add(V(0.6, 0.6, 0.6), at(0, -0.2, 0.08), c, NEON, BALL, 0.2)
		add(V(0.4, 0.4, 0.4), at(0, -0.38, 0.18), c, NEON, BALL, 0.3)
		add(V(0.22, 0.22, 0.22), at(0, -0.5, 0.3), c, NEON, BALL, 0.4)
		local flame = Color3.fromRGB(255, 230, 60)
		for i = 1, 6 do
			local a = math.rad(i * 60)
			add(V(0.12, 0.35, 0.12), at(math.cos(a) * 0.2, 0.55, math.sin(a) * 0.2, math.sin(a) * 20, i * 30, -math.cos(a) * 20), flame, NEON, nil, 0.1)
		end
		angryEyes(0.22, -0.43, 0.13, 0.12, eyeColor)
		teethMouth(0, -0.43, 0.3, 0.12)
		for _, side in ipairs({ -1, 1 }) do
			add(V(0.25, 0.25, 0.25), at(side * 0.48, 0, -0.1), c, NEON, BALL, 0.15)
		end
		local fire = Instance.new("Fire")
		fire.Size = math.min(s * 0.6, 30)
		fire.Heat = 8
		fire.Color = c
		fire.SecondaryColor = flame
		fire.Parent = main
		glow(c, s * 2)
		topY = 0.8
	elseif look == "Drache" then
		-- Drache mit Fluegeln, Hoernern und leuchtendem Bauch
		local belly = style.Belly or light
		add(V(0.6, 0.5, 0.95), at(0, -0.05, 0.1), c, mat)
		add(V(0.45, 0.04, 0.8), at(0, -0.3, 0.1), belly, NEON)
		for _, side in ipairs({ -1, 1 }) do
			for _, z in ipairs({ -0.22, 0.42 }) do
				add(V(0.18, 0.28, 0.2), at(side * 0.27, -0.36, z), dark, mat)
				add(V(0.2, 0.06, 0.26), at(side * 0.27, -0.48, z - 0.04), IVORY, PLAIN)
			end
		end
		add(V(0.26, 0.42, 0.26), at(0, 0.25, -0.38, -35, 0, 0), c, mat)
		add(V(0.34, 0.26, 0.42), at(0, 0.5, -0.62), c, mat)
		add(V(0.26, 0.16, 0.24), at(0, 0.43, -0.88), c, mat)
		angryEyes(0.58, -0.835, 0.1, 0.07, eyeColor)
		teethMouth(0.41, -1.005, 0.2, 0.06)
		for _, side in ipairs({ -1, 1 }) do
			add(V(0.07, 0.28, 0.07), at(side * 0.12, 0.72, -0.55, 35, 0, -side * 15), IVORY, PLAIN)
			add(V(0.75, 0.06, 0.06), at(side * 0.6, 0.38, 0, 0, 0, side * 25), dark, mat)
			add(V(0.75, 0.03, 0.55), at(side * 0.6, 0.36, 0.22, 0, 0, side * 25), style.Wing or dark, mat, nil, 0.05)
		end
		local tail = { { 0.65, -0.1, 0.3 }, { 0.9, -0.18, 0.24 }, { 1.12, -0.26, 0.18 }, { 1.3, -0.32, 0.13 } }
		for _, t in ipairs(tail) do
			add(V(t[3], t[3], t[3] * 1.2), at(0, t[2], t[1]), c, mat)
		end
		add(V(0.05, 0.18, 0.18), at(0, -0.26, 1.42, 45, 0, 0), style.Spikes or eyeColor, NEON)
		for i = 0, 3 do
			add(V(0.06, 0.18, 0.14), at(0, 0.24, -0.1 + i * 0.2, 25, 0, 0), style.Spikes or eyeColor, NEON)
		end
		glow(belly, s * 1.5)
		topY, headZ = 0.86, -0.6
	else
		-- Golem: riesig, mit Armen, Faeusten und leuchtenden Augen
		for _, side in ipairs({ -1, 1 }) do
			add(V(0.26, 0.38, 0.3), at(side * 0.18, -0.31, 0), dark, mat)
		end
		add(V(0.72, 0.45, 0.42), at(0, 0.07, 0), c, mat)
		add(V(0.36, 0.3, 0.34), at(0, 0.44, -0.04), c, mat)
		angryEyes(0.46, -0.215, 0.08, 0.08, eyeColor)
		teethMouth(0.36, -0.215, 0.18, 0.06)
		for _, side in ipairs({ -1, 1 }) do
			add(V(0.3, 0.3, 0.3), at(side * 0.45, 0.22, 0), dark, mat, BALL)
			add(V(0.22, 0.5, 0.24), at(side * 0.5, -0.02, 0, 0, 0, side * 8), c, mat)
			add(V(0.3, 0.28, 0.3), at(side * 0.54, -0.32, 0), dark, mat)
			if style.Spikes then
				add(V(0.1, 0.28, 0.1), at(side * 0.45, 0.42, 0, 0, 0, -side * 25), style.Spikes, NEON)
			end
		end
		if style.Spikes then
			add(V(0.08, 0.22, 0.08), at(0, 0.66, -0.04), style.Spikes, NEON)
			for i = 0, 2 do
				add(V(0.08, 0.22, 0.08), at(0, 0.25 - i * 0.14, 0.24, 35, 0, 0), style.Spikes, NEON)
			end
		end
		if style.Cracks then
			add(V(0.04, 0.3, 0.03), at(-0.12, 0.08, -0.215, 0, 0, 20), style.Cracks, NEON)
			add(V(0.04, 0.22, 0.03), at(0.15, 0.02, -0.215, 0, 0, -25), style.Cracks, NEON)
			add(V(0.18, 0.04, 0.03), at(0.02, 0.18, -0.215), style.Cracks, NEON)
			glow(style.Cracks, s * 1.5)
		end
		if style.Bandage then
			for i, y in ipairs({ -0.06, 0.08, 0.22 }) do
				add(V(0.74, 0.05, 0.44), at(0, y, 0, 0, 0, (i % 2 == 0) and 6 or -6), light, Enum.Material.Fabric)
			end
			add(V(0.38, 0.05, 0.36), at(0, 0.54, -0.04, 0, 0, 8), light, Enum.Material.Fabric)
		end
		if style.Pharao then
			local blue = Color3.fromRGB(30, 60, 170)
			add(V(0.46, 0.38, 0.3), at(0, 0.48, 0.06), c, mat)
			for i = 0, 3 do
				add(V(0.47, 0.03, 0.31), at(0, 0.35 + i * 0.08, 0.06), blue, PLAIN)
			end
			add(V(0.08, 0.16, 0.06), at(0, 0.24, -0.2), blue, PLAIN)
			add(V(0.76, 0.08, 0.44), at(0, 0.27, 0), blue, PLAIN)
		end
		if not style.Cracks then
			glow(eyeColor, s)
		end
		topY, headZ = 0.62, -0.04
	end

	if kind == "Boss" or kind == "MegaBoss" then
		-- Goldene Krone
		local gold = Color3.fromRGB(255, 210, 40)
		add(V(0.32, 0.08, 0.32), at(0, topY + 0.04, headZ), gold, NEON)
		for _, d in ipairs({ { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }) do
			add(V(0.06, 0.14, 0.06), at(d[1] * 0.13, topY + 0.15, headZ + d[2] * 0.13), gold, NEON)
		end
		add(V(0.08, 0.08, 0.08), at(0, topY + 0.1, headZ - 0.165), Color3.fromRGB(255, 60, 120), NEON, BALL)
	end
	return topY
end

local function createMonster(zoneName, monsterType, position, kind, customInfo)
	local info = customInfo or (kind == "Boss" and Config.Bosses[monsterType] or Config.Monsters[monsterType])
	local s = info.Size

	local model = Instance.new("Model")
	model.Name = monsterType
	-- unsichtbarer Kasten (zum Treffen und Bewegen)
	local main = makePart({
		Name = "Main",
		Size = Vector3.new(s, s, s),
		CFrame = CFrame.new(position + Vector3.new(0, s / 2, 0)),
		Color = info.Color,
		Transparency = 1,
		CanCollide = false,
		Parent = model,
	})

	local topY = 0.6
	-- Eigenes Modell aus der Toolbox? (ServerStorage > Modelle > Monster > Name)
	local templates = getModelFolder("Monster")
	local template = templates and templates:FindFirstChild(monsterType)
	if template then
		attachVisual(main, template, s * 1.4)
		topY = 0.75
	else
		topY = buildMonsterBody(model, main, info, monsterType, kind)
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
	local top = s * (topY + 0.25)
	makeBillboard(main, title, nameColor, top + (isBig and 5 or 2.6), isBig and 320 or 160, isBig and 50 or 30)
	addHPBar(main, isBig and 280 or 130, isBig and 34 or 20, top + (isBig and 2 or 1), isBig and Color3.fromRGB(255, 90, 90) or Color3.fromRGB(255, 120, 120))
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

-- Kleiner weisser Blitz, wenn ein Monster getroffen wird
local function hitFlash(model)
	if model:FindFirstChild("HitFlash") then
		return
	end
	local h = Instance.new("Highlight")
	h.Name = "HitFlash"
	h.FillColor = Color3.new(1, 1, 1)
	h.FillTransparency = 0.45
	h.OutlineTransparency = 1
	h.DepthMode = Enum.HighlightDepthMode.Occluded
	h.Parent = model
	task.delay(0.12, function()
		h:Destroy()
	end)
end

-- Spieler schlaegt zu (wird vom Auto-Schlagen benutzt)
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
	local damage = getSwordDamage(player)
	RE.DamagePop:FireClient(player, main.Position + Vector3.new(0, main.Size.Y / 2, 0), damage)
	if model:GetAttribute("Kind") ~= "Crystal" then
		hitFlash(model)
	end
	damageTarget(model, damage, player)
end)

-- Schwert-Schwung: trifft alles, was VOR dem Spieler steht
local lastSwing = {}
local function swingSword(player)
	local data = PlayerData[player]
	local root = getRoot(player)
	if not data or not root then
		return false
	end
	local now = os.clock()
	if lastSwing[player] and now - lastSwing[player] < Config.SwingCooldown then
		return false
	end
	lastSwing[player] = now

	local look = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
	if look.Magnitude < 0.01 then
		look = Vector3.new(0, 0, -1)
	end
	look = look.Unit

	local hits = {}
	for _, model in ipairs(TargetFolder:GetChildren()) do
		local main = model.PrimaryPart
		if main and model:GetAttribute("IsTarget") and (model:GetAttribute("HP") or 0) > 0 then
			local offset = main.Position - root.Position
			local flat = Vector3.new(offset.X, 0, offset.Z)
			local radius = math.max(main.Size.X, main.Size.Z) / 2
			local dist = flat.Magnitude - radius
			local height = math.abs(offset.Y) - main.Size.Y / 2
			if dist <= Config.HitRange and height <= 8 then
				local facing = flat.Magnitude < 0.1 and 1 or flat.Unit:Dot(look)
				if facing > 0.15 or dist <= 2 then
					table.insert(hits, { model = model, dist = dist })
				end
			end
		end
	end
	table.sort(hits, function(a, b)
		return a.dist < b.dist
	end)

	local damage = getSwordDamage(player)
	local warned = false
	for i = 1, math.min(#hits, 4) do
		local model = hits[i].model
		if data.Zones[model:GetAttribute("Zone")] then
			local main = model.PrimaryPart
			RE.DamagePop:FireClient(player, main.Position + Vector3.new(0, main.Size.Y / 2, 0), damage)
			if model:GetAttribute("Kind") ~= "Crystal" then
				hitFlash(model)
			end
			damageTarget(model, damage, player)
		elseif not warned then
			warned = true
			notify(player, "Schalte diese Welt zuerst frei!", RED)
		end
	end
	return true
end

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
				local aggro = ((kind == "Monster") and 35 or 70) + main.Size.Y / 2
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
				local flatToTarget = targetRoot and Vector3.new(targetRoot.Position.X - pos.X, 0, targetRoot.Position.Z - pos.Z).Magnitude or math.huge
				if targetRoot and flatToTarget <= reach + 3 then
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

local RAINBOW = {
	Color3.fromRGB(255, 60, 60), Color3.fromRGB(255, 160, 40), Color3.fromRGB(255, 230, 50),
	Color3.fromRGB(80, 220, 90), Color3.fromRGB(60, 160, 255), Color3.fromRGB(170, 90, 255),
}

-- Baut ein richtiges Tier aus Teilen (vorne = -Z)
local function buildPetBody(body, pet, s)
	local look = Config.PetLooks[pet.Name] or {}
	local rarityColor = Config.Rarities[pet.Rarity].Color
	local c = look.Color or rarityColor
	local shape = look.Shape or "Quad"
	local dark = c:Lerp(Color3.new(0, 0, 0), 0.35)
	local light = c:Lerp(Color3.new(1, 1, 1), 0.45)
	local BLACK = Color3.fromRGB(20, 20, 25)
	local WHITE = Color3.new(1, 1, 1)
	local GOLD = Color3.fromRGB(255, 210, 50)
	local ORANGE = Color3.fromRGB(255, 160, 40)
	local NEON = Enum.Material.Neon
	local mat = look.Glow and Enum.Material.SmoothPlastic or Enum.Material.SmoothPlastic
	local accent = look.Glow and NEON or Enum.Material.SmoothPlastic

	local function V(x, y, z)
		return Vector3.new(x, y, z) * s
	end
	local function at(x, y, z, rx, ry, rz)
		return CFrame.new(x * s, y * s, z * s) * CFrame.Angles(math.rad(rx or 0), math.rad(ry or 0), math.rad(rz or 0))
	end
	local function add(size, offset, color, material, shape2, transparency)
		local p = makePart({
			Size = size,
			CFrame = body.CFrame * offset,
			Color = color,
			Material = material or mat,
			Shape = shape2 or Enum.PartType.Block,
			Transparency = transparency or 0,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			Parent = body,
		})
		weldTo(body, p)
		return p
	end
	-- suesse Augen mit Glanzpunkt
	local function eyes(y, z, spread, size)
		for _, side in ipairs({ -1, 1 }) do
			add(V(size, size * 1.25, 0.02), at(side * spread, y, z), BLACK, Enum.Material.SmoothPlastic)
			add(V(size * 0.4, size * 0.4, 0.02), at(side * spread + size * 0.2, y + size * 0.3, z - 0.012), WHITE, NEON)
		end
	end
	local function glow(color)
		local l = Instance.new("PointLight")
		l.Color = color
		l.Range = 10
		l.Brightness = 1.5
		l.Parent = body
	end
	local function wings(y, z, span, color, material)
		for _, side in ipairs({ -1, 1 }) do
			add(V(span, 0.04, 0.32), at(side * (0.18 + span / 2), y, z, 0, 0, side * 22), color, material)
			add(V(span * 0.7, 0.05, 0.18), at(side * (0.18 + span / 2), y + 0.06, z - 0.1, 0, 0, side * 22), color:Lerp(Color3.new(1, 1, 1), 0.25), material)
		end
	end

	if shape == "Quad" then
		local legH = look.Tall and 0.42 or (look.Low and 0.12 or 0.28)
		local bodyH = look.Low and 0.26 or 0.4
		local bodyY = look.Low and -0.15 or 0
		add(V(0.48, bodyH, look.Low and 0.85 or 0.72), at(0, bodyY, 0.05), c)
		local legTop = bodyY - bodyH / 2
		for _, side in ipairs({ -1, 1 }) do
			for _, z in ipairs({ -0.22, 0.3 }) do
				add(V(0.13, legH, 0.13), at(side * (look.Low and 0.26 or 0.16), legTop - legH / 2 + 0.02, z), look.Low and c or dark)
			end
		end
		-- Kopf
		local headY, headZ = bodyY + 0.26, -0.42
		if look.Tall then
			add(V(0.18, 0.34, 0.18), at(0, bodyY + 0.3, -0.33, -25, 0, 0), c)
			headY, headZ = bodyY + 0.5, -0.48
		elseif look.Low then
			headY, headZ = bodyY + 0.05, -0.52
		end
		local headSize = look.Low and 0.3 or 0.36
		add(V(headSize, headSize * 0.95, headSize), at(0, headY, headZ), c)
		local face = headZ - headSize / 2
		eyes(headY + 0.05, face - 0.01, headSize * 0.26, 0.065)
		if look.Snout then
			add(V(0.2, 0.13, 0.12), at(0, headY - 0.08, face - 0.06), light)
			add(V(0.08, 0.05, 0.03), at(0, headY - 0.04, face - 0.125), BLACK)
		else
			add(V(0.06, 0.04, 0.02), at(0, headY - 0.06, face - 0.01), Color3.fromRGB(255, 130, 160))
		end
		if look.Whiskers then
			for _, side in ipairs({ -1, 1 }) do
				add(V(0.22, 0.015, 0.015), at(side * 0.16, headY - 0.06, face - 0.02, 0, 0, side * 8), WHITE)
			end
		end
		-- Ohren
		local ears = look.Ears
		for _, side in ipairs({ -1, 1 }) do
			if ears == "Spitz" then
				add(V(0.1, 0.16, 0.06), at(side * 0.12, headY + headSize / 2 + 0.06, headZ + 0.04, 0, 0, -side * 15), c)
				add(V(0.05, 0.09, 0.02), at(side * 0.12, headY + headSize / 2 + 0.05, headZ + 0.005, 0, 0, -side * 15), Color3.fromRGB(255, 160, 180))
			elseif ears == "Gross" then
				add(V(0.16, 0.3, 0.05), at(side * 0.15, headY + headSize / 2 + 0.12, headZ + 0.04, 0, 0, -side * 22), c)
				add(V(0.09, 0.2, 0.02), at(side * 0.15, headY + headSize / 2 + 0.11, headZ + 0.01, 0, 0, -side * 22), Color3.fromRGB(255, 180, 190))
			elseif ears == "Lang" then
				add(V(0.08, 0.26, 0.15), at(side * (headSize / 2 + 0.03), headY - 0.02, headZ + 0.03, 0, 0, side * 8), dark)
			elseif ears == "Rund" then
				add(V(0.12, 0.12, 0.06), at(side * 0.13, headY + headSize / 2 + 0.03, headZ + 0.04), c, nil, Enum.PartType.Ball)
			elseif ears == "Klein" then
				add(V(0.07, 0.09, 0.05), at(side * 0.13, headY + headSize / 2 + 0.03, headZ + 0.04, 0, 0, -side * 25), c)
			end
		end
		-- Schwanz
		if look.Tail == "Kurz" then
			add(V(0.1, 0.1, 0.14), at(0, bodyY + 0.12, 0.46), c)
		elseif look.Tail == "Lang" then
			if look.Rainbow then
				for i, col in ipairs(RAINBOW) do
					add(V(0.05, 0.05, 0.5), at((i - 3.5) * 0.035, bodyY + 0.02 - i * 0.012, 0.65, 25, 0, 0), col, NEON)
				end
			else
				add(V(0.07, 0.07, 0.55), at(0, bodyY + 0.08, 0.66, look.Low and 0 or -20, 0, 0), look.Low and c or dark)
			end
		elseif look.Tail == "Buschig" then
			add(V(0.2, 0.2, 0.42), at(0, bodyY + 0.16, 0.58, -25, 0, 0), c)
			add(V(0.21, 0.21, 0.12), at(0, bodyY + 0.3, 0.8, -25, 0, 0), look.TailTip or light)
		end
		if look.Hump then
			add(V(0.3, 0.2, 0.3), at(0, bodyY + 0.28, 0.08), c)
		end
		if look.Spots then
			for _, p in ipairs({ { -0.1, 0.1 }, { 0.12, -0.1 }, { 0.05, 0.3 } }) do
				add(V(0.1, 0.02, 0.1), at(p[1], bodyY + bodyH / 2 + 0.005, p[2]), BLACK)
			end
		end
		if look.Horn then
			if look.Rainbow then
				-- Einhorn: ein goldenes Horn
				add(V(0.07, 0.32, 0.07), at(0, headY + headSize / 2 + 0.13, headZ - 0.08, -25, 0, 0), GOLD, NEON)
				add(V(0.05, 0.12, 0.05), at(0, headY + headSize / 2 + 0.3, headZ - 0.16, -25, 0, 0), WHITE, NEON)
			else
				for _, side in ipairs({ -1, 1 }) do
					add(V(0.06, 0.18, 0.06), at(side * 0.1, headY + headSize / 2 + 0.07, headZ, 20, 0, -side * 20), Color3.fromRGB(255, 120, 40), NEON)
				end
			end
		end
		if look.Antlers then
			for _, side in ipairs({ -1, 1 }) do
				add(V(0.05, 0.3, 0.05), at(side * 0.12, headY + headSize / 2 + 0.13, headZ + 0.02, 0, 0, -side * 20), Color3.fromRGB(120, 80, 40))
				add(V(0.05, 0.15, 0.05), at(side * 0.22, headY + headSize / 2 + 0.2, headZ, 0, 0, -side * 65), Color3.fromRGB(120, 80, 40))
			end
		end
		if look.Mane then
			if look.Rainbow then
				for i, col in ipairs(RAINBOW) do
					add(V(0.07, 0.12, 0.1), at(0, headY + headSize / 2 - i * 0.07, headZ + headSize / 2 + i * 0.03, -20, 0, 0), col, NEON)
				end
			else
				add(V(headSize + 0.16, headSize + 0.12, 0.12), at(0, headY, headZ + 0.1), dark)
			end
		end
		if look.Crown then
			add(V(0.22, 0.06, 0.22), at(0, headY + headSize / 2 + 0.03, headZ), GOLD, NEON)
		end
	elseif shape == "Bird" then
		local upright = look.Upright
		add(V(0.46, upright and 0.62 or 0.46, 0.46), at(0, 0, 0), c)
		add(V(0.3, upright and 0.42 or 0.3, 0.02), at(0, -0.04, -0.235), look.Belly or light)
		local headY = upright and 0.33 or 0.34
		add(V(0.34, 0.32, 0.34), at(0, headY + (upright and 0.06 or 0), -0.06), c)
		local face = -0.23
		eyes(headY + 0.1, face - 0.005, 0.08, 0.06)
		add(V(0.1, 0.07, 0.16), at(0, headY + 0.02, face - 0.07), ORANGE)
		for _, side in ipairs({ -1, 1 }) do
			add(V(0.1, 0.05, 0.16), at(side * 0.1, upright and -0.33 or -0.25, -0.04), ORANGE)
		end
		if look.Wings then
			wings(0.12, 0.05, 0.5, c, accent)
			for i = -1, 1 do
				add(V(0.04, 0.16, 0.04), at(i * 0.06, headY + 0.25, -0.04, 15, 0, i * 20), look.Glow and light or c, accent)
			end
		else
			for _, side in ipairs({ -1, 1 }) do
				add(V(0.06, 0.36, 0.28), at(side * 0.26, -0.02, 0.02, 0, 0, side * 10), dark)
			end
		end
		add(V(0.28, 0.05, 0.3), at(0, 0, 0.32, -25, 0, 0), dark, accent)
	elseif shape == "Seal" then
		add(V(0.45, 0.35, 0.8), at(0, -0.1, 0.05), c)
		add(V(0.36, 0.32, 0.34), at(0, 0.12, -0.42), c)
		eyes(0.18, -0.595, 0.09, 0.065)
		add(V(0.18, 0.1, 0.06), at(0, 0.07, -0.62), light)
		add(V(0.07, 0.05, 0.03), at(0, 0.1, -0.655), BLACK)
		for _, side in ipairs({ -1, 1 }) do
			add(V(0.22, 0.015, 0.015), at(side * 0.14, 0.06, -0.64, 0, 0, side * 8), WHITE)
			add(V(0.26, 0.05, 0.16), at(side * 0.3, -0.24, -0.18, 0, 0, -side * 15), dark)
		end
		add(V(0.36, 0.05, 0.16), at(0, -0.2, 0.52), dark)
	elseif shape == "Golem" then
		for _, side in ipairs({ -1, 1 }) do
			add(V(0.16, 0.22, 0.18), at(side * 0.12, -0.3, 0), c)
			add(V(0.14, 0.4, 0.16), at(side * 0.32, -0.04, 0, 0, 0, side * 10), c)
		end
		add(V(0.48, 0.42, 0.36), at(0, 0, 0), c)
		add(V(0.36, 0.34, 0.34), at(0, 0.36, -0.02), c)
		add(V(0.26, 0.22, 0.02), at(0, 0.34, -0.19), Color3.fromRGB(120, 140, 170))
		eyes(0.38, -0.205, 0.06, 0.055)
		add(V(0.08, 0.03, 0.02), at(0, 0.29, -0.205), BLACK)
		if look.Horn then
			for _, side in ipairs({ -1, 1 }) do
				add(V(0.06, 0.16, 0.06), at(side * 0.14, 0.58, -0.02, 0, 0, -side * 25), Color3.fromRGB(235, 225, 200))
			end
		end
	elseif shape == "Geist" then
		add(V(0.55, 0.55, 0.55), at(0, 0.08, 0), c, NEON, Enum.PartType.Ball, 0.2)
		add(V(0.38, 0.38, 0.38), at(0, -0.18, 0.08), c, NEON, Enum.PartType.Ball, 0.3)
		add(V(0.22, 0.22, 0.22), at(0, -0.34, 0.18), c, NEON, Enum.PartType.Ball, 0.45)
		eyes(0.12, -0.265, 0.09, 0.07)
		add(V(0.08, 0.04, 0.02), at(0, 0.0, -0.27), BLACK)
		if look.Antlers then
			for _, side in ipairs({ -1, 1 }) do
				add(V(0.04, 0.26, 0.04), at(side * 0.13, 0.42, 0, 0, 0, -side * 20), light, NEON)
				add(V(0.04, 0.13, 0.04), at(side * 0.21, 0.48, 0, 0, 0, -side * 65), light, NEON)
			end
		end
	elseif shape == "Bug" then
		add(V(0.5, 0.28, 0.6), at(0, -0.02, 0.05), c)
		add(V(0.02, 0.29, 0.6), at(0, -0.015, 0.05), ORANGE, NEON)
		add(V(0.3, 0.2, 0.2), at(0, -0.06, -0.33), BLACK)
		eyes(-0.02, -0.435, 0.08, 0.05)
		for _, side in ipairs({ -1, 1 }) do
			for _, z in ipairs({ -0.15, 0.05, 0.25 }) do
				add(V(0.25, 0.04, 0.04), at(side * 0.3, -0.18, z, 0, 0, -side * 30), BLACK)
			end
			add(V(0.03, 0.2, 0.03), at(side * 0.08, 0.1, -0.42, -30, 0, -side * 20), BLACK)
		end
		for _, p in ipairs({ { -0.12, -0.1 }, { 0.12, 0.12 }, { -0.1, 0.22 } }) do
			add(V(0.1, 0.02, 0.1), at(p[1], 0.125, p[2]), ORANGE, NEON)
		end
	else -- Dragon
		add(V(0.42, 0.38, 0.62), at(0, -0.02, 0.05), c)
		add(V(0.3, 0.03, 0.5), at(0, -0.21, 0.05), look.Glow and light or light, accent)
		for _, side in ipairs({ -1, 1 }) do
			for _, z in ipairs({ -0.15, 0.25 }) do
				add(V(0.12, 0.22, 0.12), at(side * 0.15, -0.28, z), dark)
			end
		end
		add(V(0.18, 0.28, 0.18), at(0, 0.2, -0.3, -30, 0, 0), c)
		add(V(0.3, 0.26, 0.32), at(0, 0.38, -0.44), c)
		add(V(0.22, 0.14, 0.18), at(0, 0.32, -0.66), c)
		eyes(0.44, -0.605, 0.09, 0.06)
		add(V(0.05, 0.03, 0.02), at(-0.05, 0.34, -0.755), BLACK)
		add(V(0.05, 0.03, 0.02), at(0.05, 0.34, -0.755), BLACK)
		for _, side in ipairs({ -1, 1 }) do
			add(V(0.06, 0.22, 0.06), at(side * 0.1, 0.58, -0.38, 30, 0, -side * 15), Color3.fromRGB(240, 230, 210))
		end
		wings(0.22, 0.05, 0.55, look.Glow and light or dark, accent)
		add(V(0.12, 0.12, 0.4), at(0, -0.05, 0.52, -15, 0, 0), c)
		add(V(0.08, 0.08, 0.3), at(0, 0.02, 0.82, -25, 0, 0), c)
		add(V(0.04, 0.16, 0.16), at(0, 0.08, 0.98, 45, 0, 0), light, NEON)
		for i = 0, 2 do
			add(V(0.04, 0.12, 0.1), at(0, 0.2, -0.1 + i * 0.16, 25, 0, 0), light, NEON)
		end
	end

	if look.Glow or look.Rainbow then
		glow(look.Rainbow and Color3.fromRGB(255, 200, 255) or c)
	end
end

local function createPetModel(player, pet, id)
	local rarityColor = Config.Rarities[pet.Rarity].Color
	local look = Config.PetLooks[pet.Name] or {}
	local s = look.Big and 3.2 or 2.5
	local body = makePart({
		Name = "Pet_" .. id,
		Size = Vector3.new(s * 0.6, s * 0.6, s * 0.6),
		Transparency = 1,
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
		local visual = attachVisual(body, template, s * 1.2)
		visual.Parent = body
		for _, d in ipairs(visual:GetDescendants()) do
			if d:IsA("BasePart") then
				d.CanQuery = false
			end
		end
	else
		buildPetBody(body, pet, s)
	end
	if pet.Rarity == "Admin" or Config.Rarities[pet.Rarity].Order >= 5 then
		local sp = Instance.new("Sparkles")
		sp.SparkleColor = rarityColor
		sp.Parent = body
	end
	makeBillboard(body, pet.Name, rarityColor, s * 0.75 + 0.8, 140, 24)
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
	local backpack = player:FindFirstChildOfClass("Backpack")
	-- alte Schwerter entfernen
	for _, container in ipairs({ char, backpack }) do
		if container then
			for _, t in ipairs(container:GetChildren()) do
				if t:GetAttribute("GameSword") or t.Name == "SwordVisual" then
					t:Destroy()
				end
			end
		end
	end
	local item = data.EquippedSword and data.Swords[data.EquippedSword]
	if not item then
		return
	end
	local sword = Config.GetSword(item.Name)
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not sword or not hum or hum.Health <= 0 then
		return
	end

	local function finishParts(root)
		for _, d in ipairs(root:GetDescendants()) do
			if d:IsA("BasePart") then
				d.Anchored = false
				d.CanCollide = false
				d.CanQuery = false
				d.CanTouch = false
				d.Massless = true
			end
		end
	end

	local tool = nil
	local templates = getModelFolder("Schwerter")
	local template = templates and templates:FindFirstChild(sword.Name)

	-- 1) Toolbox-Tool: so benutzen, wie es ist (Skripte werden geloescht)
	if template and template:IsA("Tool") and template:FindFirstChild("Handle") then
		tool = template:Clone()
		sanitize(tool)
		finishParts(tool)
	end

	if not tool then
		tool = Instance.new("Tool")
		tool.Grip = CFrame.new()
		local handle = Instance.new("Part")
		handle.Name = "Handle"
		handle.Size = Vector3.new(0.3, 1.1, 0.3)
		handle.Color = Color3.fromRGB(60, 40, 25)
		handle.Material = Enum.Material.Fabric
		handle.CFrame = CFrame.new(0, 500, 0)
		handle.Parent = tool

		local function weldToHandle(p)
			p.Parent = tool
			local w = Instance.new("WeldConstraint")
			w.Part0 = handle
			w.Part1 = p
			w.Parent = p
		end

		if template then
			-- 2) Toolbox-Modell: an den Griff haengen
			handle.Transparency = 1
			local model = cloneAsModel(template)
			scaleModelTo(model, 5)
			local cf = model:GetBoundingBox()
			model:PivotTo(handle.CFrame * CFrame.new(0, 2, 0) * cf:ToObjectSpace(model:GetPivot()))
			for _, d in ipairs(model:GetDescendants()) do
				if d:IsA("BasePart") then
					local w = Instance.new("WeldConstraint")
					w.Part0 = handle
					w.Part1 = d
					w.Parent = d
				end
			end
			model.Parent = tool
		else
			-- 3) Schwert aus Bloecken: Knauf, Parierstange, Klinge und Spitze
			local rarity = Config.Rarities[sword.Rarity]
			local shiny = rarity.Order >= 3
			local bladeMat = shiny and Enum.Material.Neon or Enum.Material.Metal
			local function piece(size, offset, color, material, shape)
				local p = Instance.new("Part")
				p.Shape = shape or Enum.PartType.Block
				p.Size = size
				p.CFrame = handle.CFrame * offset
				p.Color = color
				p.Material = material
				weldToHandle(p)
				return p
			end
			piece(Vector3.new(0.45, 0.45, 0.45), CFrame.new(0, -0.65, 0), rarity.Color, Enum.Material.Neon, Enum.PartType.Ball)
			piece(Vector3.new(1.6, 0.25, 0.4), CFrame.new(0, 0.65, 0), Color3.fromRGB(255, 205, 60), Enum.Material.Metal)
			local blade = piece(Vector3.new(0.45, 3.4, 0.14), CFrame.new(0, 2.5, 0), sword.Color, bladeMat)
			piece(Vector3.new(0.1, 3.2, 0.16), CFrame.new(0, 2.5, 0), sword.Color:Lerp(Color3.new(1, 1, 1), 0.5), bladeMat)
			local tip = Instance.new("WedgePart")
			tip.Size = Vector3.new(0.14, 0.7, 0.22)
			tip.CFrame = handle.CFrame * CFrame.new(0, 4.55, 0.11) * CFrame.Angles(0, math.rad(90), 0)
			tip.Color = sword.Color
			tip.Material = bladeMat
			weldToHandle(tip)
			if shiny then
				local light = Instance.new("PointLight")
				light.Color = sword.Color
				light.Range = 8
				light.Brightness = 1.5
				light.Parent = blade
				local trail0 = Instance.new("Attachment")
				trail0.Position = Vector3.new(0, -1.5, 0)
				trail0.Parent = blade
				local trail1 = Instance.new("Attachment")
				trail1.Position = Vector3.new(0, 1.7, 0)
				trail1.Parent = blade
				local trail = Instance.new("Trail")
				trail.Attachment0 = trail0
				trail.Attachment1 = trail1
				trail.Color = ColorSequence.new(sword.Color)
				trail.Transparency = NumberSequence.new(0.3, 1)
				trail.Lifetime = 0.2
				trail.LightEmission = 1
				trail.Parent = blade
			end
		end
		finishParts(tool)
	end

	tool.Name = sword.Name
	tool.ToolTip = sword.Name .. " (" .. Config.FormatNumber(sword.Damage) .. " Schaden)"
	tool.CanBeDropped = false
	tool.RequiresHandle = true
	tool:SetAttribute("GameSword", true)

	local handle = tool:FindFirstChild("Handle")
	local sound = Instance.new("Sound")
	sound.Name = "SlashSound"
	sound.SoundId = "rbxasset://sounds/swordslash.wav"
	sound.Volume = 0.6
	sound.Parent = handle

	tool.Activated:Connect(function()
		if tool.Parent ~= player.Character then
			return
		end
		if swingSword(player) then
			-- Schwung-Animation (wie beim klassischen Roblox-Schwert)
			local anim = Instance.new("StringValue")
			anim.Name = "toolanim"
			anim.Value = "Slash"
			anim.Parent = tool
			sound:Play()
		end
	end)

	tool.Parent = backpack or char
	hum:EquipTool(tool)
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
	RE.BigMessage:FireAllClients("ADMIN ABUSE STARTET JETZT!", admin and admin.Name or "Admin", admin and admin.UserId or 0)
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
	RE.BigMessage:FireAllClients("ADMIN ABUSE in " .. seconds .. " Sekunden! Bleibt online!", admin.Name, admin.UserId)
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
		Size = 30,
		Look = "Golem",
		Color = Color3.fromRGB(255, 80, 255),
	}
	createMonster(zone.Name, "Admin-Titan", ZoneCenters[zone.Name] + Vector3.new(0, 0, -60), "MegaBoss", info)
	RE.BigMessage:FireAllClients("ADMIN-TITAN in " .. zone.Name .. "! Alle zusammen angreifen!", admin.Name, admin.UserId)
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
		RE.BigMessage:FireAllClients(filtered, admin.Name, admin.UserId)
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
	notify(player, "Willkommen bei " .. Config.GameName .. "! Klicke oder tippe, um dein Schwert zu schwingen!", Color3.new(1, 1, 1))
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
]======])
local bp = workspace:FindFirstChild("Baseplate")
if bp then bp:Destroy() end
print("FERTIG! Pet Expedition Simulator ist installiert. Klicke jetzt auf PLAY!")
