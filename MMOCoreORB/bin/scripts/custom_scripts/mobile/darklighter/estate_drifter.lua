-- Darklighter estate force users. One drifter is a real fight for a fully templated player, two together are almost
-- impossible, and a third means the player should run. They share no social group and do not call for help, so a pull
-- brings only the ones that notice the player on their own; the screenplay spreads them out so the 2nd and 3rd join only
-- when the player runs into their area.

estate_force_drifter = Creature:new {
	objectName = "",
	customName = "a Forsaken Force Drifter",
	socialGroup = "darklighter", -- friendly to the estate NPCs (no PACK flag, so drifters never call each other in)
	faction = "",
	level = 200,
	chanceHit = 16,
	damageMin = 1100,
	damageMax = 1800,
	baseXp = 12000,
	baseHAM = 150000,
	baseHAMmax = 200000,
	armor = 3,
	resists = {55,55,60,50,50,30,90,30,-1},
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
	templates = {"object/mobile/dressed_forsaken_force_drifter.iff"},
	lootGroups = {
		{ groups = { {group = "armor_attachments", chance = 5000000}, {group = "weapon_attachments", chance = 5000000} }, lootChance = 2000000 },
		-- Jedi Reliquary: 20% chance of one roll
		{ groups = { {group = "jedi_reliquary", chance = 10000000} }, lootChance = 2000000 },
		-- Silver crate: 15%
		{ groups = { {group = "tierone", chance = 10000000} }, lootChance = 1500000 },
		-- Gold crate: 8%
		{ groups = { {group = "tiertwo", chance = 10000000} }, lootChance = 800000 },
		-- Junk: 40%
		{ groups = { {group = "junk", chance = 10000000} }, lootChance = 4000000 }
	},
	-- The server reads primaryWeapon and primaryAttacks (not weapons and attacks). A crafted-type saber, so the blade color applies.
	primaryWeapon = "dark_jedi_weapons_gen4",
	secondaryWeapon = "unarmed",
	lightsaberColor = 0,
	conversationTemplate = "",
	primaryAttacks = merge(lightsabermaster,forcepowermaster),
	secondaryAttacks = { }
}

CreatureTemplates:addCreatureTemplate(estate_force_drifter, "estate_force_drifter")

-- The leader: 25% more level, health and damage than a regular drifter. Besides the chest it guards, it carries the Jedi Reliquary.
estate_force_drifter_leader = Creature:new {
	objectName = "",
	customName = "a Forsaken Force Drifter Leader",
	socialGroup = "darklighter", -- friendly to the estate NPCs (no PACK flag, so drifters never call each other in)
	faction = "",
	level = 250,
	chanceHit = 16,
	damageMin = 1375,
	damageMax = 2250,
	baseXp = 24000,
	baseHAM = 187500,
	baseHAMmax = 250000,
	armor = 3,
	resists = {55,55,60,50,50,30,90,30,-1},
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
	templates = {"object/mobile/dressed_forsaken_force_drifter.iff"},
	lootGroups = {
		-- Jedi Reliquary, rolled twice: 50% for the first, 10% for the second
		{ groups = { {group = "jedi_reliquary", chance = 10000000} }, lootChance = 5000000 },
		{ groups = { {group = "jedi_reliquary", chance = 10000000} }, lootChance = 1000000 },
		-- Silver crate: 40%
		{ groups = { {group = "tierone", chance = 10000000} }, lootChance = 4000000 },
		-- Platinum crate: 25%
		{ groups = { {group = "tierthree", chance = 10000000} }, lootChance = 2500000 },
		-- Junk: 60%
		{ groups = { {group = "junk", chance = 10000000} }, lootChance = 6000000 }
	},
	-- The server reads primaryWeapon and primaryAttacks (not weapons and attacks). A crafted-type saber, so the blade color applies.
	primaryWeapon = "dark_jedi_weapons_gen4",
	secondaryWeapon = "unarmed",
	lightsaberColor = 0,
	conversationTemplate = "",
	primaryAttacks = merge(lightsabermaster,forcepowermaster),
	secondaryAttacks = { }
}

CreatureTemplates:addCreatureTemplate(estate_force_drifter_leader, "estate_force_drifter_leader")
