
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
includeFile("../custom_scripts/screenplays/creature_survey_tool.lua")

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

-- Rotating boss modifiers (rolled every time a world boss spawns; hooked from screenplays/events/worldboss_*.lua)
includeFile("../custom_scripts/screenplays/boss_modifiers.lua")

-- Bounty Hunt Board (the Bounty Officer at Hydian Crossroads; needs the Hydian station, so it comes after it)
includeFile("../custom_scripts/screenplays/bounty_board.lua")
includeFile("../custom_scripts/screenplays/life_day_festival.lua")

-- Scout and Ranger Ambush Hunts (wary beasts that only a hidden, prone Scout or Ranger can get close to)
includeFile("../custom_scripts/screenplays/ambush_hunts.lua")

-- Dark Jedi Territory Claims (growing dark_jedi camps with pooled clearing rewards)
includeFile("../custom_scripts/screenplays/dark_jedi_claims.lua")

-- Galactic Season (rotating galaxy-wide themes that tune the custom features; loaded before them is not required, they ask at run time)
includeFile("../custom_scripts/screenplays/galactic_season.lua")

-- Echoes World Changes (echo sites grow as seekers find them, plus the Convergence); after the Echoes screenplays
includeFile("../custom_scripts/screenplays/echoes_world.lua")

-- Dark Jedi Invasions (timed waves against a town) and Challenge Trials (restricted boss runs at the Hydian hangar)
includeFile("../custom_scripts/screenplays/dark_jedi_invasions.lua")
includeFile("../custom_scripts/screenplays/challenge_trials.lua")

-- The Echo Depths (roguelike floors for a party, started at the Hydian hangar)
includeFile("../custom_scripts/screenplays/echo_depths.lua")
includeFile("../custom_scripts/screenplays/darklighter_estate.lua")
