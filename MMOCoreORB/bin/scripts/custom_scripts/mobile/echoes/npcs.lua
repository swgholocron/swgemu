-- Friendly / story NPCs for the Echoes unlock. All appearances are vanilla client templates.

echoes_archivist = Creature:new {
	objectName = "@npc_name:human_base_male",
	customName = "Tolan Vey, Temple Archivist",
	mobType = MOB_NPC,
	level = 50,
	chanceHit = 1,
	damageMin = 300,
	damageMax = 400,
	baseXp = 0,
	baseHAM = 20000,
	baseHAMmax = 20000,
	pvpBitmask = NONE,
	creatureBitmask = NONE,
	optionsBitmask = INVULNERABLE + CONVERSABLE,
	diet = HERBIVORE,

	templates = {"object/mobile/dressed_philosopher.iff"},
	lootGroups = {},
	primaryWeapon = "unarmed",
	secondaryWeapon = "none",
	conversationTemplate = "echoesArchivistConvoTemplate",
	primaryAttacks = {},
	secondaryAttacks = {}
}

CreatureTemplates:addCreatureTemplate(echoes_archivist, "echoes_archivist")

echoes_hermit = Creature:new {
	objectName = "@npc_name:human_base_male",
	customName = "Oren Kaal",
	mobType = MOB_NPC,
	level = 50,
	chanceHit = 1,
	damageMin = 300,
	damageMax = 400,
	baseXp = 0,
	baseHAM = 20000,
	baseHAMmax = 20000,
	pvpBitmask = NONE,
	creatureBitmask = NONE,
	optionsBitmask = INVULNERABLE + CONVERSABLE,
	diet = HERBIVORE,

	templates = {"object/mobile/dressed_hermit_of_tatooine.iff"},
	lootGroups = {},
	primaryWeapon = "unarmed",
	secondaryWeapon = "none",
	conversationTemplate = "echoesHermitConvoTemplate",
	primaryAttacks = {},
	secondaryAttacks = {}
}

CreatureTemplates:addCreatureTemplate(echoes_hermit, "echoes_hermit")

echoes_spirit = Creature:new {
	objectName = "@npc_name:twilek_base_female",
	customName = "Spirit of Ilyra Venn",
	mobType = MOB_NPC,
	level = 50,
	chanceHit = 1,
	damageMin = 300,
	damageMax = 400,
	baseXp = 0,
	baseHAM = 20000,
	baseHAMmax = 20000,
	pvpBitmask = NONE,
	creatureBitmask = NONE,
	optionsBitmask = INVULNERABLE,
	diet = HERBIVORE,

	templates = {"object/mobile/dressed_jedi_trainer_twilek_female_01.iff"},
	lootGroups = {},
	primaryWeapon = "unarmed",
	secondaryWeapon = "none",
	conversationTemplate = "",
	primaryAttacks = {},
	secondaryAttacks = {}
}

CreatureTemplates:addCreatureTemplate(echoes_spirit, "echoes_spirit")

-- Trial of Restraint: attackable but never starts a fight. Attacking it fails the trial.
echoes_brawler = Creature:new {
	objectName = "@npc_name:trandoshan_base_male",
	customName = "Grask the Loudmouth",
	mobType = MOB_NPC,
	socialGroup = "thug",
	level = 20,
	chanceHit = 0.3,
	damageMin = 50,
	damageMax = 80,
	baseXp = 0,
	baseHAM = 5000,
	baseHAMmax = 5000,
	pvpBitmask = ATTACKABLE,
	creatureBitmask = NONE,
	optionsBitmask = 0,
	diet = HERBIVORE,

	templates = {"object/mobile/dressed_criminal_thug_trandoshan_male_01.iff"},
	lootGroups = {},
	primaryWeapon = "unarmed",
	secondaryWeapon = "none",
	conversationTemplate = "",
	primaryAttacks = brawlermid,
	secondaryAttacks = {}
}

CreatureTemplates:addCreatureTemplate(echoes_brawler, "echoes_brawler")

-- Trial of Compassion variants. Same conversation, the handler changes the text per variant.
echoes_wounded_smuggler = Creature:new {
	objectName = "@npc_name:human_base_female",
	customName = "Wounded Smuggler",
	mobType = MOB_NPC,
	level = 10,
	chanceHit = 1,
	damageMin = 50,
	damageMax = 60,
	baseXp = 0,
	baseHAM = 2000,
	baseHAMmax = 2000,
	pvpBitmask = NONE,
	creatureBitmask = NONE,
	optionsBitmask = INVULNERABLE + CONVERSABLE,
	diet = HERBIVORE,

	templates = {"object/mobile/dressed_criminal_smuggler_human_female_01.iff"},
	lootGroups = {},
	primaryWeapon = "unarmed",
	secondaryWeapon = "none",
	conversationTemplate = "echoesWoundedConvoTemplate",
	primaryAttacks = {},
	secondaryAttacks = {}
}

CreatureTemplates:addCreatureTemplate(echoes_wounded_smuggler, "echoes_wounded_smuggler")

echoes_wounded_farmer = Creature:new {
	objectName = "@npc_name:human_base_male",
	customName = "Injured Moisture Farmer",
	mobType = MOB_NPC,
	level = 10,
	chanceHit = 1,
	damageMin = 50,
	damageMax = 60,
	baseXp = 0,
	baseHAM = 2000,
	baseHAMmax = 2000,
	pvpBitmask = NONE,
	creatureBitmask = NONE,
	optionsBitmask = INVULNERABLE + CONVERSABLE,
	diet = HERBIVORE,

	templates = {"object/mobile/dressed_quest_farmer.iff"},
	lootGroups = {},
	primaryWeapon = "unarmed",
	secondaryWeapon = "none",
	conversationTemplate = "echoesWoundedConvoTemplate",
	primaryAttacks = {},
	secondaryAttacks = {}
}

CreatureTemplates:addCreatureTemplate(echoes_wounded_farmer, "echoes_wounded_farmer")
