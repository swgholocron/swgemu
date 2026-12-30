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
	resists = {55,55,60,50,50,30,90,30,34},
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
		-- Every kill drops 2 to 5 items: two guaranteed junk rolls plus up to three more
		{ groups = { {group = "junk", chance = 10000000} }, lootChance = 10000000 },
		{ groups = { {group = "junk", chance = 10000000} }, lootChance = 10000000 },
		-- Armor or weapon attachment: 20%
		{ groups = { {group = "armor_attachments", chance = 5000000}, {group = "weapon_attachments", chance = 5000000} }, lootChance = 2000000 },
		-- Jedi Reliquary: 20%
		{ groups = { {group = "jedi_reliquary", chance = 10000000} }, lootChance = 2000000 },
		-- Silver crate (65%) or gold crate (35%): 23% to get a crate at all
		{ groups = { {group = "tierone", chance = 6500000}, {group = "tiertwo", chance = 3500000} }, lootChance = 2300000 }
	},
	-- The server reads primaryWeapon and primaryAttacks (not weapons and attacks). A crafted-type saber, so the blade color applies.
	primaryWeapon = "dark_jedi_weapons_gen4",
	-- Same as the stock dark Jedi: the ranged variant of the same saber, so they always hold a lightsaber (never fists) and use force powers at range
	secondaryWeapon = "dark_jedi_weapons_ranged",
	lightsaberColor = 0,
	conversationTemplate = "",
	primaryAttacks = merge(lightsabermaster,forcepowermaster),
	secondaryAttacks = forcepowermaster
}

CreatureTemplates:addCreatureTemplate(estate_force_drifter, "estate_force_drifter")

-- The leader: 25% more level, health and damage than a regular drifter. Besides the chest it guards, it carries the Jedi Reliquary.
estate_force_drifter_leader = Creature:new {
	scale = 1.25, -- 25% bigger than the regular drifters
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
	resists = {55,55,60,50,50,30,90,30,34},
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
		-- Every kill drops 2 to 5 items: a guaranteed junk roll and crate, plus up to three more
		{ groups = { {group = "junk", chance = 10000000} }, lootChance = 10000000 },
		-- Silver crate (60%) or platinum crate (40%): always
		{ groups = { {group = "tierone", chance = 6000000}, {group = "tierthree", chance = 4000000} }, lootChance = 10000000 },
		-- Jedi Reliquary, rolled twice: 50% for the first, 10% for the second
		{ groups = { {group = "jedi_reliquary", chance = 10000000} }, lootChance = 5000000 },
		{ groups = { {group = "jedi_reliquary", chance = 10000000} }, lootChance = 1000000 },
		-- Extra junk: 60%
		{ groups = { {group = "junk", chance = 10000000} }, lootChance = 6000000 }
	},
	-- The server reads primaryWeapon and primaryAttacks (not weapons and attacks). A crafted-type saber, so the blade color applies.
	primaryWeapon = "dark_jedi_weapons_gen4",
	-- Same as the stock dark Jedi: the ranged variant of the same saber, so they always hold a lightsaber (never fists) and use force powers at range
	secondaryWeapon = "dark_jedi_weapons_ranged",
	lightsaberColor = 0,
	conversationTemplate = "",
	primaryAttacks = merge(lightsabermaster,forcepowermaster),
	secondaryAttacks = forcepowermaster
}

CreatureTemplates:addCreatureTemplate(estate_force_drifter_leader, "estate_force_drifter_leader")
