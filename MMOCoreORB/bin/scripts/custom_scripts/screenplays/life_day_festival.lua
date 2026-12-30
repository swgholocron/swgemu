-- Life Day Festival: a seasonal event that starts on its own date and ends two weeks later.
--
--   * The Gift Keeper (Chief Rorrwa) stands in the Hydian Crossroads hangar. Festive Tokens, earned from presents and from
--     Frostfang, buy gifts from him: Life Day Crates, a snowspeeder deed, snow backpacks, paintings and more.
--   * A hundred presents lie at the starports of the ground planets (one outside by the landing pad, one in the ticket hall of
--     each) and in the rooms of Hydian Crossroads. Opening one pays two tokens, credits and now and then a gift. There is no
--     daily limit, and a present comes back somewhere new a while after it is opened. Every spot is written to the log.
--   * Frostfang, a giant white wampa, prowls the deepest part of the Hoth wampa cave. Everyone who hurt him gets fifteen
--     tokens, and he always drops a Life Day Crate besides the usual world boss rewards. He returns half an hour after he falls.
--   * When the event ends everything it put in the world is removed. Tokens a player still holds just sit unused until next year.
--
-- Config (Custom Content in conf/config.lua): CustomLifeDay (switch), CustomLifeDayStartMonth / StartDay, CustomLifeDayDays
-- (length, two weeks), CustomLifeDayForce (1 = run whatever the date, for testing).
--
-- The winter vault (tier 2, unlocked by earning 50 tokens in all) sells rolls on the elite loot groups plus three
-- Frostfang pieces: a Pelt Rug, the Pup Deed (a wampa pup pet) and Frostfang's Horn.
--
-- No tree: the client has no tree model that looks like one, so the keeper stands on his own.

