-- Bounty Hunt Board (custom_scripts/screenplays/bounty_board.lua): the Bounty Officer who runs the board at Hydian
-- Crossroads and the five tiers of bounty target. The board gives each target its own name when it posts one; these
-- templates only set strength, looks and loot. Tier 1 is a street thug, tier 5 is a legend.

hydian_bounty_officer = Creature:new {
	objectName = "",
	customName = "Rhesa Dorn (Bounty Officer)",
	mobType = MOB_NPC,
	socialGroup = "townsperson",
	faction = "townsperson",
	level = 4,
	chanceHit = 0.24,
	damageMin = 40,
	damageMax = 45,
	baseXp = 0,
	baseHAM = 113,
	baseHAMmax = 138,
	armor = 0,
	resists = {0,0,0,0,0,0,0,-1,-1},
	meatType = "",
	meatAmount = 0,
	hideType = "",
	hideAmount = 0,
	boneType = "",
	boneAmount = 0,
	milk = 0,
	tamingChance = 0,
	ferocity = 0,
	pvpBitmask = NONE,
	creatureBitmask = NONE,
	optionsBitmask = INVULNERABLE + CONVERSABLE,
	diet = HERBIVORE,
	templates = {"object/mobile/dressed_bountyhunter_trainer_01.iff"},
	lootGroups = {},
	primaryWeapon = "unarmed",
	secondaryWeapon = "none",
	conversationTemplate = "",
	primaryAttacks = {},
	secondaryAttacks = { }
}

CreatureTemplates:addCreatureTemplate(hydian_bounty_officer, "hydian_bounty_officer")

-- Tier 1: a street thug with a price on his head
bounty_target_1 = Creature:new {
	objectName = "",
	customName = "Bounty Target",
	socialGroup = "",
	faction = "",
	level = 60,
	chanceHit = 6,
	damageMin = 350,
	damageMax = 600,
	baseXp = 4800,
	baseHAM = 25000,
	baseHAMmax = 32000,
	armor = 1,
	resists = {20,20,20,20,20,20,20,20,-1},
	meatType = "",
	meatAmount = 0,
	hideType = "",
	hideAmount = 0,
	boneType = "",
	boneAmount = 0,
	milk = 0,
	tamingChance = 0,
	ferocity = 0,
	aggroRadius = 12,
	pvpBitmask = AGGRESSIVE + ATTACKABLE + ENEMY,
	creatureBitmask = KILLER,
	optionsBitmask = AIENABLED,
	diet = HERBIVORE,

	templates = {
		"object/mobile/dressed_mercenary_weak_hum_m.iff",
		"object/mobile/dressed_mercenary_weak_hum_f.iff",
		"object/mobile/dressed_mercenary_weak_rod_m.iff"
	},
	lootGroups = {
		{ groups = { {group = "tierone", chance = 10000000} }, lootChance = 10000000 }
	},
	primaryWeapon = "pirate_weapons_light",
	secondaryWeapon = "unarmed",
	conversationTemplate = "",
	primaryAttacks = merge(marksmanmaster,brawlermaster),
	secondaryAttacks = { }
}

CreatureTemplates:addCreatureTemplate(bounty_target_1, "bounty_target_1")

