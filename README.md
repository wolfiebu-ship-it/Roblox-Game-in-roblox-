# 🥚 Pet Expedition Simulator

Ein Roblox-Simulator: Baue Kristalle ab, kaufe Eier, schlüpfe Pets, erkunde Welten und spiele mit deinen Freunden in einer Party. Pets kannst du auch tauschen.

## ✨ Was kann das Spiel?

| Feature | Beschreibung |
|---|---|
| 💎 **Kristalle abbauen** | Klicke auf Kristalle, um sie abzubauen. Mit dem **Auto**-Button geht es auch automatisch. |
| 🥚 **Eier & Pets** | An jedem Eier-Stand kaufst du mit **E** ein Ei. Pets haben die Seltenheiten Normal, Selten, Episch, Legendär und Mythisch. |
| 🐾 **Pets helfen** | Ausgerüstete Pets (max. 4) fliegen zu Kristallen und bauen sie mit dir ab. |
| 🌍 **4 Welten** | Wald → Wüste → Eis → Vulkan, jede mit eigenen Kristallen und Eiern. |
| ⛏️ **Spitzhacken-Shop** | 7 Spitzhacken, jede macht mehr Schaden. |
| 🔁 **Rebirth** | Du fängst von vorne an, behältst aber deine Pets und bekommst für immer mehr Kristalle. |
| 👥 **Party** | Lade bis zu 3 Freunde ein. Alle bekommen **+20 % Kristalle** und können sich zueinander teleportieren. |
| 🤝 **Trading** | Tausche Pets mit anderen. Beide müssen auf „Annehmen“ klicken. |
| 💠 **Riesenkristall-Event** | Alle 90 Sekunden erscheint ein riesiger Kristall. Jeder, der mithilft, bekommt die Belohnung. |
| 💾 **Speichern** | Dein Fortschritt wird automatisch gespeichert. |

---

## 🛠️ So kommt das Spiel in Roblox (Schritt für Schritt)

### 1. Roblox Studio öffnen
- Lade **Roblox Studio** herunter (kostenlos): https://create.roblox.com/
- Öffne es und wähle **„Baseplate“** als neue Vorlage.
- Lösche die graue **Baseplate** im **Explorer** (Rechtsklick → Delete). Das Spiel baut seine eigene Welt.

> Wenn du den **Explorer** oder das **Properties**-Fenster nicht siehst: Klicke oben auf **View** und dann auf **Explorer** und **Properties**.

### 2. Das Skript „Config“ einfügen
1. Gehe im Explorer zu **ReplicatedStorage**.
2. Klicke auf das **+** daneben und wähle **ModuleScript**.
3. Benenne es um in **`Config`** (genau so geschrieben!).
4. Lösche den Text darin und füge den Inhalt von `src/ReplicatedStorage/Config.lua` ein.

### 3. Das Server-Skript einfügen
1. Gehe zu **ServerScriptService**.
2. Klicke auf **+** und wähle **Script**.
3. Benenne es um in **`GameServer`**.
4. Füge den Inhalt von `src/ServerScriptService/GameServer.server.lua` ein.

### 4. Das Client-Skript einfügen
1. Klappe **StarterPlayer** auf und gehe zu **StarterPlayerScripts**.
2. Klicke auf **+** und wähle **LocalScript**.
3. Benenne es um in **`GameClient`**.
4. Füge den Inhalt von `src/StarterPlayerScripts/GameClient.client.lua` ein.

### 5. Speichern aktivieren
1. Speichere das Spiel: **File → Publish to Roblox** und gib ihm einen Namen.
2. Gehe zu **Home → Game Settings → Security**.
3. Schalte **„Enable Studio Access to API Services“** an.

Ohne diesen Schritt funktioniert das Spiel trotzdem, es speichert dann nur nicht.

### 6. Spielen! 🎮
- Klicke oben auf **Play** und probiere alles aus.
- **Mit Freunden testen:** Unter **Test → Clients and Servers** stellst du „2 Players“ ein und klickst auf **Start**. So kannst du Party und Trading ausprobieren.
- **Veröffentlichen:** Unter **File → Publish to Roblox** und danach auf create.roblox.com stellst du das Spiel auf **Public**. Dann können deine Freunde mitspielen.

---

## 🎛️ Selbst etwas ändern

Fast alles steht in **`Config`**. Zum Beispiel:
- **Neues Pet:** In `Config.Eggs` eine Zeile kopieren und Name, Power und Chance ändern. Die Chancen in einem Ei sollten zusammen 100 ergeben.
- **Schneller reich werden (zum Testen):** `Config.StartCrystals = 1000000`
- **Mehr Party-Bonus:** `Config.PartyBonus = 0.5` (das sind +50 %)
- **Mehr Pets gleichzeitig:** `Config.MaxEquippedPets = 6`

## 📁 Dateien

```
src/
├── ReplicatedStorage/Config.lua                  → Einstellungen (ModuleScript "Config")
├── ServerScriptService/GameServer.server.lua     → Server (Script "GameServer")
└── StarterPlayerScripts/GameClient.client.lua    → Bildschirm/Menüs (LocalScript "GameClient")
```

Profis können das Projekt auch mit **Rojo** (`default.project.json`) direkt synchronisieren.