LifeDayFestival = ScreenPlay:new {
	numberOfActs = 1,
	screenplayName = "LifeDayFestival",

	-- the keeper's spot in the Hydian hangar (cell 8, next to the Bounty Officer)
	keeper = { cell = 8, x = 41.0, z = 0.8, y = -29.0, heading = 200 },

	-- Frostfang's lair: the deepest wampa cave cell, where a wampa already stands
	frostfang = { planet = "hoth", cell = 6452973, x = -87.8, z = -103.4, y = -122.7, heading = 0 },
	frostfangTokens = 15,
	frostfangRespawnMs = 30 * 60 * 1000,

	presentTemplate = "object/tangible/item/loot_crates/life_day_present.iff",
	presentTokens = 2,
	presentMinCredits = 5000,
	presentMaxCredits = 25000,
	presentGiftChance = 10,
	presentTotal = 100,
	presentRespawnMs = 20 * 60 * 1000,
	presentGlowMs = 6 * 1000,
	presentGlowEffect = "clienteffect/level_granted.cef",

	checkMs = 5 * 60 * 1000,

	-- The reward display in the Hydian hangar (cell 8, floor x 22.6 to 108.4, y -88.3 to -8.4): the snowtrooper armor set is dropped on the
	-- centre point (displayX, displayY, world 6066, -2058), every piece on the same spot so the set reads as worn (displayArmorGap spreads
	-- them if wanted), and the other rewards are spread in a ring of displayRingRadius metres around it. The vehicles (the walkers and the
	-- snowspeeder, the actual vehicles, not the deeds) are the exception: they stand in a straight line, see vehicleFrom below. Look only.
	displayCell = 8,
	displayX = 66.0,
	displayZ = 0.8,
	displayY = -58.0,
	displayArmorGap = 0.0,
	displayRingRadius = 7.0,
	-- the vehicles stand in a straight line from vehicleFrom to vehicleTo (hangar coordinates, world 6065.6 -2039.3, the AT-ST, to 6091 -2055, the AT-PT), spaced evenly
	-- with the first on vehicleFrom and the last on vehicleTo
	vehicleFrom = { 65.625, -39.25 },
	vehicleTo = { 91.0, -55.0 },
	display = {
		{ "AT-AT Walker", "object/mobile/vehicle_elite/walker_atat.iff", 1, { 80.0, -71.0 }, 0 },
		{ "AT-ST Walker", "object/mobile/vehicle_elite/walker_atst.iff" },
		{ "AT-PT Walker", "object/mobile/vehicle_elite/walker_atpt.iff", 1, { 91.0, -55.0 } },
		{ "AT-RT Walker", "object/mobile/vehicle_elite/walker_atrt.iff", 1, { 86.0, -52.0 } },
		{ "AT-XT Walker", "object/mobile/vehicle_elite/walker_atxt_h2.iff" },
		{ "AT-RT Walker (Camo)", "object/mobile/vehicle_elite/walker_at_rt_camo.iff", 1, { 72.0, -43.0 } },
		{ "AT-XT Walker (Legacy)", "object/mobile/vehicle_elite/walker_at_xt_legacy.iff", 1, { 76.0, -45.0 } },
		{ "AT-PT Walker (TCG)", "object/mobile/vehicle_elite/walker_at_pt_tcg.iff", 1, { 81.0, -48.0 } },
		{ "Snowtrooper Helmet", "object/tangible/wearables/elite_crafted/armor_snowtrooper_helmet.iff" },
		{ "Snowtrooper Chest Plate", "object/tangible/wearables/elite_crafted/armor_snowtrooper_chest_plate.iff" },
		{ "Snowtrooper Leggings", "object/tangible/wearables/elite_crafted/armor_snowtrooper_leggings.iff" },
		{ "Snowtrooper Boots", "object/tangible/wearables/elite_crafted/armor_snowtrooper_boots.iff" },
		{ "Snowtrooper Gloves", "object/tangible/wearables/elite_crafted/armor_snowtrooper_gloves.iff" },
		{ "Snowtrooper Left Bicep", "object/tangible/wearables/elite_crafted/armor_snowtrooper_bicep_l.iff" },
		{ "Snowtrooper Right Bicep", "object/tangible/wearables/elite_crafted/armor_snowtrooper_bicep_r.iff" },
		{ "Snowtrooper Left Bracer", "object/tangible/wearables/elite_crafted/armor_snowtrooper_bracer_l.iff" },
		{ "Snowtrooper Right Bracer", "object/tangible/wearables/elite_crafted/armor_snowtrooper_bracer_r.iff" },
		{ "Snowtrooper Backpack", "object/tangible/wearables/elite_crafted/backpack_snowtrooper.iff" },
		{ "Alliance Cold Weather Backpack", "object/tangible/wearables/elite_crafted/backpack_rebel_snow_soldier.iff" },
		{ "Frostfang Pup Deed (pet)", "object/tangible/deed/pet_deed/frostfang_pup_deed.iff" },
		-- the rest of the Gift Keeper's shop and the Frostfang vault pieces (second row)
		{ "Life Day Orb", "object/tangible/loot/quest/lifeday_orb.iff", 2 },
		{ "Life Day Tree Painting", "object/tangible/painting/painting_trees_s01.iff", 2 },
		{ "Deed of 10000 Resources", "object/tangible/veteran_reward/resource_10000.iff", 2 },
		{ "Snowtrooper Backpack (shop)", "object/tangible/wearables/backpack/backpack_snowtrooper.iff", 2 },
		{ "Alliance Snow Backpack (shop)", "object/tangible/wearables/backpack/backpack_rebel_snow_soldier.iff", 2 },
		{ "Wookiee Life Day Robe (Wookiee only)", "object/tangible/wearables/wookiee/wke_lifeday_robe.iff", 2 },
		{ "Life Day Crate", "object/tangible/item/loot_crates/life_day_crate.iff", 2 },
		{ "Snowspeeder", "object/mobile/vehicle/snowspeeder.iff", 2 },
		{ "Frostfang's Horn", "object/tangible/item/loot_crates/life_day_horn.iff", 2, { 71.0, -61.0 }, nil, 1.0 },
		{ "Frostfang Pelt Rug", "object/tangible/furniture/all/frn_all_rug_rectangle_large_style_05.iff", 2, { 74.0, -53.0 } },
	},

	-- where presents lie, built by buildPresentPlaces: one outside and one inside at every starport in
	-- hydian_crossroads/starports.lua, the rest in the Hydian Crossroads rooms below
	presentPlaces = {},

	-- Hydian Crossroads rooms (open floor, next to things already placed there): { cell, x, z, y, radius, label }
	presentStationSpots = {
		{ 8, 44.0, 0.8, -37.0, 8, "the hangar" },
		{ 8, 47.0, 0.8, -27.0, 6, "the hangar" },
		{ 1, -5.4, 0.0, -21.5, 2, "the cantina" },
		{ 14, -14.0, 0.8, -43.2, 3, "the cloning bay" },
		{ 11, -47.6, 0.8, 24.9, 4, "the armory" },
		{ 28, -7.9, 29.5, -4.8, 4, "the greenhouse" },
		{ 27, 38.6, 29.7, 0.7, 1.5, "the elevator lobby, top deck" },
		{ 27, 38.6, -0.4, 0.7, 1.5, "the elevator lobby, middle deck" },
		{ 27, 38.6, -30.3, 0.7, 1.5, "the elevator lobby, bottom deck" },
	},

	-- what the keeper sells
	shop = {
		{ name = "Life Day Orb", cost = 5, template = "object/tangible/loot/quest/lifeday_orb.iff" },
		{ name = "Life Day Tree Painting", cost = 8, template = "object/tangible/painting/painting_trees_s01.iff" },
		{ name = "Deed of 10000 Resources", cost = 12, template = "object/tangible/veteran_reward/resource_10000.iff" },
		{ name = "Snowtrooper Backpack", cost = 15, template = "object/tangible/wearables/backpack/backpack_snowtrooper.iff" },
		{ name = "Alliance Snow Backpack", cost = 15, template = "object/tangible/wearables/backpack/backpack_rebel_snow_soldier.iff" },
		{ name = "Wookiee Life Day Robe (Wookiee only)", cost = 20, template = "object/tangible/wearables/wookiee/wke_lifeday_robe.iff" },
		{ name = "Life Day Crate", cost = 25, template = "object/tangible/item/loot_crates/life_day_crate.iff" },
		{ name = "Snowspeeder Deed", cost = 40, template = "object/tangible/deed/vehicle_deed/snowspeeder_deed.iff" },

		-- Tier 2, the winter vault: a roll on the named loot group, the same quality Frostfang himself drops. A player
		-- unlocks it by earning vaultUnlock tokens in all (spent tokens still count).
		-- pick = the player chooses which item of the group they get (the lists are in picks below)
		{ name = "Vault: Elite Weapon (you choose which)", cost = 60, pick = "weapon", vault = true },
		{ name = "Vault: Elite Armor Schematic (you choose which)", cost = 75, pick = "armor", vault = true },
		{ name = "Vault: Frostfang Pelt Rug", cost = 80, group = "g_life_day_pelt", vault = true },
		{ name = "Vault: Elite Vehicle Deed (you choose which)", cost = 90, pick = "vehicle", vault = true },
		{ name = "Vault: Frostfang's Horn", cost = 100, group = "g_life_day_horn", vault = true },
		{ name = "Vault: Elite Harvester Deed (you choose which; Improved ones cost triple)", cost = 100, pick = "harvester", vault = true },
		{ name = "Vault: Frostfang Pup Deed (pet)", cost = 120, group = "g_life_day_pup", vault = true },
		{ name = "Vault: Elite Walker Deed (you choose which)", cost = 150, pick = "walker", vault = true },
	},
	vaultUnlock = 50,
	picks = {
		weapon = { title = "Elite Weapon", level = 300, items = {
			{ "elite_mw_2h_sword_avatar_wke_toothpick", "Melee: 2H Sword Avatar Wke Toothpick" },
			{ "elite_mw_2h_sword_avatar_wke_toothpick2", "Melee: 2H Sword Avatar Wke Toothpick2" },
			{ "elite_mw_2h_sword_battleaxe", "Melee: 2H Sword Battleaxe" },
			{ "elite_mw_2h_sword_kashyyk_wod", "Melee: 2H Sword Kashyyk Wod" },
			{ "elite_mw_2h_sword_kun_massassi", "Melee: 2H Sword Kun Massassi" },
			{ "elite_mw_2h_sword_pvp_bf_01", "Melee: 2H Sword Pvp Bf 01" },
			{ "elite_mw_2h_sword_sith_wod", "Melee: 2H Sword Sith Wod" },
			{ "elite_mw_2h_sword_wod_scyth", "Melee: 2H Sword Wod Scyth" },
			{ "elite_mw_2h_sword_wod_sword", "Melee: 2H Sword Wod Sword" },
			{ "elite_mw_baton_avatar_trando_stun_stick", "Melee: Baton Avatar Trando Stun Stick" },
			{ "elite_mw_baton_stun", "Melee: Baton Stun" },
			{ "elite_mw_fan_metal", "Melee: Fan Metal" },
			{ "elite_mw_lance_gcw_gand_shockprod", "Melee: Lance Gcw Gand Shockprod" },
			{ "elite_mw_lance_staff_magna_guard", "Melee: Lance Staff Magna Guard" },
			{ "elite_mw_lance_wod_twin_blade", "Melee: Lance Wod Twin Blade" },
			{ "elite_mw_mandoviol_smasher", "Melee: Mandoviol Smasher" },
			{ "elite_mw_polearm_heroic_sd", "Melee: Polearm Heroic Sd" },
			{ "elite_mw_punch_dagger", "Melee: Punch Dagger" },
			{ "elite_mw_pvp_bf_knuckler", "Melee: Pvp Bf Knuckler" },
			{ "elite_mw_quest_2h_sword_battleaxe", "Melee: Quest 2H Sword Battleaxe" },
			{ "elite_mw_quest_2h_sword_maul", "Melee: Quest 2H Sword Maul" },
			{ "elite_mw_som_2h_sword_massassi", "Melee: Som 2H Sword Massassi" },
			{ "elite_mw_som_2h_sword_obsidian", "Melee: Som 2H Sword Obsidian" },
			{ "elite_mw_som_2h_sword_tulrus", "Melee: Som 2H Sword Tulrus" },
			{ "elite_mw_som_lance_obsidian", "Melee: Som Lance Obsidian" },
			{ "elite_mw_som_lance_xandank", "Melee: Som Lance Xandank" },
			{ "elite_mw_som_sword_mustafar_bandit", "Melee: Som Sword Mustafar Bandit" },
			{ "elite_mw_som_sword_obsidian", "Melee: Som Sword Obsidian" },
			{ "elite_mw_sword_mandalorian", "Melee: Sword Mandalorian" },
			{ "elite_mw_sword_pvp_bf_01", "Melee: Sword Pvp Bf 01" },
			{ "elite_mw_sword_rebel", "Melee: Sword Rebel" },
			{ "elite_mw_sword_wod_scyth", "Melee: Sword Wod Scyth" },
			{ "elite_mw_sword_wod_sword", "Melee: Sword Wod Sword" },
			{ "elite_mw_sword_wookiee", "Melee: Sword Wookiee" },
			{ "elite_mw_wod_war_fan", "Melee: Wod War Fan" },
			{ "elite_mw_wookiee_knuckler_wod", "Melee: Wookiee Knuckler Wod" },
			{ "elite_mw_xantha_smasher", "Melee: Xantha Smasher" },
			{ "elite_rw_carbine_dc15", "Ranged: Carbine Dc15" },
			{ "elite_rw_carbine_wookiee_bowcaster", "Ranged: Carbine Wookiee Bowcaster" },
			{ "elite_rw_pistol_dx2", "Ranged: Pistol Dx2" },
			{ "elite_rw_pistol_flare", "Ranged: Pistol Flare" },
			{ "elite_rw_pistol_ion_stunner", "Ranged: Pistol Ion Stunner" },
			{ "elite_rw_pistol_trando_suppressor", "Ranged: Pistol Trando Suppressor" },
			{ "elite_rw_pistol_wookiee", "Ranged: Pistol Wookiee" },
			{ "elite_rw_pistol_wookiee_bowcaster", "Ranged: Pistol Wookiee Bowcaster" },
			{ "elite_rw_rifle_naktra_crystal", "Ranged: Rifle Naktra Crystal" },
			{ "elite_rw_rifle_trando_hunter", "Ranged: Rifle Trando Hunter" },
			{ "elite_rw_rifle_trando_hunter_crafted", "Ranged: Rifle Trando Hunter Crafted" },
		} },
		armor = { title = "Elite Armor Schematic", level = 300, items = {
			{ "elite_arm_clothing_armor_composite_helmet_invis", "Composite Armor Helmet Schematic" },
			{ "elite_arm_armor_mandalorian_rebel_belt", "Crusader Mark II Belt Schematic" },
			{ "elite_arm_armor_mandalorian_rebel_boots", "Crusader Mark II Boots Schematic" },
			{ "elite_arm_armor_mandalorian_rebel_chest_plate", "Crusader Mark II Chest Plate Schematic" },
			{ "elite_arm_armor_mandalorian_rebel_gloves", "Crusader Mark II Gloves Schematic" },
			{ "elite_arm_armor_mandalorian_rebel_helmet", "Crusader Mark II Helmet Schematic" },
			{ "elite_arm_armor_mandalorian_rebel_bicep_l", "Crusader Mark II Left Bicep Schematic" },
			{ "elite_arm_armor_marauder_s02_bicep_l", "Crusader Mark II Left Bicep Schematic" },
			{ "elite_arm_armor_mandalorian_rebel_bracer_l", "Crusader Mark II Left Bracer Schematic" },
			{ "elite_arm_armor_mandalorian_rebel_leggings", "Crusader Mark II Leggings Schematic" },
			{ "elite_arm_armor_mandalorian_rebel_bicep_r", "Crusader Mark II Right Bicep Schematic" },
			{ "elite_arm_armor_marauder_s02_bicep_r", "Crusader Mark II Right Bicep Schematic" },
			{ "elite_arm_armor_mandalorian_rebel_bracer_r", "Crusader Mark II Right Bracer Schematic" },
			{ "elite_arm_armor_mandalorian_imperial_belt", "Crusader Mark III Belt Schematic" },
			{ "elite_arm_armor_mandalorian_imperial_boots", "Crusader Mark III Boots Schematic" },
			{ "elite_arm_armor_mandalorian_imperial_chest_plate", "Crusader Mark III Chest Plate Schematic" },
			{ "elite_arm_armor_mandalorian_imperial_gloves", "Crusader Mark III Gloves Schematic" },
			{ "elite_arm_armor_mandalorian_imperial_helmet", "Crusader Mark III Helmet Schematic" },
			{ "elite_arm_armor_mandalorian_imperial_bicep_l", "Crusader Mark III Left Bicep Schematic" },
			{ "elite_arm_armor_mandalorian_imperial_bracer_l", "Crusader Mark III Left Bracer Schematic" },
			{ "elite_arm_armor_mandalorian_imperial_leggings", "Crusader Mark III Leggings Schematic" },
			{ "elite_arm_armor_mandalorian_imperial_bicep_r", "Crusader Mark III Right Bicep Schematic" },
			{ "elite_arm_armor_mandalorian_imperial_bracer_r", "Crusader Mark III Right Bracer Schematic" },
			{ "elite_arm_clothing_armor_infiltrator_s01_belt", "Infiltrator Armor Belt Schematic" },
			{ "elite_arm_clothing_armor_infiltrator_s01_boots", "Infiltrator Armor Boots Schematic" },
			{ "elite_arm_clothing_armor_infiltrator_s01_chest_plate", "Infiltrator Armor Chest Plate Schematic" },
			{ "elite_arm_clothing_armor_infiltrator_s01_gloves", "Infiltrator Armor Gloves Schematic" },
			{ "elite_arm_clothing_armor_infiltrator_s01_helmet", "Infiltrator Armor Helmet Schematic" },
			{ "elite_arm_clothing_armor_infiltrator_s01_bicep_l", "Infiltrator Armor Left Bicep Schematic" },
			{ "elite_arm_clothing_armor_infiltrator_s01_bracer_l", "Infiltrator Armor Left Bracer Schematic" },
			{ "elite_arm_clothing_armor_infiltrator_s01_leggings", "Infiltrator Armor Leggings Schematic" },
			{ "elite_arm_clothing_armor_infiltrator_s01_bicep_r", "Infiltrator Armor Right Bicep Schematic" },
			{ "elite_arm_clothing_armor_infiltrator_s01_bracer_r", "Infiltrator Armor Right Bracer Schematic" },
			{ "elite_arm_clothing_armor_mandalorian_helmet_invis", "Mandalorian Armor Helmet Schematic" },
			{ "elite_arm_armor_marauder_s02_boots", "Marauder Armor Boots Schematic" },
			{ "elite_arm_armor_marauder_s02_chest_plate", "Marauder Armor Chest Plate Schematic" },
			{ "elite_arm_armor_marauder_s02_gloves", "Marauder Armor Gloves Schematic" },
			{ "elite_arm_armor_marauder_s02_helmet", "Marauder Armor Helmet Schematic" },
			{ "elite_arm_armor_marauder_s02_bracer_l", "Marauder Armor Left Bracer Schematic" },
			{ "elite_arm_armor_marauder_s02_leggings", "Marauder Armor Leggings Schematic" },
			{ "elite_arm_armor_marauder_s02_bracer_r", "Marauder Armor Right Bracer Schematic" },
			{ "elite_arm_armor_rebel_battle_boots", "Rebel Battle Armor Boots Schematic" },
			{ "elite_arm_armor_rebel_battle_chest_plate", "Rebel Battle Armor Chest Plate Schematic" },
			{ "elite_arm_armor_rebel_battle_gloves", "Rebel Battle Armor Gloves Schematic" },
			{ "elite_arm_armor_rebel_battle_helmet", "Rebel Battle Armor Helmet Schematic" },
			{ "elite_arm_armor_rebel_battle_bicep_l", "Rebel Battle Armor Left Bicep Schematic" },
			{ "elite_arm_armor_rebel_battle_bracer_l", "Rebel Battle Armor Left Bracer Schematic" },
			{ "elite_arm_armor_rebel_battle_leggings", "Rebel Battle Armor Leggings Schematic" },
			{ "elite_arm_armor_rebel_battle_bicep_r", "Rebel Battle Armor Right Bicep Schematic" },
			{ "elite_arm_armor_rebel_battle_bracer_r", "Rebel Battle Armor Right Bracer Schematic" },
			{ "elite_arm_armor_rebel_battle_belt", "Rebel Battle Belt Schematic" },
			{ "elite_arm_clothing_armor_rebel_spec_force_boots", "Rebel SpecForce Armor Boots Schematic" },
			{ "elite_arm_clothing_armor_rebel_spec_force_chest_plate", "Rebel SpecForce Armor Chest Plate Schematic" },
			{ "elite_arm_clothing_armor_rebel_spec_force_helmet", "Rebel SpecForce Armor Helmet Schematic" },
			{ "elite_arm_clothing_armor_rebel_spec_force_bicep_l", "Rebel SpecForce Armor Left Bicep Schematic" },
			{ "elite_arm_clothing_armor_rebel_spec_force_bracer_l", "Rebel SpecForce Armor Left Bracer Schematic" },
			{ "elite_arm_clothing_armor_rebel_spec_force_leggings", "Rebel SpecForce Armor Leggings Schematic" },
			{ "elite_arm_clothing_armor_rebel_spec_force_bicep_r", "Rebel SpecForce Armor Right Bicep Schematic" },
			{ "elite_arm_clothing_armor_rebel_spec_force_bracer_r", "Rebel SpecForce Armor Right Bracer Schematic" },
			{ "elite_arm_clothing_armor_rebel_spec_force_belt", "Rebel SpecForce Belt Schematic" },
			{ "elite_arm_clothing_armor_rebel_spec_force_gloves", "Rebel SpecForce Gloves Schematic" },
			{ "elite_arm_armor_snowtrooper_boots", "Snowtrooper Armor Boots Schematic" },
			{ "elite_arm_armor_snowtrooper_chest_plate", "Snowtrooper Armor Chest Plate Schematic" },
			{ "elite_arm_armor_snowtrooper_helmet", "Snowtrooper Armor Helmet Schematic" },
			{ "elite_arm_armor_snowtrooper_bicep_l", "Snowtrooper Armor Left Bicep Schematic" },
			{ "elite_arm_armor_snowtrooper_bracer_l", "Snowtrooper Armor Left Bicep Schematic" },
			{ "elite_arm_armor_snowtrooper_bracer_r", "Snowtrooper Armor Left Bracer Schematic" },
			{ "elite_arm_armor_snowtrooper_leggings", "Snowtrooper Armor Leggings Schematic" },
			{ "elite_arm_armor_snowtrooper_bicep_r", "Snowtrooper Armor Right Bicep Schematic" },
			{ "elite_arm_armor_snowtrooper_gloves", "Snowtrooper Gloves Schematic" },
			{ "elite_arm_stormtrooper_pvp_officer_chest_plate", "Stormtrooper Pvp Officer Chest Plate Schematic" },
		} },
		vehicle = { title = "Elite Vehicle Deed", level = 300, items = {
			{ "elite_veh_veh_grievous_wheel_bike_deed", "Grievous Wheel Bike deed" },
			{ "elite_veh_veh_light_bending_barc_deed", "Light Bending Barc deed" },
			{ "elite_veh_veh_military_transport_deed", "Military Transport deed" },
			{ "elite_veh_veh_pod_racer_light_bending_deed", "Pod Racer Light Bending deed" },
			{ "elite_veh_veh_tcg_merr_sonn_jt12_jetpack_deed", "Tcg Merr Sonn Jt12 Jetpack deed" },
			{ "elite_veh_veh_temp_walker1_deed", "Temp Walker1 deed" },
		} },
		harvester = { title = "Elite Harvester Deed", level = 300, items = {
			{ "elite_harvester_liquid", "Elite chemical harvester deed (Improved)", 3 },
			{ "elite_harvester_liquid_medium", "Elite medium chemical harvester deed" },
			{ "elite_harvester_creature", "Elite creature farm deed" },
			{ "elite_harvester_flora", "Elite flora farm deed (Improved)", 3 },
			{ "elite_harvester_flora_medium", "Elite medium flora farm deed" },
			{ "elite_generator_fusion", "Elite fusion generator deed" },
			{ "elite_harvester_gas", "Elite gas harvester deed (Improved)", 3 },
			{ "elite_harvester_gas_medium", "Elite medium gas harvester deed" },
			{ "elite_harvester_liquid_heavy", "Elite heavy chemical harvester deed" },
			{ "elite_harvester_flora_heavy", "Elite heavy flora farm deed" },
			{ "elite_harvester_gas_heavy", "Elite heavy gas harvester deed" },
			{ "elite_harvester_moisture_heavy", "Elite heavy moisture harvester deed" },
			{ "elite_harvester_ore_heavy", "Elite heavy ore harvester deed" },
			{ "elite_harvester_moisture", "Elite moisture harvester deed (Improved)", 3 },
			{ "elite_harvester_moisture_medium", "Elite medium moisture harvester deed" },
			{ "elite_harvester_ore_s1", "Elite ore harvester deed (Improved)", 3 },
			{ "elite_harvester_ore_s2", "Elite medium ore harvester deed" },
			{ "elite_generator_photo_bio", "Elite photo-bio generator deed" },
			{ "elite_generator_solar", "Elite solar generator deed" },
			{ "elite_generator_wind", "Elite wind generator deed" },
		} },
		walker = { title = "Elite Walker Deed", level = 300, items = {
			{ "elite_veh_walker_atat", "AT-AT Walker deed" },
			{ "elite_veh_walker_at_pt_tcg", "AT-PT Walker (TCG) deed" },
			{ "elite_veh_walker_atpt", "AT-PT Walker deed" },
			{ "elite_veh_walker_at_rt_camo", "AT-RT Walker (Camo) deed" },
			{ "elite_veh_walker_atrt", "AT-RT Walker deed" },
			{ "elite_veh_walker_atst", "AT-ST Walker deed" },
			{ "elite_veh_walker_at_xt_legacy", "AT-XT Walker (Legacy) deed" },
			{ "elite_veh_walker_atxt_h2", "AT-XT Walker deed" },
		} },
	},

	-- Frostfang's horn: calls Frostfang (frostfang_ally) to fight beside the owner for allySeconds, then he goes. One horn
	-- sounding per player every hornCooldownSeconds. It only works while the festival runs and only outdoors.
	allySeconds = 60,
	allyTickMs = 3000,
	hornCooldownSeconds = 30 * 60,
	-- The horn also gives its owner a buff for buffSeconds: buffAmount on every attribute (health, action, mind and the rest).
	-- (a buff of its own, so it stacks with Doctor buffs; the client lists it in the modifiers window as life_day_horn_buff)
	buffSeconds = 15 * 60,
	buffAmount = 1000,
}

