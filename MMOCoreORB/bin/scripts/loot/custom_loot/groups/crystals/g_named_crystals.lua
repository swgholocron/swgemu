g_named_crystals = {
	description = "",
	minimumLevel = 0,
	maximumLevel = 0,
	lootItems = {
		-- Weights must total 10000000: the loot roll is System::random(10000000) and
		-- anything past that is never reached. These are 15 x 526316 + 4 x 526315 (19 crystals).
		{itemTemplate = "force_crystal_ahsoka_dedication", weight = 526316},
		{itemTemplate = "force_crystal_baass_wisdom", weight = 526316},
		{itemTemplate = "force_crystal_banes_heart", weight = 526316},
		{itemTemplate = "force_crystal_bnars_sacrifice", weight = 526316},
		{itemTemplate = "force_crystal_bondaras_folly", weight = 526316},
		{itemTemplate = "force_crystal_dawn_of_dagobah", weight = 526316},
		{itemTemplate = "force_crystal_gallias_intuition", weight = 526316},
		{itemTemplate = "force_crystal_horns_future", weight = 526316},
		{itemTemplate = "force_crystal_kenobis_legacy", weight = 526316},
		{itemTemplate = "force_crystal_kits_ferocity", weight = 526316},
		{itemTemplate = "force_crystal_kuns_blood", weight = 526316},
		{itemTemplate = "force_crystal_mauls_vengence", weight = 526316},
		{itemTemplate = "force_crystal_mundis_response", weight = 526316},
		{itemTemplate = "force_crystal_prowess_of_plo_koon", weight = 526316},
		{itemTemplate = "force_crystal_qui_gons_devotion", weight = 526316},
		{itemTemplate = "force_crystal_quintessence_of_the_force", weight = 526315},
		{itemTemplate = "force_crystal_strength_of_luminaria", weight = 526315},
		--{itemTemplate = "force_crystal_sunriders_destiny", weight = 0},
		{itemTemplate = "force_crystal_ulics_redemption", weight = 526315},
		{itemTemplate = "force_crystal_windus_guile", weight = 526315}
	}
}

addLootGroupTemplate("g_named_crystals", g_named_crystals)
