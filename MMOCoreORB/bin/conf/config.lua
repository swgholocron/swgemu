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

	------TOS Config------
	TermsOfServiceVersion = 0,
	TermsOfService = "",
}

-- NOTE: conf/config-local.lua is parsed after this file if it exists
