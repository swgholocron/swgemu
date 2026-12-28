-- Scout and Ranger Ambush Hunts (custom_scripts/screenplays/ambush_hunts.lua): the three tiers of wary quarry.
-- They are not aggressive: they leave a hunter alone until they are hit. The hunt script bolts them away from anyone
-- who isn't concealed, so only a hidden, prone Scout or Ranger gets close enough to strike first.

ambush_quarry_1 = Creature:new {
	objectName = "",
	customName = "Ghost Panther",
	socialGroup = "",
	faction = "",
	mobType = MOB_CARNIVORE,
	level = 140,
	chanceHit = 14,
	damageMin = 900,
	damageMax = 1400,
	baseXp = 15000,
	baseHAM = 90000,
	baseHAMmax = 120000,
	armor = 2,
	resists = {40,40,40,40,40,40,40,40,-1},
	meatType = "",
	meatAmount = 0,
	hideType = "",
	hideAmount = 0,
	boneType = "",
	boneAmount = 0,
	milk = 0,
	tamingChance = 0,
	ferocity = 0,
	aggroRadius = 0,
	pvpBitmask = ATTACKABLE,
	creatureBitmask = KILLER,
	optionsBitmask = AIENABLED,
	diet = CARNIVORE,
	scale = 1.2,

	templates = {"object/mobile/crimson_sand_panther.iff"},
	lootGroups = {
		{ groups = { {group = "tiertwo", chance = 10000000} }, lootChance = 10000000 },
		{ groups = { {group = "armor_attachments", chance = 4000000}, {group = "clothing_attachments", chance = 3000000}, {group = "weapon_attachments", chance = 3000000} }, lootChance = 4000000 }
	},
	primaryWeapon = "unarmed",
	secondaryWeapon = "none",
	conversationTemplate = "",
	primaryAttacks = { {"creatureareableeding",""}, {"blindattack",""} },
	secondaryAttacks = { }
}

CreatureTemplates:addCreatureTemplate(ambush_quarry_1, "ambush_quarry_1")

ambush_quarry_2 = Creature:new {
	objectName = "",
	customName = "Dune King Kimogila",
	socialGroup = "",
	faction = "",
	mobType = MOB_CARNIVORE,
	level = 210,
	chanceHit = 19,
	damageMin = 1600,
	damageMax = 2400,
	baseXp = 20000,
	baseHAM = 220000,
	baseHAMmax = 300000,
	armor = 3,
	resists = {55,55,60,55,45,45,90,45,10},
	meatType = "",
	meatAmount = 0,
	hideType = "",
	hideAmount = 0,
	boneType = "",
	boneAmount = 0,
	milk = 0,
	tamingChance = 0,
	ferocity = 0,
	aggroRadius = 0,
	pvpBitmask = ATTACKABLE,
	creatureBitmask = KILLER,
	optionsBitmask = AIENABLED,
	diet = CARNIVORE,
	scale = 1.15,

	templates = {"object/mobile/giant_dune_kimogila.iff"},
	lootGroups = {
		{ groups = { {group = "tierdiamond", chance = 10000000} }, lootChance = 10000000 },
		{ groups = { {group = "armor_attachments", chance = 4000000}, {group = "clothing_attachments", chance = 3000000}, {group = "weapon_attachments", chance = 3000000} }, lootChance = 7000000 },
		{ groups = { {group = "eliteWeaponsNamed", chance = 10000000} }, lootChance = 300000 }
	},
	primaryWeapon = "unarmed",
	secondaryWeapon = "none",
	conversationTemplate = "",
	primaryAttacks = { {"creatureareableeding",""}, {"blindattack",""} },
	secondaryAttacks = { }
}

CreatureTemplates:addCreatureTemplate(ambush_quarry_2, "ambush_quarry_2")

ambush_quarry_3 = Creature:new {
	objectName = "",
	customName = "Elder Krayt Stalker",
	socialGroup = "",
	faction = "",
	mobType = MOB_CARNIVORE,
	level = 290,
	chanceHit = 25,
	damageMin = 2600,
	damageMax = 3800,
	baseXp = 26000,
	baseHAM = 520000,
	baseHAMmax = 650000,
	armor = 3,
	resists = {70,70,75,70,55,55,100,55,20},
	meatType = "",
	meatAmount = 0,
	hideType = "",
	hideAmount = 0,
	boneType = "",
	boneAmount = 0,
	milk = 0,
	tamingChance = 0,
	ferocity = 0,
	aggroRadius = 0,
	pvpBitmask = ATTACKABLE,
	creatureBitmask = KILLER,
	optionsBitmask = AIENABLED,
	diet = CARNIVORE,
	scale = 1.0,

	templates = {"object/mobile/krayt_dragon.iff"},
	lootGroups = {
		{ groups = { {group = "tierdiamond", chance = 10000000} }, lootChance = 10000000 },
		{ groups = { {group = "tierthree", chance = 10000000} }, lootChance = 3000000 },
		{ groups = { {group = "armor_attachments", chance = 4000000}, {group = "clothing_attachments", chance = 3000000}, {group = "weapon_attachments", chance = 3000000} }, lootChance = 10000000 },
		{ groups = { {group = "eliteWeaponsNamed", chance = 10000000} }, lootChance = 1000000 },
		{ groups = { {group = "eliteWearableMisc", chance = 10000000} }, lootChance = 800000 }
	},
	primaryWeapon = "unarmed",
	secondaryWeapon = "none",
	conversationTemplate = "",
	primaryAttacks = { {"creatureareableeding",""}, {"blindattack",""} },
	secondaryAttacks = { }
}

CreatureTemplates:addCreatureTemplate(ambush_quarry_3, "ambush_quarry_3")
