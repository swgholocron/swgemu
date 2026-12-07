--Elite harvester/generator deeds ported from Bloodfin.Net client assets (holocron2.tre).

eliteharvesterdeeds = {
	description = "",
	minimumLevel = 0,
	maximumLevel = 0,
	lootItems = {
		{itemTemplate = "elite_generator_fusion", weight = 500000},
		{itemTemplate = "elite_generator_photo_bio", weight = 500000},
		{itemTemplate = "elite_generator_solar", weight = 500000},
		{itemTemplate = "elite_generator_wind", weight = 500000},
		{itemTemplate = "elite_harvester_ore_s1", weight = 500000},
		{itemTemplate = "elite_harvester_ore_s2", weight = 500000},
		{itemTemplate = "elite_harvester_ore_heavy", weight = 500000},
		{itemTemplate = "elite_harvester_gas", weight = 500000},
		{itemTemplate = "elite_harvester_gas_medium", weight = 500000},
		{itemTemplate = "elite_harvester_gas_heavy", weight = 500000},
		{itemTemplate = "elite_harvester_liquid", weight = 500000},
		{itemTemplate = "elite_harvester_liquid_medium", weight = 500000},
		{itemTemplate = "elite_harvester_liquid_heavy", weight = 500000},
		{itemTemplate = "elite_harvester_moisture", weight = 500000},
		{itemTemplate = "elite_harvester_moisture_medium", weight = 500000},
		{itemTemplate = "elite_harvester_moisture_heavy", weight = 500000},
		{itemTemplate = "elite_harvester_flora", weight = 500000},
		{itemTemplate = "elite_harvester_flora_medium", weight = 500000},
		{itemTemplate = "elite_harvester_flora_heavy", weight = 500000},
		{itemTemplate = "elite_harvester_creature", weight = 500000},
	}
}

addLootGroupTemplate("eliteharvesterdeeds", eliteharvesterdeeds)
