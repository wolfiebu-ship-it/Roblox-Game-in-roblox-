-- ============================================================
--  PET EXPEDITION SIMULATOR - Config
--  (ModuleScript in ReplicatedStorage, Name: "Config")
--  Hier kannst du ganz einfach Zahlen, Pets, Welten usw. aendern!
-- ============================================================

local Config = {}

Config.GameName = "Pet Expedition Simulator"

-- Start-Werte fuer neue Spieler
Config.StartCrystals = 0

-- Abbauen
Config.MineRange = 22          -- wie nah man am Kristall sein muss (Studs)
Config.MineCooldown = 0.3      -- Sekunden zwischen zwei Klicks
Config.PetMineInterval = 1     -- Pets bauen jede Sekunde ab
Config.PetMineRange = 40       -- Pets suchen Kristalle in diesem Umkreis

-- Pets
Config.MaxEquippedPets = 4
Config.MaxPets = 80            -- maximale Pets im Inventar
Config.MaxTradePets = 8        -- maximal so viele Pets pro Trade

-- Party
Config.MaxPartySize = 4
Config.PartyBonus = 0.20       -- +20% Kristalle wenn man in einer Party ist

-- Rebirth
Config.RebirthBaseCost = 25000 -- Kosten fuer den 1. Rebirth (danach mehr)
Config.RebirthBonus = 0.5      -- jeder Rebirth gibt +50% Kristalle fuer immer

function Config.GetRebirthCost(rebirths)
	return Config.RebirthBaseCost * (rebirths + 1) * (rebirths + 1)
end

-- Riesenkristall-Event (am besten mit der Party abbauen!)
Config.GiantInterval = 90      -- alle X Sekunden erscheint ein Riesenkristall
Config.GiantLifetime = 120     -- so lange bleibt er, bevor er verschwindet

-- Seltenheiten (Farbe + Reihenfolge)
Config.Rarities = {
	Normal    = { Color = Color3.fromRGB(200, 200, 200), Order = 1 },
	Selten    = { Color = Color3.fromRGB(80, 170, 255),  Order = 2 },
	Episch    = { Color = Color3.fromRGB(180, 90, 255),  Order = 3 },
	Legendaer = { Color = Color3.fromRGB(255, 200, 40),  Order = 4 },
	Mythisch  = { Color = Color3.fromRGB(255, 60, 120),  Order = 5 },
}

-- Spitzhacken: Power = Abbau-Schaden pro Klick
Config.Pickaxes = {
	{ Name = "Holzhacke",     Price = 0,       Power = 1 },
	{ Name = "Steinhacke",    Price = 150,     Power = 3 },
	{ Name = "Eisenhacke",    Price = 1200,    Power = 10 },
	{ Name = "Goldhacke",     Price = 8000,    Power = 35 },
	{ Name = "Diamanthacke",  Price = 60000,   Power = 120 },
	{ Name = "Lavahacke",     Price = 400000,  Power = 450 },
	{ Name = "Sternenhacke",  Price = 3000000, Power = 2000 },
}

function Config.GetPickaxe(name)
	for index, p in ipairs(Config.Pickaxes) do
		if p.Name == name then
			return p, index
		end
	end
	return Config.Pickaxes[1], 1
end

-- Kristall-Arten: HP = wie viel man abbauen muss, Reward = Kristalle
Config.Crystals = {
	Moosstein     = { HP = 5,     Reward = 2,     Color = Color3.fromRGB(90, 200, 90),   Size = 3 },
	Waldkristall  = { HP = 15,    Reward = 6,     Color = Color3.fromRGB(40, 255, 120),  Size = 4 },
	Sandstein     = { HP = 60,    Reward = 25,    Color = Color3.fromRGB(230, 190, 100), Size = 3.5 },
	Bernstein     = { HP = 150,   Reward = 60,    Color = Color3.fromRGB(255, 150, 30),  Size = 4.5 },
	Eiskristall   = { HP = 500,   Reward = 200,   Color = Color3.fromRGB(150, 230, 255), Size = 4 },
	Saphir        = { HP = 1200,  Reward = 480,   Color = Color3.fromRGB(40, 90, 255),   Size = 5 },
	Magmastein    = { HP = 4000,  Reward = 1500,  Color = Color3.fromRGB(255, 80, 20),   Size = 4.5 },
	Rubin         = { HP = 10000, Reward = 4000,  Color = Color3.fromRGB(230, 20, 60),   Size = 5.5 },
}

-- Welten. Price = Preis zum Freischalten (die vorige Welt muss offen sein)
Config.Zones = {
	{ Name = "Wald",   Price = 0,      Ground = Color3.fromRGB(70, 150, 60),   Decor = Color3.fromRGB(40, 110, 40),   Crystals = { "Moosstein", "Waldkristall" }, Egg = "Waldei",    GiantReward = 1500 },
	{ Name = "Wueste", Price = 2500,   Ground = Color3.fromRGB(230, 200, 120), Decor = Color3.fromRGB(90, 160, 70),   Crystals = { "Sandstein", "Bernstein" },    Egg = "Wuestenei", GiantReward = 15000 },
	{ Name = "Eis",    Price = 30000,  Ground = Color3.fromRGB(220, 240, 255), Decor = Color3.fromRGB(180, 220, 255), Crystals = { "Eiskristall", "Saphir" },    Egg = "Eisei",     GiantReward = 120000 },
	{ Name = "Vulkan", Price = 250000, Ground = Color3.fromRGB(60, 40, 40),    Decor = Color3.fromRGB(255, 90, 20),   Crystals = { "Magmastein", "Rubin" },       Egg = "Vulkanei",  GiantReward = 900000 },
}
Config.CrystalsPerZone = 14
Config.ZoneSize = 200          -- Groesse jeder Welt (Studs)
Config.ZoneSpacing = 400       -- Abstand zwischen den Welten

function Config.GetZone(name)
	for index, zone in ipairs(Config.Zones) do
		if zone.Name == name then
			return zone, index
		end
	end
	return nil, nil
end

-- Eier: Price = Kosten, Pets = moegliche Pets (Chance in %, zusammen 100)
-- Power = so viel baut das Pet pro Sekunde ab
Config.Eggs = {
	Waldei = {
		Zone = "Wald", Price = 50, Color = Color3.fromRGB(120, 200, 90),
		Pets = {
			{ Name = "Hund",        Rarity = "Normal",    Power = 1,  Chance = 50 },
			{ Name = "Katze",       Rarity = "Normal",    Power = 2,  Chance = 30 },
			{ Name = "Fuchs",       Rarity = "Selten",    Power = 4,  Chance = 15 },
			{ Name = "Hirsch",      Rarity = "Episch",    Power = 9,  Chance = 4.5 },
			{ Name = "Waldgeist",   Rarity = "Legendaer", Power = 25, Chance = 0.5 },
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
