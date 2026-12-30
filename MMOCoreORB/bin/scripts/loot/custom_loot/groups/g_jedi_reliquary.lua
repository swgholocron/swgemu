-- Jedi Reliquary: every Jedi-only reward in one group. Most entries are links to existing groups (a group can list
-- another group; it is rolled in turn), so editing those groups changes what this one gives. One roll picks one entry.
-- Weights total 10000000 (the roll is System::random(10000000); anything past that is never reached).
jedi_reliquary = {
	description = "Jedi Reliquary: crystals, saber schematics, Jedi armor, jewelry, holocrons, pearls, cloaks and robes, Kyber Crystal.",
	minimumLevel = 0,
	maximumLevel = 0,
	lootItems = {
		{itemTemplate = "eliteLightsabers", weight = 50000},
		{itemTemplate = "exar_kun_ls_group", weight = 50000},
		{itemTemplate = "color_crystals", weight = 1650000},
		{itemTemplate = "g_named_crystals", weight = 825000},
		{itemTemplate = "power_crystals", weight = 1650000},
		{itemTemplate = "holocron_dark", weight = 1320000},
		{itemTemplate = "holocron_light", weight = 1320000},
		{itemTemplate = "g_jedi_robes", weight = 412500},
		{itemTemplate = "g_cloak_of_hate", weight = 412500},
		{itemTemplate = "jedi_rings", weight = 206250},
		{itemTemplate = "jedi_earings", weight = 206250},
		{itemTemplate = "jedi_neck", weight = 206250},
		{itemTemplate = "jedi_bracelets", weight = 206250},
		{itemTemplate = "krayt_pearls", weight = 275220},
		{itemTemplate = "kimogila_pearl", weight = 274890},
		{itemTemplate = "mythosaur_pearl", weight = 274890},
		{itemTemplate = "jedi_armored_shirt", weight = 330000},
		{itemTemplate = "kyber_crystal", weight = 330000}
	}
}

addLootGroupTemplate("jedi_reliquary", jedi_reliquary)
