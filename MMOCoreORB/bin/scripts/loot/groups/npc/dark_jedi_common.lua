dark_jedi_common = {
	description = "",
	minimumLevel = 0,
	maximumLevel = 0,
	lootItems = {
		{groupTemplate = "wearables_rare", weight = 2000000},
		{groupTemplate = "junk", weight = 500000},
		{groupTemplate = "clothing_attachments", weight = 1000000},
		{groupTemplate = "armor_attachments", weight = 1000000},
		{itemTemplate = "skill_buff_heavy_weapon_accuracy", weight = 500000},
		{itemTemplate = "skill_buff_heavy_weapon_speed", weight = 500000},
		{itemTemplate = "skill_buff_melee_accuracy", weight = 500000},
		{itemTemplate = "skill_buff_melee_defense", weight = 500000},
		{itemTemplate = "skill_buff_pistol_accuracy", weight = 500000},
		{itemTemplate = "skill_buff_pistol_speed", weight = 500000},
		{itemTemplate = "skill_buff_ranged_accuracy", weight = 500000},
		{itemTemplate = "skill_buff_ranged_defense", weight = 500000},
		{itemTemplate = "skill_buff_thrown_accuracy", weight = 500000},
		{itemTemplate = "skill_buff_thrown_speed", weight = 500000},
		{itemTemplate = "foraged_stimpack", weight = 500000}
	}
}

addLootGroupTemplate("dark_jedi_common", dark_jedi_common)
