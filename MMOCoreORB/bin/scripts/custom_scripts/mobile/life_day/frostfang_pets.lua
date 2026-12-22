-- Frostfang's two smaller forms (custom_scripts/screenplays/life_day_festival.lua):
--   frostfang_pup   the pet from the Frostfang Pup Deed: a small wampa (the deed and datapad icon are the Woolamander's, the client has no wampa pet icon)
--   frostfang_ally  the spirit the Frostfang horn calls: it follows the horn's owner and fights what they fight for a minute
frostfang_pup = Creature:new {
	customName = "Frostfang Pup",
	socialGroup = "wampa",
	faction = "",
	mobType = MOB_CARNIVORE,
	level = 60,
	chanceHit = 0.6,
	damageMin = 380,
	damageMax = 520,
	baseXp = 0,
	baseHAM = 21000,
	baseHAMmax = 24000,
	armor = 1,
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
	pvpBitmask = ATTACKABLE,
	creatureBitmask = NONE,
	optionsBitmask = AIENABLED,
	diet = CARNIVORE,
	scale = 1.5,

	templates = {"object/mobile/wampa.iff"},
	lootGroups = {},
	primaryWeapon = "unarmed",
	secondaryWeapon = "none",
	conversationTemplate = "",
	primaryAttacks = {},
	secondaryAttacks = { }
}

CreatureTemplates:addCreatureTemplate(frostfang_pup, "frostfang_pup")

frostfang_ally = Creature:new {
	customName = "Frostfang (summoned)",
	socialGroup = "frostfang_ally",
	pvpFaction = "",
	faction = "",
	level = 250,
	chanceHit = 100,
	damageMin = 1400,
	damageMax = 2400,
	baseXp = 0,
	baseHAM = 200000,
	baseHAMmax = 220000,
	armor = 2,
	resists = {120,120,120,120,120,120,120,120,-1},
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
	optionsBitmask = AIENABLED + INVULNERABLE,
	diet = CARNIVORE,
	scale = 3.0,

	templates = {"object/mobile/wampa.iff"},
	lootGroups = {},
	weapons = {"creature_spit_large_yellow"},
	conversationTemplate = "",
	attacks = {
		{"creatureareacombo","stateAccuracyBonus=100"},
		{"creatureareaknockdown","stateAccuracyBonus=100"}
	}
}

CreatureTemplates:addCreatureTemplate(frostfang_ally, "frostfang_ally")
