
-- Halloween event at Moenia, Naboo (ported from Flurry). Toggle: HALLOWEEN_EVENT_ENABLED in the file.
includeFile("../custom_scripts/screenplays/halloween/halloween_moenia.lua")
-- Coruscant / Nalhutta / Taanab NPC screenplays (ported from Flurry)
includeFile("../custom_scripts/screenplays/flurry_planets/screenplays.lua")

-- Collection / boss loot crates (Lua menu components)
includeFile("../custom_scripts/screenplays/boss_loot_crates.lua")

-- Project Phoenix custom bosses
includeFile("../custom_scripts/screenplays/phoenix_bosses.lua")

-- Echoes (custom Force Sensitive unlock, selected in managers/jedi/jedi_manager.lua)
includeFile("../custom_scripts/screenplays/echoes/echoes.lua")

-- Crafting Guild (Jack of All Trades professions; needs holocron3.tre, see tools/crafters_guild.py)
includeFile("../custom_scripts/screenplays/crafters_guild/crafters_guild.lua")

-- Camp module schematics (granted with the camp kit that needs them)
includeFile("../custom_scripts/screenplays/camp_modules.lua")

-- Account-wide village entry (one character completing the Village Elder quest opens the village to the account)
includeFile("../custom_scripts/screenplays/village_account_access.lua")

-- Elite DNA creatures: one spawn each, random 15 min - 2 hour respawn
includeFile("../custom_scripts/screenplays/elite_dna_spawns.lua")

-- Hydian Crossroads: market hub station in dungeon2 (shuttle pilots in every starport; list built by tools/hydian_starports.py)
includeFile("../custom_scripts/screenplays/hydian_crossroads/starports.lua")
includeFile("../custom_scripts/screenplays/hydian_crossroads/hydian_crossroads.lua")
-- Hydian Crossroads rare-goods auction (pool built by tools/hydian_auction_pool.py)
includeFile("../custom_scripts/screenplays/hydian_crossroads/auction_pool.lua")
includeFile("../custom_scripts/screenplays/hydian_crossroads/auction_stories.lua")
includeFile("../custom_scripts/screenplays/hydian_crossroads/auction.lua")
-- Hydian Crossroads merchant registry: who may place vendors on the station, sponsorship votes, staff controls
includeFile("../custom_scripts/screenplays/hydian_crossroads/merchants.lua")
