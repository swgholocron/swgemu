-- World bosses ported from Flurry (Draco, Giant Tomb Wraith, Mutant Acklay
-- Guardian, Carax Nightwraith, Grim Sage Soulserpent, Malevolent Gurk,
-- Meatlump King, Nightsister Tamer).
includeFile("worldboss/serverobjects.lua")

-- Halloween event creatures + outfits (ported from Flurry)
includeFile("../custom_scripts/mobile/halloween/serverobjects.lua")

-- Taanab / Nalhutta / Mustafar creatures, lairs and world spawn groups (ported from Flurry)
includeFile("../custom_scripts/mobile/flurry_planets/serverobjects.lua")

-- Custom bosses ported from Project Phoenix
includeFile("../custom_scripts/mobile/phoenix_bosses/serverobjects.lua")

-- Echoes NPCs and conversations
includeFile("../custom_scripts/mobile/echoes/serverobjects.lua")

-- Crafting Guild trainers and recruiter
includeFile("../custom_scripts/mobile/crafters_guild/conversations.lua")
includeFile("../custom_scripts/mobile/crafters_guild/npcs.lua")

-- Mandalorian Invasion on Lok: these death watch bunker templates are not loaded by the stock include list
includeFile("dungeon/death_watch_bunker/mandalorian_kandoalor.lua")
includeFile("dungeon/death_watch_bunker/mandalorian_ruusalor.lua")
includeFile("dungeon/death_watch_bunker/mandalorian_aloruus.lua")
includeFile("dungeon/death_watch_bunker/mandalorian_aliitalor.lua")
includeFile("dathomir/booba_fett.lua")
