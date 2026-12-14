-- Server templates for the Hydian Crossroads station (custom_scripts/screenplays/hydian_crossroads/). The client already
-- has the art: the Chapter 8 "Nova Orion" space station is in mtg_patch_019.tre and its interior layout in mtg_patch_017.tre.

object_building_content_nova_orion_station_shared_chapter_8_space_station = SharedBuildingObjectTemplate:new {
	clientTemplateFileName = "object/building/content/nova_orion_station/shared_chapter_8_space_station.iff"
}

ObjectTemplates:addClientTemplate(object_building_content_nova_orion_station_shared_chapter_8_space_station, "object/building/content/nova_orion_station/shared_chapter_8_space_station.iff")

-- The station does everything a player city's service buildings do (src/server/zone/objects/building/MarketStation.h adds
-- the city specialization bonuses). skillMods are a cantina's and a hospital's together: entertainers can buff and heal
-- battle fatigue, doctors can buff and heal wounds, and it is a safe place to log out. It is also a cloning facility:
-- clones wake in the cloning bay (cell 14, among the cloning tubes on the middle deck), and a clone bound here can be used
-- from any ground planet.
object_building_content_nova_orion_station_chapter_8_space_station = object_building_content_nova_orion_station_shared_chapter_8_space_station:new {
	gameObjectType = 521,

	-- Open to everyone (stock buildings get this from base_building.lua). Without it the station counts as a private
	-- house: the server shuts every room to players who aren't staff and ejects them into empty space on arrival, and
	-- their client hangs and drops.
	publicStructure = 1,

	planetMapCategory = "cloningfacility",
	facilityType = CLONER_STANDARD,

	skillMods = {
		{"private_buff_mind", 100},
		{"private_med_battle_fatigue", 5},
		{"private_medical_rating", 100},
		{"private_med_wound_health", 100},
		{"private_med_wound_action", 100},
		{"private_med_wound_mind", 20},
		{"private_safe_logout", 1}
	},

	-- The cloning bay (cell 14), in front of three of its cloning tubes and facing the middle of the room.
	spawningPoints = {
		{ x = -22.8, z = 0.8, y = -48.4, ow = 0.707107, ox = 0, oz = 0, oy = 0.707107, cellid = 14 },
		{ x = -17.5, z = 0.8, y = -54.5, ow = 0.985109, ox = 0, oz = 0, oy = 0.171929, cellid = 14 },
		{ x = -18.5, z = 0.8, y = -41.6, ow = 0.218143, ox = 0, oz = 0, oy = 0.975917, cellid = 14 },
	},

	templateType = CLONINGBUILDING
}

ObjectTemplates:addTemplate(object_building_content_nova_orion_station_chapter_8_space_station, "object/building/content/nova_orion_station/chapter_8_space_station.iff")
