-- Jedi Reliquary: every Jedi-only reward in one group. Most entries are links to existing groups (a group can list
-- another group; it is rolled in turn), so editing those groups changes what this one gives. Weights are placeholders
-- (equal, totalling 10000000: the roll is System::random(10000000), anything past that is never reached).
jedi_reliquary = {
	description = "Jedi Reliquary: crystals, saber schematics, Jedi armor, jewelry, holocrons, cloaks and robes, Kyber Crystal.",
	minimumLevel = 0,
	maximumLevel = 0,
	lootItems = {
		{itemTemplate = "color_crystals", weight = 666666},
		{itemTemplate = "g_named_crystals", weight = 666666},
		{itemTemplate = "power_crystals", weight = 666666},
		{itemTemplate = "eliteLightsabers", weight = 666666},
		{itemTemplate = "exar_kun_ls_group", weight = 666666},
		{itemTemplate = "jedi_armored_shirt", weight = 666666},
		{itemTemplate = "jedi_rings", weight = 666666},
		{itemTemplate = "jedi_earings", weight = 666666},
		{itemTemplate = "jedi_neck", weight = 666666},
		{itemTemplate = "jedi_bracelets", weight = 666666},
		{itemTemplate = "holocron_dark", weight = 666666},
		{itemTemplate = "holocron_light", weight = 666666},
		{itemTemplate = "g_jedi_robes", weight = 666666},
		{itemTemplate = "g_cloak_of_hate", weight = 666666},
		{itemTemplate = "kyber_crystal", weight = 666676}
	}
}

addLootGroupTemplate("jedi_reliquary", jedi_reliquary)
