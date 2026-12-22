--Copyright (C) 2007 <SWGEmu>

--This File is part of Core3.

--This program is free software; you can redistribute
--it and/or modify it under the terms of the GNU Lesser
--General Public License as published by the Free Software
--Foundation; either version 2 of the License,
--or (at your option) any later version.

--This program is distributed in the hope that it will be useful,
--but WITHOUT ANY WARRANTY; without even the implied warranty of
--MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
--See the GNU Lesser General Public License for
--more details.

--You should have received a copy of the GNU Lesser General
--Public License along with this program; if not, write to
--the Free Software Foundation, Inc., 51 Franklin St, Fifth Floor, Boston, MA 02110-1301 USA

--Linking Engine3 statically or dynamically with other modules
--is making a combined work based on Engine3.
--Thus, the terms and conditions of the GNU Lesser General Public License
--cover the whole combination.

--In addition, as a special exception, the copyright holders of Engine3
--give you permission to combine Engine3 program with free software
--programs or libraries that are released under the GNU LGPL and with
--code included in the standard release of Core3 under the GNU LGPL
--license (or modified versions of such code, with unchanged license).
--You may copy and distribute such a system following the terms of the
--GNU LGPL for Engine3 and the licenses of the other code concerned,
--provided that you include the source code of that other code when
--and as the GNU LGPL requires distribution of source code.

--Note that people who make modified versions of Engine3 are not obligated
--to grant this special exception for their modified versions;
--it is their choice whether to do so. The GNU Lesser General Public License
--gives permission to release a modified version without this exception;
--this exception also makes it possible to release a modified version
--which carries forward this exception.
-- Core3 Config File
-- 0 = false, 1 = true

-- Live and Test share this file but sit behind one public IP, so each needs its own ports.
-- The machine with hostname Project-Holocron is Live on the standard ports; any other machine runs as Test on +100.
-- The zone port is not set here: it comes from the galaxy table in that machine's own database.
local hostFile = io.open("/etc/hostname", "r")
local HOSTNAME = hostFile and hostFile:read("*l") or ""
if hostFile then hostFile:close() end
local IS_LIVE = HOSTNAME == "Project-Holocron"

