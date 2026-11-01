-- Shard guardians for the Echoes unlock. Tuned so a master of any profession can solo them
-- with some care, or a small group can do them easily.

echoes_dark_echo = Creature:new {
	objectName = "@npc_name:human_base_male",
	customName = "a Dark Echo",
	mobType = MOB_NPC,
	socialGroup = "dark_jedi",
	faction = "",
	level = 60,
	chanceHit = 0.6,
	damageMin = 400,
	damageMax = 550,
	baseXp = 5800,
	baseHAM = 13000,
	baseHAMmax = 15000,
	armor = 1,
	resists = {20,20,20,20,20,20,20,20,-1},
	pvpBitmask = AGGRESSIVE + ATTACKABLE + ENEMY,
	creatureBitmask = KILLER,
	optionsBitmask = AIENABLED,
	diet = HERBIVORE,

	templates = {"object/mobile/dressed_dark_jedi_human_male_01.iff"},
	lootGroups = {},
	primaryWeapon = "dark_jedi_weapons_gen2",
	secondaryWeapon = "unarmed",
	conversationTemplate = "",
	primaryAttacks = merge(fencermid, swordsmanmid),
	secondaryAttacks = {}
}

CreatureTemplates:addCreatureTemplate(echoes_dark_echo, "echoes_dark_echo")

echoes_ns_keeper = Creature:new {
	objectName = "@npc_name:human_base_female",
	customName = "Nightsister Relic-Keeper",
	mobType = MOB_NPC,
	socialGroup = "nightsister",
	faction = "nightsister",
	level = 60,
	chanceHit = 0.55,
	damageMin = 380,
	damageMax = 520,
	baseXp = 5800,
	baseHAM = 12000,
	baseHAMmax = 14000,
	armor = 1,
	resists = {10,10,10,40,40,40,40,40,-1},
	pvpBitmask = AGGRESSIVE + ATTACKABLE + ENEMY,
	creatureBitmask = PACK + KILLER,
	optionsBitmask = AIENABLED,
	diet = HERBIVORE,

	templates = {"object/mobile/dressed_dathomir_nightsister_spellweaver.iff"},
	lootGroups = {},
	primaryWeapon = "force_sword",
	secondaryWeapon = "force_sword_ranged",
	conversationTemplate = "",
	primaryAttacks = merge(fencermid, swordsmanmid),
	secondaryAttacks = forcewielder
}

CreatureTemplates:addCreatureTemplate(echoes_ns_keeper, "echoes_ns_keeper")

echoes_ns_guard = Creature:new {
	objectName = "@npc_name:human_base_female",
	customName = "Nightsister Guard",
	mobType = MOB_NPC,
	socialGroup = "nightsister",
	faction = "nightsister",
	level = 40,
	chanceHit = 0.4,
	damageMin = 250,
	damageMax = 340,
	baseXp = 3500,
	baseHAM = 6500,
	baseHAMmax = 8000,
	armor = 0,
	resists = {5,5,5,20,20,20,20,20,-1},
	pvpBitmask = AGGRESSIVE + ATTACKABLE + ENEMY,
	creatureBitmask = PACK + KILLER,
	optionsBitmask = AIENABLED,
	diet = HERBIVORE,

	templates = {"object/mobile/dressed_dathomir_nightsister_initiate.iff"},
	lootGroups = {},
	primaryWeapon = "force_sword",
	secondaryWeapon = "unarmed",
	conversationTemplate = "",
	primaryAttacks = merge(fencermid, swordsmanmid),
	secondaryAttacks = {}
}

CreatureTemplates:addCreatureTemplate(echoes_ns_guard, "echoes_ns_guard")

echoes_pod_scavenger = Creature:new {
	objectName = "@npc_name:human_base_male",
	customName = "a Pod Scavenger",
	mobType = MOB_NPC,
	socialGroup = "thug",
	faction = "thug",
	level = 30,
	chanceHit = 0.38,
	damageMin = 200,
	damageMax = 280,
	baseXp = 2600,
	baseHAM = 4500,
	baseHAMmax = 5500,
	armor = 0,
	resists = {10,10,10,10,10,10,10,-1,-1},
	pvpBitmask = AGGRESSIVE + ATTACKABLE + ENEMY,
	creatureBitmask = PACK + KILLER,
	optionsBitmask = AIENABLED,
	diet = HERBIVORE,

	templates = {"object/mobile/dressed_tatooine_scavenger.iff"},
	lootGroups = {},
	primaryWeapon = "pirate_weapons_medium",
	secondaryWeapon = "unarmed",
	conversationTemplate = "",
	primaryAttacks = merge(marksmanmid, brawlermid),
	secondaryAttacks = {}
}

CreatureTemplates:addCreatureTemplate(echoes_pod_scavenger, "echoes_pod_scavenger")
