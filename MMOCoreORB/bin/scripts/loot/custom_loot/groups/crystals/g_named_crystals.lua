g_named_crystals = {
	description = "",
	minimumLevel = 0,
	maximumLevel = 0,
	lootItems = {
		-- Weights must total 10000000: the loot roll is System::random(10000000) and
		-- anything past that is never reached. These are 10 x 555556 + 8 x 555555.
		{itemTemplate = "force_crystal_baass_wisdom", weight = 555556},
		{itemTemplate = "force_crystal_banes_heart", weight = 555556},
		{itemTemplate = "force_crystal_bnars_sacrifice", weight = 555556},
		{itemTemplate = "force_crystal_bondaras_folly", weight = 555556},
		{itemTemplate = "force_crystal_dawn_of_dagobah", weight = 555556},
		{itemTemplate = "force_crystal_gallias_intuition", weight = 555556},
		{itemTemplate = "force_crystal_horns_future", weight = 555556},
		{itemTemplate = "force_crystal_kenobis_legacy", weight = 555556},
		{itemTemplate = "force_crystal_kits_ferocity", weight = 555556},
		{itemTemplate = "force_crystal_kuns_blood", weight = 555556},
		{itemTemplate = "force_crystal_mauls_vengence", weight = 555555},
		{itemTemplate = "force_crystal_mundis_response", weight = 555555},
		{itemTemplate = "force_crystal_prowess_of_plo_koon", weight = 555555},
		{itemTemplate = "force_crystal_qui_gons_devotion", weight = 555555},
		{itemTemplate = "force_crystal_quintessence_of_the_force", weight = 555555},
		{itemTemplate = "force_crystal_strength_of_luminaria", weight = 555555},
		--{itemTemplate = "force_crystal_sunriders_destiny", weight = 0},
		{itemTemplate = "force_crystal_ulics_redemption", weight = 555555},
		{itemTemplate = "force_crystal_windus_guile", weight = 555555}
	}
}

addLootGroupTemplate("g_named_crystals", g_named_crystals)