-- Tier 2: a hired gun
bounty_target_2 = Creature:new {
	objectName = "",
	customName = "Bounty Target",
	socialGroup = "",
	faction = "",
	level = 110,
	chanceHit = 10,
	damageMin = 700,
	damageMax = 1000,
	baseXp = 9000,
	baseHAM = 60000,
	baseHAMmax = 80000,
	armor = 2,
	resists = {35,35,35,35,25,25,50,25,-1},
	meatType = "",
	meatAmount = 0,
	hideType = "",
	hideAmount = 0,
	boneType = "",
	boneAmount = 0,
	milk = 0,
	tamingChance = 0,
	ferocity = 0,
	aggroRadius = 14,
	pvpBitmask = AGGRESSIVE + ATTACKABLE + ENEMY,
	creatureBitmask = KILLER,
	optionsBitmask = AIENABLED,
	diet = HERBIVORE,

	templates = {
		"object/mobile/dressed_mercenary_messanger_hum_m.iff",
		"object/mobile/dressed_mercenary_messanger_hum_f.iff",
		"object/mobile/dressed_mercenary_messanger_sullustan_m.iff",
		"object/mobile/dressed_bounty_hunter_zabrak_female_01.iff"
	},
	lootGroups = {
		{ groups = { {group = "tiertwo", chance = 10000000} }, lootChance = 10000000 },
		{ groups = { {group = "armor_attachments", chance = 5000000}, {group = "clothing_attachments", chance = 5000000} }, lootChance = 3000000 }
	},
	primaryWeapon = "pirate_weapons_medium",
	secondaryWeapon = "unarmed",
	conversationTemplate = "",
	primaryAttacks = merge(marksmanmaster,brawlermaster,pistoleermaster),
	secondaryAttacks = { }
}

CreatureTemplates:addCreatureTemplate(bounty_target_2, "bounty_target_2")

-- Tier 3: a seasoned killer
bounty_target_3 = Creature:new {
	objectName = "",
	customName = "Bounty Target",
	socialGroup = "",
	faction = "",
	level = 160,
	chanceHit = 15,
	damageMin = 900,
	damageMax = 1350,
	baseXp = 12500,
	baseHAM = 110000,
	baseHAMmax = 150000,
	armor = 3,
	resists = {50,50,60,55,30,30,90,35,10},
	meatType = "",
	meatAmount = 0,
	hideType = "",
	hideAmount = 0,
	boneType = "",
	boneAmount = 0,
	milk = 0,
	tamingChance = 0,
	ferocity = 0,
	aggroRadius = 16,
	pvpBitmask = AGGRESSIVE + ATTACKABLE + ENEMY,
	creatureBitmask = KILLER,
	optionsBitmask = AIENABLED,
	diet = HERBIVORE,
	scale = 1.1,

	templates = {
		"object/mobile/dressed_mercenary_elite_hum_m.iff",
		"object/mobile/dressed_mercenary_commander_zab_m.iff",
		"object/mobile/dressed_mercenary_commander_hum_m.iff"
	},
	lootGroups = {
		{ groups = { {group = "tierdiamond", chance = 10000000} }, lootChance = 10000000 },
		{ groups = { {group = "armor_attachments", chance = 4000000}, {group = "clothing_attachments", chance = 3000000}, {group = "weapon_attachments", chance = 3000000} }, lootChance = 5000000 },
		{ groups = { {group = "eliteWeaponsNamed", chance = 10000000} }, lootChance = 100000 }
	},
	primaryWeapon = "pirate_weapons_heavy",
	secondaryWeapon = "unarmed",
	conversationTemplate = "",
	primaryAttacks = merge(bountyhuntermaster,marksmanmaster,brawlermaster,pistoleermaster),
	secondaryAttacks = { }
}

CreatureTemplates:addCreatureTemplate(bounty_target_3, "bounty_target_3")

