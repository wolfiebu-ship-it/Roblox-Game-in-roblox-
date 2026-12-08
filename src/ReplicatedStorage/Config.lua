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