Core3 = {
	------Server Make Options------
	MakeLogin = 1,
	MakeZone = 1,
	MakePing = 1,
	MakeStatus = 1,
	MakeWeb = 0,

	------ORB Server Config------
	ORB = "",
	ORBPort = 44419,

	------Main Database Config------
	DBHost = "127.0.0.1",
	DBPort = 3306,
	DBName = "swgemu",
	DBUser = "swgemu",
	DBPass = "123456",
	DBInstances = 2,
	DBSecret = "swgemus3cr37!", -- Change this! This value should be unique and of reasonable length.

	------Login Server Config------
	LoginPort = IS_LIVE and 44453 or 44553,
	LoginProcessingThreads = 1,
	LoginAllowedConnections = 3000,
	LoginRequiredVersion = "20050408-18:00",

	------Mantis Database Config------
	MantisHost = "127.0.0.1",
	MantisPort = 3306,
	MantisName = "swgemu",
	MantisUser = "swgemu",
	MantisPass = "123456",
	MantisPrfx = "mantis_", -- The prefix for your mantis tables.

	------Metrics Server Config------
	MetricsHost = "localhost",
	MetricsPort = 8125,
	MetricsPrefix = "",

	------Ping Server Config------
	PingPort = IS_LIVE and 44462 or 44562,
	PingAllowedConnections = 3000,

	------Zone Server config------
	ZoneProcessingThreads = 10,
	ZoneAllowedConnections = 30000,
	ZoneGalaxyID = 2, --The actual zone server's galaxyID. Should coordinate with your login server.

	------Player Creation Manager Config------
	PlayerCreationManager = {
		MaxCharactersPerGalaxy = 15, -- Max characters allowed per account on this galaxy.
	},

	------TRE Manager Config------
	TreManager = {
		-- Rebuild the server's string database (skill names, descriptions, ...) from the TRE files on every start.
		-- Needed while holocron3.tre (Crafting Guild) is changing; without it new names show as %TO in trainer text.
		ReloadStrings = true,
	},

	------Player Manager Config------
	PlayerManager = {
		GalaxyWideGrouping = true, -- Allow /invite, /uninvite, and group leadership across planets, not just same-zone.
	},

	-------- GROUND ZONES -------
	ZonesEnabled = {

	"corellia",
	"coruscant",
	"dantooine",
	"dathomir",
	"dungeon1",
	"dungeon2",
	"endor",
	"hoth",
	"kashyyyk",
	"lok",
	"naboo",
	"nalhutta",
	"rori",
	"taanab",
	"talus",
	"tatooine",
	"tutorial",
	"yavin4"
	-------- TEST ZONES -------
	--"09",
	--"10",
	--"11",
	--"character_farm",
	--"cinco_city_test_m5",
	--"creature_test",
	--"endor_asommers",
	--"floratest",
	--"godclient_test",
	--"otoh_gunga",
	--"rivertest",
	--"runtimerules",
	--"simple",
	--"taanab",
	--"test_wearables",
	--"umbra",
	--"watertabletest",
	},
	-------- SPACE ZONES -------
	SpaceZonesEnabled = {
		"space_corellia",
		"space_dantooine",
		"space_dathomir",
		"space_endor",
		"space_heavy1",
		"space_light1",
		"space_lok",
		"space_naboo",
		"space_tatooine",
		"space_yavin4"
		---- TEST ZONES ----
		--"space_09",
		--"space_corellia_2",
		--"space_env",
		--"space_halos",
		--"space_naboo_2",
		--"space_tatooine_2",
	},

	------TRE config------
	TrePath = (os.getenv("HOME") or "/home/sygnum") .. "/Projects/swgemu/TRE/", -- follows the user running core3
	TreFiles = {
		-- Crafting Guild test archive (tools/crafters_guild.py). Must stay first: the first archive holding a file wins.
		-- Remove this line to switch the Crafting Guild off.
		"holocron3.tre",
		"holocron.tre",
		"species.tre",
		"mtg_patch_001_appearance_01.tre",
		"mtg_patch_002_appearance_02.tre",
		"mtg_patch_003_appearance_03.tre",
		"mtg_patch_004_appearance_04.tre",
		"mtg_patch_005_texture_01.tre",
		"mtg_patch_006_texture_02.tre",
		"mtg_patch_007_texture_03.tre",
		"mtg_patch_008_texture_04.tre",
		"mtg_patch_009_Shader_01.tre",
		"mtg_patch_010_object_01.tre",
		"mtg_patch_011_files_01.tre",
		"mtg_patch_012_configurable_01.tre",
		"mtg_patch_013_configurable_02.tre",
		"mtg_patch_014.tre",
		"mtg_patch_015.tre",
		"mtg_patch_016.tre",
		"mtg_patch_017.tre",
		"mtg_patch_018.tre",
		"mtg_patch_019.tre",
		"mtg_patch_021.tre",
		"mtg_patch_022.tre",
		"mtg_patch_023.tre",
		"mtg_planets.tre",
		"holocron2.tre"
	},

	------Status Server Config------
	StatusPort = IS_LIVE and 44455 or 44555,
	StatusAllowedConnections = 500,
	StatusInterval = 30, -- interval to check if zone is locked up (in seconds)

	------Web Server Config------
	WebPorts = 44460, -- Can be multiple ports 44460,44461
	WebAccessLog = "../log/webaccess.log",
	WebErrorLog = "../log/weberror.log",
	WebSessionTimeout = 600, -- Length that inactive web sessions expire

	------Logging Config------
	LogFile = "log/core3.log",
	LogFileLevel = 4, -- -1 NONE, 0 FATAL, 1 ERROR, 2 WARNING, 3 LOG, 4 INFO, 5 DEBUG
	LogJSON = 0, -- global log output in JSON format
	LogSync = 0, -- flush global log file after each write
	LuaLogJSON = 0,
	PathfinderLogJSON = 0,
	PlayerLogLevel = 4, -- -1 NONE, 0 FATAL, 1 ERROR, 2 WARNING, 3 LOG, 4 INFO, 5 DEBUG
	MaxLogLines = 1000000, -- how often to rotate log (currently only log/player.log rotates)

	------REST Server Config------
	RESTServerPort = 0,

	------Account Config------
	InactiveAccountTitle = "Account Disabled",
	InactiveAccountText = "The server administrators have disabled your account.",

	------Character Config------
	CleanupMailCount = 25000,
	DeleteCharacters = 10, -- How often in minutes to purge deleted characters

	------Extra Config ------
	MaxNavMeshJobs = 6,
	MaxAuctionSearchJobs = 1,
	DumpObjFiles = 1,
	ProgressMonitors = "true",
	UnloadContainers = 1, -- Whether to unload container contents from RAM after the container hasn't been accessed for a time

	------Server Config------
	-- Test (any machine but Project-Holocron): Character Builder on, Medical Services off. Live: the other way round.
	CharacterBuilderEnabled = IS_LIVE and "false" or "true",
	-- Medical Services terminals (the Dathomir shuttleport terminal's menu) at every Character Builder spot, for low population
	-- periods. Players get the Character Builder buffs capped at 1500 (GMs included). Ignored at a spot that already has a
	-- Character Builder.
	LowPopBuffEnabled = IS_LIVE and "true" or "false",
	AutoReg = 1,

	------Custom Content (Project Holocron features)------
	-- Master switch for everything below. "false" turns all custom content off, whatever the individual switches say.
	-- Each feature also has its own switch, so any mix can be on. A feature with no line here counts as off.
	-- Changes take effect at the next server start (spawn-time features apply from the next spawn after that).
	-- The number is the feature's place on the idea list. Features marked (not built yet) are placeholders: their switch
	-- does nothing until the feature exists. Item 5 (crafting commissions board) was dropped.
	CustomContentEnabled = "true",

	-- 1  Hydian Living Market (not built yet): the Hydian merchants post rotating weekly "rumors" wanting elite DNA, named crystals and
	--    quality crafts. Prices move with how much of each the galaxy supplies.
	CustomHydianMarket = "false",
	-- 2  Echoes World Changes (built, on for Test only): needs the Echoes unlock. Each echo site remembers its finders and grows: a Keeper
	--    after 1, a camp fire and pilgrims after 5, a shrine after 15 (the Keeper heals those who rest and tells the echo's story). On
	--    Dantooine a Warden hosts the Convergence: 3+ seekers each carrying a different echo sing them together for credits and loot.
	CustomEchoesWorldChanges = IS_LIVE and "false" or "true",
	-- 3  Dark Jedi Territory Claims (built, on for Test only): up to two dark_jedi camps claim a patch of a ground planet, with a galaxy
	--    announcement. Left alone they dig in every 20 minutes (three stages, the last with a leader) and leave after 3 hours. Clearing one
	--    pays everyone who helped, pooled by points, scaled by how far it had grown.
	CustomDarkJediClaims = IS_LIVE and "false" or "true",
	-- 4  Elite Breeding Lineages (built, on for Test only): a Master Bio-Engineer can breed two elite pet deeds (radial menu "Breed"). Both
	--    are used up (500,000 credits); the deed used becomes the offspring: the better of each parent's stats, +3% per generation, a 15%
	--    chance of a mutation (+10% more), up to generation 10, and it shows its lineage. Needs a server restart to toggle.
	CustomEliteBreeding = IS_LIVE and "false" or "true",
	-- 6  Lightsaber Attunement (built, on for Test only): the first kill with a crafted lightsaber bonds it to its wielder (no longer
	--    tradeable). Kills of level 50+ creatures build Edge (armored targets), Flow (fighting 3+ enemies) and Resolve (dark side foes)
	--    points; 150/500/1200 points of a kind give tier I/II/III (+3/6/10%). A saber gets only three tier-ups in all.
	CustomSaberAttunement = IS_LIVE and "false" or "true",
	-- 7  Scout/Ranger Ambush Hunts (built, on for Test only): four wary beasts in the wilds that bolt from anyone who isn't a hidden
	--    (prone, Mask Scent on) Scout or Ranger. The first strike from hiding is an ambush with bonus damage and bonus loot on the kill;
	--    Scouts who aren't hidden get tracks showing which way the nearest one lies.
	CustomAmbushHunts = IS_LIVE and "false" or "true",
	-- 8  Bounty Hunt Board (built, on for Test only): a rotating board of named targets with a tier, a location hint and a timer. Every kill in a
	--    streak raises the next target's tier and its drops.
	CustomBountyBoard = IS_LIVE and "false" or "true",
	-- 9  Boss Modifiers (built): every world boss spawn rolls one or two modifiers shown in its name: Regenerating, Reflective,
	--    Summoner, Scorching, Enraged (custom_scripts/screenplays/boss_modifiers.lua).
	CustomBossModifiers = "true",
	-- 10 Gear Mastery (not built yet): elite weapons, rings and goggles earn kill counts against creature families; milestones add small
	--    named bonuses so a veteran's gear differs from a fresh drop.
	CustomGearMastery = "false",
	-- 11 Dark Jedi Invasions (built, on for Test only): every 3 to 6 hours the Dark Jedi march on a town (2 minute galaxy warning, then three
	--    waves with a leader in the last). Defenders have 25 minutes; if the town holds, everyone who helped is paid by contribution.
	CustomDarkJediInvasions = IS_LIVE and "false" or "true",
	-- 12 Challenge Trials (built, on for Test only): Trial Master Varek (Hydian hangar) sets restricted boss runs (Warren, Death Watch
	--    Overlord, Axkva Min, Ancient Krayt, Snoke). No healing items or stims while a trial runs; kill the boss for credits, loot and a
	--    Trial Medal. Needs a server restart to toggle.
	CustomChallengeTrials = IS_LIVE and "false" or "true",
	-- 13 Group Synergy (built, on for Test only): each grouped player counts as one role (Healer, Jedi, Support, Vanguard or Gunner). A party
	--    with 2/3/4/5 different roles within 80 m gets +2/4/6/8% damage dealt and the same less damage taken, against creatures only.
	CustomGroupSynergy = IS_LIVE and "false" or "true",
	-- 14 Galactic Season (built, on for Test only): every few weeks a galaxy-wide theme starts with an announcement. The seasons are Dark
	--    Side Surge (more dark_jedi claims, better pay), Hunting Season (faster bounty and ambush respawns, extra loot, better bounty pay),
	--    Blood Moon (bosses roll more modifiers, bounties pay more) and The Long Calm (a week of nothing special). They change how the
	--    other custom features behave while they run.
	CustomGalacticSeason = IS_LIVE and "false" or "true",
	--    Days a season lasts (The Long Calm is half of this).
	CustomSeasonDays = 14,
	--    0 rotates through the seasons; 1 to 4 holds that season (1 Dark Side Surge, 2 Hunting Season, 3 Blood Moon, 4 The Long Calm).
	CustomSeasonForce = 0,
	-- 15 Echo Depths (built, on for Test only): the Warden at the Hydian hangar sends a party (up to 6, 100,000 credits each) down six floors at
	--    random wild places: normal floors with affixes, a mid-boss on 3 and the final boss on 6 (with Boss Modifiers). After each floor
	--    the leader chooses to descend or leave; rewards are banked and paid on leaving, lost if the party falls. Weekly rewards for
	--    reaching floors 3, 5 and 6.
	CustomEchoDepths = IS_LIVE and "false" or "true",

	-- Life Day Festival (custom_scripts/screenplays/life_day_festival.lua): a seasonal event with a Gift Keeper at Hydian
	--    Crossroads (Festive Tokens for gifts), presents hidden near starports, and the winter boss Frostfang in the Hoth
	--    wampa cave. It starts on its own on StartMonth/StartDay and ends Days days later, then everything is removed.
	CustomLifeDay = IS_LIVE and "false" or "true",
	CustomLifeDayStartMonth = 12,
	CustomLifeDayStartDay = 22,
	CustomLifeDayDays = 14,
	--    1 = run regardless of the date (for testing).
	CustomLifeDayForce = 0,

	------TOS Config------
	TermsOfServiceVersion = 0,
	TermsOfService = "",
}

-- NOTE: conf/config-local.lua is parsed after this file if it exists