-- Tier 4: a famous name
bounty_target_4 = Creature:new {
	objectName = "",
	customName = "Bounty Target",
	socialGroup = "",
	faction = "",
	level = 220,
	chanceHit = 20,
	damageMin = 1500,
	damageMax = 2300,
	baseXp = 18000,
	baseHAM = 180000,
	baseHAMmax = 250000,
	armor = 3,
	resists = {60,60,70,65,40,40,100,45,15},
	meatType = "",
	meatAmount = 0,
	hideType = "",
	hideAmount = 0,
	boneType = "",
	boneAmount = 0,
	milk = 0,
	tamingChance = 0,
	ferocity = 0,
	aggroRadius = 18,
	pvpBitmask = AGGRESSIVE + ATTACKABLE + ENEMY,
	creatureBitmask = KILLER,
	optionsBitmask = AIENABLED,
	diet = HERBIVORE,
	scale = 1.25,

	templates = {
		"object/mobile/dressed_mercenary_destroyer_hum_m.iff",
		"object/mobile/dressed_mercenary_warlord_hum_m.iff",
		"object/mobile/dressed_mercenary_warlord_nikto_m.iff"
	},
	lootGroups = {
		{ groups = { {group = "tierdiamond", chance = 10000000} }, lootChance = 10000000 },
		{ groups = { {group = "tierdiamond", chance = 10000000} }, lootChance = 6000000 },
		{ groups = { {group = "armor_attachments", chance = 4000000}, {group = "clothing_attachments", chance = 3000000}, {group = "weapon_attachments", chance = 3000000} }, lootChance = 8000000 },
		{ groups = { {group = "eliteWeaponsNamed", chance = 10000000} }, lootChance = 400000 },
		{ groups = { {group = "eliteWearableMisc", chance = 10000000} }, lootChance = 300000 }
	},
	primaryWeapon = "pirate_weapons_heavy",
	secondaryWeapon = "unarmed",
	conversationTemplate = "",
	primaryAttacks = merge(bountyhuntermaster,marksmanmaster,brawlermaster,pistoleermaster,commandomaster,carbineermaster),
	secondaryAttacks = { }
}

CreatureTemplates:addCreatureTemplate(bounty_target_4, "bounty_target_4")

-- Tier 5: a legend of the underworld
bounty_target_5 = Creature:new {
	objectName = "",
	customName = "Bounty Target",
	socialGroup = "",
	faction = "",
	level = 280,
	chanceHit = 24,
	damageMin = 2300,
	damageMax = 3300,
	baseXp = 24000,
	baseHAM = 400000,
	baseHAMmax = 550000,
	armor = 3,
	resists = {70,70,75,70,50,50,100,55,20},
	meatType = "",
	meatAmount = 0,
	hideType = "",
	hideAmount = 0,
	boneType = "",
	boneAmount = 0,
	milk = 0,
	tamingChance = 0,
	ferocity = 0,
	aggroRadius = 20,
	pvpBitmask = AGGRESSIVE + ATTACKABLE + ENEMY,
	creatureBitmask = KILLER,
	optionsBitmask = AIENABLED,
	diet = HERBIVORE,
	scale = 1.4,

	templates = {
		"object/mobile/dressed_death_watch_silver.iff",
		"object/mobile/dressed_death_watch_gold.iff"
	},
	lootGroups = {
		{ groups = { {group = "tierdiamond", chance = 10000000} }, lootChance = 10000000 },
		{ groups = { {group = "tierthree", chance = 10000000} }, lootChance = 3000000 },
		{ groups = { {group = "armor_attachments", chance = 4000000}, {group = "clothing_attachments", chance = 3000000}, {group = "weapon_attachments", chance = 3000000} }, lootChance = 10000000 },
		{ groups = { {group = "eliteWeaponsNamed", chance = 10000000} }, lootChance = 1200000 },
		{ groups = { {group = "eliteWeaponsLegendary", chance = 10000000} }, lootChance = 300000 },
		{ groups = { {group = "eliteWearableMisc", chance = 10000000} }, lootChance = 900000 },
		{ groups = { {group = "eliteArmorSchematics", chance = 10000000} }, lootChance = 400000 }
	},
	primaryWeapon = "death_watch_commander_weapons",
	secondaryWeapon = "unarmed",
	conversationTemplate = "",
	primaryAttacks = merge(bountyhuntermaster,marksmanmaster,brawlermaster,pistoleermaster,commandomaster,carbineermaster),
	secondaryAttacks = { }
}

CreatureTemplates:addCreatureTemplate(bounty_target_5, "bounty_target_5")