registerScreenPlay("LifeDayFestival", true)

-----------------------------------------------------------------------------------------------
-- dates
-----------------------------------------------------------------------------------------------
-- The end time (seconds) of the festival now running, or nil when none is.
function LifeDayFestival:runningUntil()
	if (not isCustomContentEnabled("LifeDay")) then
		return nil
	end

	local days = getCustomConfigNumber("CustomLifeDayDays", 14)

	if (getCustomConfigNumber("CustomLifeDayForce", 0) == 1) then
		return os.time() + days * 86400
	end

	local month = getCustomConfigNumber("CustomLifeDayStartMonth", 12)
	local day = getCustomConfigNumber("CustomLifeDayStartDay", 22)
	local now = os.time()
	local year = tonumber(os.date("%Y"))

	for y = year - 1, year do
		local startAt = os.time({ year = y, month = month, day = day, hour = 0, min = 0, sec = 0 })
		local endAt = startAt + days * 86400

		if (now >= startAt and now < endAt) then
			return endAt
		end
	end

	return nil
end

function LifeDayFestival:isRunning()
	return self:runningUntil() ~= nil
end

-- Builds the list of present spots: two at every starport (outside by the landing pad, inside the ticket hall), then the
-- rest of presentTotal spread over the Hydian Crossroads rooms.
function LifeDayFestival:buildPresentPlaces()
	local places = {}

	if (HydianStarports ~= nil) then
		for i = 1, #HydianStarports do
			local sp = HydianStarports[i]
			-- sp: label, planet, name, landing x, z, y, ticket hall cell id, hall x, z, y, heading
			-- Outposts: the presents there kept landing on roofs players cannot reach, so they lie on open ground 25 m from the centre
			-- of the landing area (ring)
			local ring = (sp[7] ~= 0 and sp[11] == 270) and 25 or nil
			places[#places + 1] = { zone = sp[2], label = sp[3] .. " (outside)", x = sp[4], z = sp[5] + 0.3, y = sp[6], rMin = 8, rMax = 14, ring = ring }
			if (sp[7] ~= 0 and sp[11] == 270) then
				-- Outpost starports: the ticket hall is a corridor with the terminal at its east end (x -3.12, y -17.57). The present
				-- lies 10 m away from the terminal, at the far (west) end of the corridor, whose floor runs to x -13.28 there.
				places[#places + 1] = { zone = sp[2], label = sp[3] .. " (ticket hall)", cell = sp[7], x = -13.12, z = sp[9], y = -17.57, rMin = 0, rMax = 0 }
			else
				places[#places + 1] = { zone = sp[2], label = sp[3] .. " (ticket hall)", cell = sp[7], x = sp[8], z = sp[9], y = sp[10], rMin = 0, rMax = 0.4 }
			end
		end
	end

	local spots = self.presentStationSpots
	local n = 0

	while (#places < self.presentTotal) do
		local sp = spots[(n % #spots) + 1]
		places[#places + 1] = { zone = HydianCrossroads.planet, label = "Hydian Crossroads, " .. sp[6], stationCell = sp[1], x = sp[2], z = sp[3], y = sp[4], rMin = 0, rMax = sp[5] }
		n = n + 1
	end

	self.presentPlaces = places
end

-----------------------------------------------------------------------------------------------
-- start and stop
-----------------------------------------------------------------------------------------------
function LifeDayFestival:start()
	local untilAt = self:runningUntil()

	if (untilAt == nil) then
		return
	end

	printf("LifeDayFestival: running until %s\n", os.date("%Y-%m-%d", untilAt))

	deleteData("LifeDayFestival:keeper")
	deleteData("LifeDayFestival:frostfang")

	self:spawnKeeper()
	self:spawnFrostfang()
	self:spawnDisplay()
	self:buildPresentPlaces()

	for i = 1, #self.presentPlaces do
		deleteData("LifeDayFestival:present:" .. i)
		self:spawnPresent(i)
	end

	createEvent(self.checkMs, "LifeDayFestival", "maintain", nil, "")
end

-- Every few minutes: when the festival is over, take everything it put in the world away and stop checking.
function LifeDayFestival:maintain(pNil, arg)
	if (self:isRunning()) then
		createEvent(self.checkMs, "LifeDayFestival", "maintain", nil, "")
		return
	end

	self:shutdown()
end

function LifeDayFestival:removeById(key)
	local id = readData(key)

	if (id ~= nil and id ~= 0) then
		local pObject = getSceneObject(id)

		if (pObject ~= nil) then
			SceneObject(pObject):destroyObjectFromWorld()
		end
	end

	deleteData(key)
end

function LifeDayFestival:shutdown()
	printf("LifeDayFestival: over, removing the keeper, Frostfang and the presents\n")

	self:removeById("LifeDayFestival:keeper")
	self:removeById("LifeDayFestival:frostfang")

	for i = 1, #self.display do
		self:removeById("LifeDayFestival:display:" .. i)
	end

	for i = 1, #self.presentPlaces do
		self:removeById("LifeDayFestival:present:" .. i)
	end
end

-- The reward display (see the config above). Items are plain world objects with their names set; nothing about them is usable.
function LifeDayFestival:spawnDisplay()
	if (HydianCrossroads == nil) then
		return
	end

	local pStation = getSceneObject(HydianCrossroads.stationId)
	local pCell = nil

	if (pStation ~= nil) then
		pCell = BuildingObject(pStation):getCell(self.displayCell)
	end

	if (pCell == nil) then
		printf("LifeDayFestival: the Hydian hangar is not loaded, no reward display\n")
		return
	end

	local cellId = SceneObject(pCell):getObjectID()
	local placed = 0
	local armor, others = {}, {}

	for i = 1, #self.display do
		if (string.find(self.display[i][2], "armor_snowtrooper", 1, true)) then
			armor[#armor + 1] = i
		else
			others[#others + 1] = i
		end
	end

	for i = 1, #self.display do
		local d = self.display[i]
		local x, y

		self:removeById("LifeDayFestival:display:" .. i)

		local slot = 0

		for k = 1, #armor do
			if (armor[k] == i) then
				slot = k
			end
		end

		if (slot > 0) then
			x = self.displayX + (((slot - 1) % 3) - 1) * self.displayArmorGap
			y = self.displayY + (math.floor((slot - 1) / 3) - 1) * self.displayArmorGap
		else
			for k = 1, #others do
				if (others[k] == i) then
					slot = k
				end
			end

			-- ring slot: counted over every non-armor item, so the ring keeps its places whether or not vehicles are in it
			local angle = (slot - 1) * 2 * math.pi / #others

			x = self.displayX + math.cos(angle) * self.displayRingRadius
			y = self.displayY + math.sin(angle) * self.displayRingRadius

			if (string.find(d[2], "object/mobile/", 1, true) and d[4] == nil) then
				-- vehicles: a straight line from vehicleFrom to vehicleTo. The vehicles with a spot of their own (the AT-AT and the AT-PT,
				-- which stands on vehicleTo) are not in the line: the rest are spaced evenly from vehicleFrom, the last one a slot short
				-- of vehicleTo.
				local v = 0
				local count = 0

				for k = 1, #self.display do
					local e = self.display[k]

					if (string.find(e[2], "object/mobile/", 1, true) and e[4] == nil) then
						count = count + 1

						if (k <= i) then
							v = v + 1
						end
					end
				end

				local f = (v - 1) / count

				x = self.vehicleFrom[1] + (self.vehicleTo[1] - self.vehicleFrom[1]) * f
				y = self.vehicleFrom[2] + (self.vehicleTo[2] - self.vehicleFrom[2]) * f
			end
		end

		-- everything faces 90 degrees; the vehicles face the opposite way, 270 (the AT-AT has its own heading)
		local heading = math.rad(90)

		if (string.find(d[2], "object/mobile/", 1, true)) then
			heading = math.rad(270)
		end

		-- the Wookiee robe, the armor pieces, the backpacks and the pup deed face the way the AT-AT does (north)
		for _, key in ipairs({ "wke_lifeday_robe", "armor_snowtrooper", "backpack", "frostfang_pup_deed" }) do
			if (string.find(d[2], key, 1, true)) then
				heading = 0
			end
		end

		-- an item with a fourth field { x, y } stands on that spot instead (hangar coordinates); a fifth field is its heading in radians (0 faces north), a sixth its height (the hangar floor is 0.8; the building stands at world height 10, so world height = 10 + this)
		if (d[4] ~= nil) then
			x = d[4][1]
			y = d[4][2]
		end

		local pItem = spawnSceneObject(HydianCrossroads.planet, d[2], x, d[6] or self.displayZ, y, cellId, d[5] or heading)

		if (pItem == nil) then
			printf("LifeDayFestival: could not place display item %s\n", d[2])
		else
			SceneObject(pItem):setCustomObjectName(d[1])
			writeData("LifeDayFestival:display:" .. i, SceneObject(pItem):getObjectID())
			placed = placed + 1
		end
	end

	printf("LifeDayFestival: reward display, %d of %d items placed\n", placed, #self.display)
end

-----------------------------------------------------------------------------------------------
-- the Gift Keeper
-----------------------------------------------------------------------------------------------
function LifeDayFestival:spawnKeeper()
	if (HydianCrossroads == nil) then
		return
	end

	local pStation = getSceneObject(HydianCrossroads.stationId)

	if (pStation == nil) then
		printf("LifeDayFestival: the Hydian station is not loaded, no Gift Keeper\n")
		return
	end

	local k = self.keeper
	local pCell = BuildingObject(pStation):getCell(k.cell)

	if (pCell == nil) then
		printf("LifeDayFestival: station cell %d is missing, no Gift Keeper\n", k.cell)
		return
	end

	local pNpc = spawnMobile(HydianCrossroads.planet, "life_day_gift_keeper", 0, k.x, k.z, k.y, k.heading, SceneObject(pCell):getObjectID())

	if (pNpc == nil) then
		printf("LifeDayFestival: could not spawn the Gift Keeper\n")
		return
	end

	HydianCrossroads:holdStill(pNpc)
	CreatureObject(pNpc):setOptionsBitmask(264)
	writeData("LifeDayFestival:keeper", SceneObject(pNpc):getObjectID())
	createObserver(OBJECTRADIALUSED, "LifeDayFestival", "openKeeper", pNpc)
end

function LifeDayFestival:getTokens(pPlayer)
	return tonumber(readScreenPlayData(pPlayer, "LifeDayFestival", "tokens")) or 0
end

function LifeDayFestival:getEarned(pPlayer)
	return tonumber(readScreenPlayData(pPlayer, "LifeDayFestival", "earned")) or 0
end

function LifeDayFestival:addTokens(pPlayer, amount, notEarned)
	local total = self:getTokens(pPlayer) + amount

	writeScreenPlayData(pPlayer, "LifeDayFestival", "tokens", tostring(total))

	if (amount > 0 and not notEarned) then
		writeScreenPlayData(pPlayer, "LifeDayFestival", "earned", tostring(self:getEarned(pPlayer) + amount))
	end

	return total
end

-- /festiveTokens: the tokens are a stored count, not an inventory item, so players check them here.
function LifeDayFestival:showTokens(pPlayer)
	if (pPlayer == nil or not SceneObject(pPlayer):isPlayerCreature()) then
		return
	end

	local earned = self:getEarned(pPlayer)
	local message = "Festive Tokens: you hold " .. self:getTokens(pPlayer) .. " (" .. earned .. " earned in all)."

	if (earned >= self.vaultUnlock) then
		message = message .. " The winter vault is open."
	else
		message = message .. " " .. (self.vaultUnlock - earned) .. " more earned tokens open the winter vault."
	end

	local untilAt = self:runningUntil()

	if (untilAt == nil) then
		message = message .. " The festival is over; tokens keep until next year."
	else
		message = message .. " Spend them with the Gift Keeper on Hydian Crossroads. The festival ends on " .. os.date("%B %d", untilAt) .. "."
	end

	CreatureObject(pPlayer):sendSystemMessage(message)
end

function LifeDayFestival:openKeeper(pNpc, pPlayer)
	if (pPlayer == nil or not SceneObject(pPlayer):isPlayerCreature()) then
		return 0
	end

	local untilAt = self:runningUntil()

	if (untilAt == nil) then
		CreatureObject(pPlayer):sendSystemMessage("The Life Day festival is over. Come back next year.")
		return 0
	end

	local sui = SuiListBox.new("LifeDayFestival", "keeperChosen")
	sui.setProperty("", "Size", "640,520")
	sui.setTitle("Life Day Gift Keeper")
	sui.setPrompt("Happy Life Day! You have " .. self:getTokens(pPlayer) .. " Festive Tokens. Earn them by opening the presents at "
		.. "the starports and on Hydian Crossroads (" .. self.presentTokens .. " tokens each, no daily limit) and by helping bring down Frostfang in the Hoth wampa cave ("
		.. self.frostfangTokens .. " tokens). The festival ends on " .. os.date("%B %d", untilAt) .. ". Pick Check my Festive Tokens to see your count, or a gift to buy it. "
		.. "The winter vault (Vault entries) opens once you have earned " .. self.vaultUnlock .. " tokens in all; you have earned " .. self:getEarned(pPlayer) .. ".")

	sui.add("Check my Festive Tokens", "")

	for i = 1, #self.shop do
		local item = self.shop[i]

		sui.add(item.name .. " - " .. item.cost .. " tokens", "")
	end

	sui.sendTo(pPlayer)

	return 0
end

function LifeDayFestival:keeperChosen(pPlayer, pSui, eventIndex, args)
	if (pPlayer == nil or eventIndex == 1) then
		return
	end

	local choice = tonumber(args)

	if (choice == nil) then
		return
	end

	-- entry 0 is "Check my Festive Tokens", the gifts follow it
	if (choice == 0) then
		self:showTokens(pPlayer)
		return
	end

	local item = self.shop[choice]

	if (item == nil) then
		return
	end

	if (not self:isRunning()) then
		CreatureObject(pPlayer):sendSystemMessage("The Life Day festival is over.")
		return
	end

	local tokens = self:getTokens(pPlayer)

	if (tokens < item.cost) then
		CreatureObject(pPlayer):sendSystemMessage("The " .. item.name .. " costs " .. item.cost .. " Festive Tokens. You have " .. tokens .. ".")
		return
	end

	local pInventory = SceneObject(pPlayer):getSlottedObject("inventory")

	if (pInventory == nil or SceneObject(pInventory):isContainerFullRecursive()) then
		CreatureObject(pPlayer):sendSystemMessage("Your inventory is full. Make some room and try again.")
		return
	end

	if (item.vault and self:getEarned(pPlayer) < self.vaultUnlock) then
		CreatureObject(pPlayer):sendSystemMessage("The winter vault opens once you have earned " .. self.vaultUnlock .. " Festive Tokens in all. You have earned " .. self:getEarned(pPlayer) .. ".")
		return
	end

	if (item.pick) then
		self:openPick(pPlayer, item)
		return
	end

	local pItem = nil

	if (item.group ~= nil) then
		if (createLoot(pInventory, item.group, 300, true) ~= 0) then
			pItem = pInventory
		end
	else
		pItem = giveItem(pInventory, item.template, -1)
	end

	if (pItem == nil) then
		CreatureObject(pPlayer):sendSystemMessage("The Gift Keeper could not find that gift. No tokens were taken.")
		return
	end

	local left = self:addTokens(pPlayer, -item.cost)

	CreatureObject(pPlayer):sendSystemMessage("You trade " .. item.cost .. " Festive Tokens for: " .. item.name .. ". You have " .. left .. " left.")
end

-- Vault entries with a pick: the player chooses which of the group's items they get (instead of a random roll)
function LifeDayFestival:openPick(pPlayer, item)
	local pick = self.picks[item.pick]

	writeScreenPlayData(pPlayer, "LifeDayFestival", "pick", item.pick)

	local sui = SuiListBox.new("LifeDayFestival", "pickChosen")
	sui.setProperty("", "Size", "620,540")
	sui.setTitle("Vault: " .. pick.title)
	sui.setPrompt("Pick the one you want. It costs " .. item.cost .. " Festive Tokens, and you have " .. self:getTokens(pPlayer) .. ". Weapons and armor are made at level " .. pick.level .. ".")

	for i = 1, #pick.items do
		local price = item.cost * (pick.items[i][3] or 1)

		if (price ~= item.cost) then
			sui.add(pick.items[i][2] .. " - " .. price .. " tokens", "")
		else
			sui.add(pick.items[i][2], "")
		end
	end

	sui.sendTo(pPlayer)
end

function LifeDayFestival:pickShopItem(key)
	for i = 1, #self.shop do
		if (self.shop[i].pick == key) then
			return self.shop[i]
		end
	end

	return nil
end

function LifeDayFestival:pickChosen(pPlayer, pSui, eventIndex, args)
	if (pPlayer == nil or eventIndex == 1) then
		return
	end

	local key = readScreenPlayData(pPlayer, "LifeDayFestival", "pick")
	local pick = self.picks[key]
	local item = self:pickShopItem(key)

	if (pick == nil or item == nil) then
		return
	end

	local choice = pick.items[(tonumber(args) or -1) + 1]

	if (choice == nil) then
		return
	end

	if (not self:isRunning()) then
		CreatureObject(pPlayer):sendSystemMessage("The Life Day festival is over.")
		return
	end

	if (self:getEarned(pPlayer) < self.vaultUnlock) then
		CreatureObject(pPlayer):sendSystemMessage("The winter vault opens once you have earned " .. self.vaultUnlock .. " Festive Tokens in all. You have earned " .. self:getEarned(pPlayer) .. ".")
		return
	end

	-- a pick entry can carry a price multiplier as its third value
	local cost = item.cost * (choice[3] or 1)
	local tokens = self:getTokens(pPlayer)

	if (tokens < cost) then
		CreatureObject(pPlayer):sendSystemMessage("That costs " .. cost .. " Festive Tokens. You have " .. tokens .. ".")
		return
	end

	local pInventory = SceneObject(pPlayer):getSlottedObject("inventory")

	if (pInventory == nil or SceneObject(pInventory):isContainerFullRecursive()) then
		CreatureObject(pPlayer):sendSystemMessage("Your inventory is full. Make some room and try again.")
		return
	end

	-- the item template name goes straight to createLoot, which makes exactly that item
	if (createLoot(pInventory, choice[1], pick.level, true) == 0) then
		CreatureObject(pPlayer):sendSystemMessage("The Gift Keeper could not find that item. No tokens were taken.")
		return
	end

	local left = self:addTokens(pPlayer, -cost)

	CreatureObject(pPlayer):sendSystemMessage("You trade " .. cost .. " Festive Tokens for: " .. choice[2] .. ". You have " .. left .. " left.")
end

-- /server tokens <name> <amount> (admin level 15): puts tokens back (or takes them) without counting them as earned
function LifeDayFestival:adminGrant(pAdmin, pTarget, amount)
	if (pAdmin == nil or pTarget == nil) then
		return
	end

	local left = self:addTokens(pTarget, amount, true)

	CreatureObject(pAdmin):sendSystemMessage("Gave " .. amount .. " Festive Tokens to " .. CreatureObject(pTarget):getFirstName() .. ". They now have " .. left .. ".")
	CreatureObject(pTarget):sendSystemMessage("You were given " .. amount .. " Festive Tokens. You now have " .. left .. ".")
end

-----------------------------------------------------------------------------------------------
-- presents
-----------------------------------------------------------------------------------------------
function LifeDayFestival:spawnPresent(index)
	-- Events can run in a different script state than the one that started the festival, where the list of spots was never built
	if (#self.presentPlaces == 0) then
		self:buildPresentPlaces()
	end

	local place = self.presentPlaces[index]

	if (place == nil or not isZoneEnabled(place.zone) or not self:isRunning()) then
		return
	end

	local parent = 0

	if (place.cell ~= nil) then
		parent = place.cell
	elseif (place.stationCell ~= nil) then
		local pStation = getSceneObject(HydianCrossroads.stationId)
		local pCell = nil

		if (pStation ~= nil) then
			pCell = BuildingObject(pStation):getCell(place.stationCell)
		end

		if (pCell == nil) then
			printf("LifeDayFestival: no present at %s: the room is not loaded\n", place.label)
			return
		end

		parent = SceneObject(pCell):getObjectID()
	end

	local angle = math.rad(getRandomNumber(0, 359))
	local radius = place.rMin + (place.rMax - place.rMin) * getRandomNumber(0, 100) / 100
	local px = place.x + math.cos(angle) * radius
	local py = place.y + math.sin(angle) * radius

	local pz = place.z

	-- Outside a starport: take a spot on the planet's walkable ground (not inside a building or a wall; a planet without a
	-- navigation mesh gives a random spot within the radius, as before). Inside, the spot is the one the shuttle
	-- pilot stands on, which is always floor.
	if (parent == 0 and place.ring ~= nil) then
		-- 25 m from the landing centre, at ground level: try spots around the circle until one is open ground (not a roof, which is
		-- several metres above the landing point) and really about 25 m out
		local found = false
		local start = getRandomNumber(0, 359)

		for step = 0, 11 do
			local a = math.rad(start + step * 30)
			local cx = place.x + math.cos(a) * place.ring
			local cy = place.y + math.sin(a) * place.ring
			local spot = getSpawnPointInArea(place.zone, cx, cy, 3)

			if (spot ~= nil) then
				local dx = spot[1] - place.x
				local dy = spot[3] - place.y
				local dist = math.sqrt(dx * dx + dy * dy)

				if (dist >= place.ring - 3 and dist <= place.ring + 3 and spot[2] <= place.z + 5) then
					px = spot[1]
					pz = spot[2]
					py = spot[3]
					found = true
					break
				end
			end
		end

		if (not found) then
			printf("LifeDayFestival: no open ground %d m from the landing at %s, using a spot near it\n", place.ring, place.label)
			local spot = getSpawnPointInArea(place.zone, place.x, place.y, place.rMax)

			if (spot ~= nil) then
				px = spot[1]
				pz = spot[2]
				py = spot[3]
			end
		end
	elseif (parent == 0 and place.rMax > 0) then
		local spot = getSpawnPointInArea(place.zone, place.x, place.y, place.rMax)

		if (spot ~= nil) then
			px = spot[1]
			pz = spot[2]
			py = spot[3]
		end
	end

	local pPresent = spawnSceneObject(place.zone, self.presentTemplate, px, pz, py, parent, math.rad(getRandomNumber(0, 359)))

	if (pPresent == nil) then
		printf("LifeDayFestival: could not place a present at %s\n", place.label)
		return
	end

	printf("LifeDayFestival: present %d at %s on %s: x %.1f z %.1f y %.1f%s\n", index, place.label, place.zone, px, pz, py, parent ~= 0 and (" cell " .. parent) or "")

	SceneObject(pPresent):setCustomObjectName("Life Day Present")
	writeData("LifeDayFestival:present:" .. index, SceneObject(pPresent):getObjectID())
	writeStringData("LifeDayFestival:presentSpot:" .. SceneObject(pPresent):getObjectID(), tostring(index))
	createEvent(self.presentGlowMs, "LifeDayFestival", "glowPresent", nil, tostring(SceneObject(pPresent):getObjectID()))
end

-- a sparkle on every present every few seconds so it is easier to spot; it stops once the present is gone
function LifeDayFestival:glowPresent(pNil, arg)
	local id = tonumber(arg)

	if (id == nil) then
		return
	end

	local pPresent = getSceneObject(id)

	if (pPresent == nil or not self:isRunning()) then
		return
	end

	SceneObject(pPresent):playEffect(self.presentGlowEffect, "")
	createEvent(self.presentGlowMs, "LifeDayFestival", "glowPresent", nil, arg)
end

function LifeDayFestival:respawnPresent(pNil, arg)
	local index = tonumber(arg)

	if (index ~= nil) then
		self:spawnPresent(index)
	end
end

function LifeDayFestival:openPresent(pPresent, pPlayer)
	if (pPresent == nil or pPlayer == nil) then
		return 0
	end

	if (not self:isRunning()) then
		CreatureObject(pPlayer):sendSystemMessage("The Life Day festival is over.")
		return 0
	end

	local pInventory = SceneObject(pPlayer):getSlottedObject("inventory")

	if (pInventory == nil or SceneObject(pInventory):isContainerFullRecursive()) then
		CreatureObject(pPlayer):sendSystemMessage("Your inventory is full. Make some room and try again.")
		return 0
	end

	local credits = getRandomNumber(self.presentMinCredits, self.presentMaxCredits)
	CreatureObject(pPlayer):addCashCredits(credits, true)

	local total = self:addTokens(pPlayer, self.presentTokens)
	local message = "You open the present: " .. credits .. " credits and " .. self.presentTokens .. " Festive Tokens (" .. total .. " in all)."

	if (getRandomNumber(1, 100) <= self.presentGiftChance) then
		if (createLoot(pInventory, "g_life_day_gifts", 300, true) ~= 0) then
			message = message .. " There is a gift inside too, check your inventory."
		end
	end

	CreatureObject(pPlayer):sendSystemMessage(message)

	local presentId = SceneObject(pPresent):getObjectID()
	local index = readStringData("LifeDayFestival:presentSpot:" .. presentId)

	deleteStringData("LifeDayFestival:presentSpot:" .. presentId)
	SceneObject(pPresent):destroyObjectFromWorld()
	SceneObject(pPresent):destroyObjectFromDatabase()

	if (index ~= nil and index ~= "") then
		deleteData("LifeDayFestival:present:" .. index)
		createEvent(self.presentRespawnMs, "LifeDayFestival", "respawnPresent", nil, index)
	end

	return 0
end

LifeDayPresentMenuComponent = { }

function LifeDayPresentMenuComponent:fillObjectMenuResponse(pSceneObject, pMenuResponse, pPlayer)
	LuaObjectMenuResponse(pMenuResponse):addRadialMenuItem(16, 3, "Open Present")
end

function LifeDayPresentMenuComponent:handleObjectMenuSelect(pSceneObject, pPlayer, selectedID)
	if (selectedID ~= 16 and selectedID ~= 20) then
		return 0
	end

	return LifeDayFestival:openPresent(pSceneObject, pPlayer)
end

-----------------------------------------------------------------------------------------------
-- Frostfang
-----------------------------------------------------------------------------------------------
function LifeDayFestival:spawnFrostfang()
	local f = self.frostfang

	if (not isZoneEnabled(f.planet) or not self:isRunning()) then
		return
	end

	local existing = readData("LifeDayFestival:frostfang")

	if (existing ~= nil and existing ~= 0 and getSceneObject(existing) ~= nil) then
		return
	end

	local pBoss = spawnMobile(f.planet, "frostfang", 0, f.x, f.z, f.y, f.heading, f.cell)

	if (pBoss == nil) then
		printf("LifeDayFestival: could not spawn Frostfang, trying again in a minute\n")
		createEvent(60 * 1000, "LifeDayFestival", "respawnFrostfang", nil, "")
		return
	end

	writeData("LifeDayFestival:frostfang", SceneObject(pBoss):getObjectID())
	createObserver(OBJECTDESTRUCTION, "LifeDayFestival", "frostfangKilled", pBoss)
end

function LifeDayFestival:respawnFrostfang(pNil, arg)
	self:spawnFrostfang()
end

function LifeDayFestival:frostfangKilled(pBoss, pKiller)
	if (pBoss == nil) then
		return 1
	end

	deleteData("LifeDayFestival:frostfang")

	local dealers = CreatureObject(pBoss):getDamageDealerList()
	local names = {}

	if (dealers ~= nil) then
		for i = 1, #dealers do
			local pPlayer = dealers[i]

			if (pPlayer ~= nil and SceneObject(pPlayer):isPlayerCreature()) then
				local total = self:addTokens(pPlayer, self.frostfangTokens)

				names[#names + 1] = CreatureObject(pPlayer):getFirstName()
				CreatureObject(pPlayer):sendSystemMessage("Frostfang falls. You earn " .. self.frostfangTokens .. " Festive Tokens (" .. total .. " in all).")
			end
		end
	end

	createEvent(self.frostfangRespawnMs, "LifeDayFestival", "respawnFrostfang", nil, "")

	return 1
end

-----------------------------------------------------------------------------------------------
-- Life Day Crate
-----------------------------------------------------------------------------------------------
LifeDayCrateMenuComponent = { }

function LifeDayCrateMenuComponent:fillObjectMenuResponse(pSceneObject, pMenuResponse, pPlayer)
	LuaObjectMenuResponse(pMenuResponse):addRadialMenuItem(16, 3, "Open Life Day Crate")
end

function LifeDayCrateMenuComponent:handleObjectMenuSelect(pSceneObject, pPlayer, selectedID)
	if (selectedID ~= 16 and selectedID ~= 20) then
		return 0
	end

	if (pSceneObject == nil or pPlayer == nil) then
		return 0
	end

	if (not SceneObject(pSceneObject):isASubChildOf(pPlayer)) then
		CreatureObject(pPlayer):sendSystemMessage("The crate must be in your inventory to open it.")
		return 0
	end

	local pInventory = SceneObject(pPlayer):getSlottedObject("inventory")

	if (pInventory == nil) then
		return 0
	end

	if (SceneObject(pInventory):isContainerFullRecursive()) then
		CreatureObject(pPlayer):sendSystemMessage("Your inventory is full. Make some room and try again.")
		return 0
	end

	for i = 1, 3 do
		createLoot(pInventory, "g_life_day_gifts", 300, true)
	end

	createLoot(pInventory, "armor_attachments", 300, false)
	createLoot(pInventory, "clothing_attachments", 300, false)

	SceneObject(pSceneObject):destroyObjectFromWorld()
	SceneObject(pSceneObject):destroyObjectFromDatabase()
	CreatureObject(pPlayer):playEffect("clienteffect/level_granted.cef", "")
	CreatureObject(pPlayer):sendSystemMessage("Happy Life Day! The crate held three gifts and two attachments.")

	return 0
end

-----------------------------------------------------------------------------------------------
-- Frostfang's horn
-----------------------------------------------------------------------------------------------
LifeDayHornMenuComponent = { }

function LifeDayHornMenuComponent:fillObjectMenuResponse(pSceneObject, pMenuResponse, pPlayer)
	LuaObjectMenuResponse(pMenuResponse):addRadialMenuItem(20, 3, "Sound the Horn")
end

function LifeDayHornMenuComponent:handleObjectMenuSelect(pSceneObject, pPlayer, selectedID)
	if (selectedID ~= 16 and selectedID ~= 20) then
		return 0
	end

	if (pSceneObject == nil or pPlayer == nil) then
		return 0
	end

	if (not SceneObject(pSceneObject):isASubChildOf(pPlayer)) then
		CreatureObject(pPlayer):sendSystemMessage("The horn must be in your inventory to sound it.")
		return 0
	end

	return LifeDayFestival:soundHorn(pPlayer)
end

function LifeDayFestival:soundHorn(pPlayer)
	if (not self:isRunning()) then
		CreatureObject(pPlayer):sendSystemMessage("The horn is silent. Its magic only lasts while the Life Day festival does.")
		return 0
	end

	if (CreatureObject(pPlayer):isDead() or CreatureObject(pPlayer):isIncapacitated()) then
		return 0
	end

	if (SceneObject(pPlayer):getParentID() ~= 0) then
		CreatureObject(pPlayer):sendSystemMessage("Frostfang will not come indoors. Sound the horn outside.")
		return 0
	end

	local now = getTimestamp()
	local ready = tonumber(readScreenPlayData(pPlayer, "LifeDayFestival", "hornReady")) or 0

	if (now < ready) then
		local left = ready - now

		CreatureObject(pPlayer):sendSystemMessage("The horn is still cold. You can sound it again in " .. math.floor(left / 60) .. " minutes " .. (left % 60) .. " seconds.")
		return 0
	end

	-- the blessing is once per player: while it lasts no horn (the player may carry several) can sound again or renew it
	local blessedUntil = tonumber(readScreenPlayData(pPlayer, "LifeDayFestival", "blessedUntil")) or 0

	if (now < blessedUntil) then
		CreatureObject(pPlayer):sendSystemMessage("Frostfang's Blessing is already upon you. It does not stack, and a horn can't renew it.")
		return 0
	end

	local playerId = SceneObject(pPlayer):getObjectID()
	local existing = readData("LifeDayFestival:ally:" .. playerId)

	if (existing ~= nil and existing ~= 0 and getSceneObject(existing) ~= nil) then
		CreatureObject(pPlayer):sendSystemMessage("Frostfang is already fighting beside you.")
		return 0
	end

	local x = SceneObject(pPlayer):getWorldPositionX() + 3
	local z = SceneObject(pPlayer):getWorldPositionZ()
	local y = SceneObject(pPlayer):getWorldPositionY() + 3
	local pAlly = spawnMobile(SceneObject(pPlayer):getZoneName(), "frostfang_ally", 0, x, z, y, 0, 0)

	if (pAlly == nil) then
		CreatureObject(pPlayer):sendSystemMessage("Nothing answers the horn. Try again in a moment.")
		return 0
	end

	writeScreenPlayData(pPlayer, "LifeDayFestival", "hornReady", tostring(now + self.hornCooldownSeconds))
	writeScreenPlayData(pPlayer, "LifeDayFestival", "blessedUntil", tostring(now + self.buffSeconds))

	local allyId = SceneObject(pAlly):getObjectID()

	writeData("LifeDayFestival:ally:" .. playerId, allyId)
	AiAgent(pAlly):setFollowObject(pPlayer)
	CreatureObject(pPlayer):addAttributeBuff("life_day_horn_buff", self.buffSeconds, self.buffAmount)
	CreatureObject(pPlayer):sendSystemMessage("The horn sounds, and Frostfang answers. He will fight beside you for " .. self.allySeconds .. " seconds, and the horn's call strengthens you for " .. math.floor(self.buffSeconds / 60) .. " minutes. The horn can be sounded again in " .. math.floor(self.hornCooldownSeconds / 60) .. " minutes.")

	createEvent(self.allyTickMs, "LifeDayFestival", "allyTick", nil, allyId .. ":" .. playerId .. ":" .. math.floor(self.allySeconds * 1000 / self.allyTickMs))

	return 0
end

-- Every few seconds: send Frostfang at whatever creature the owner is fighting, and send him home when time is up, the
-- owner is gone or down, or the festival has ended.
function LifeDayFestival:allyTick(pNil, arg)
	local allyId, playerId, ticks = string.match(arg or "", "^(%d+):(%d+):(%d+)$")

	if (allyId == nil) then
		return
	end

	allyId = tonumber(allyId)
	playerId = tonumber(playerId)
	ticks = tonumber(ticks)

	local pAlly = getSceneObject(allyId)

	if (pAlly == nil) then
		deleteData("LifeDayFestival:ally:" .. playerId)
		return
	end

	local pPlayer = getSceneObject(playerId)
	local done = ticks <= 0 or pPlayer == nil or not self:isRunning()

	if (not done) then
		done = CreatureObject(pPlayer):isDead() or SceneObject(pAlly):getZoneName() ~= SceneObject(pPlayer):getZoneName()
	end

	if (done) then
		if (pPlayer ~= nil) then
			CreatureObject(pPlayer):sendSystemMessage("Frostfang fades into the snow.")
		end

		deleteData("LifeDayFestival:ally:" .. playerId)
		SceneObject(pAlly):destroyObjectFromWorld()
		return
	end

	local pTarget = CreatureObject(pPlayer):getMainDefender()

	if (pTarget ~= nil and SceneObject(pTarget):isAiAgent() and not CreatureObject(pTarget):isDead()) then
		AiAgent(pAlly):setDefender(pTarget)
	end

	createEvent(self.allyTickMs, "LifeDayFestival", "allyTick", nil, allyId .. ":" .. playerId .. ":" .. (ticks - 1))
end
