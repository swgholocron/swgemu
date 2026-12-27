  	krayt_king = Creature:new {
	objectName = "@mob/creature_names:",
	customName = "krayt king",
	socialGroup = "krayt",
	faction = "",
	level = 300,
	chanceHit = 50,
	damageMin = 2525,
	damageMax = 3815,
	baseXp = 385000,
	baseHAM = 915000,
	baseHAMmax = 1900000,
	armor = 3,
	resists = {90,90,90,90,90,90,90,90,90},
	meatType = "meat_carnivore",
	meatAmount = 2000,
	hideType = "hide_bristley",
	hideAmount = 1550,
	boneType = "bone_mammal",
	boneAmount = 1275,
	milk = 0,
	tamingChance = 0,
	ferocity = 20,
	pvpBitmask = AGGRESSIVE + ATTACKABLE + ENEMY,
	creatureBitmask = PACK + KILLER + STALKER,
	optionsBitmask = AIENABLED,
	diet = CARNIVORE,

	templates = {"object/mobile/canyon_krayt_dragon.iff"},
	scale = 3.0;
	lootGroups = {
		{
			groups = {
				{group = "worldbosscrate", chance = 10000000}
			},
			lootChance = 10000000
		},
        {
            groups = {
                    {group = "krayt_pearls", chance = 5000000},
                    {group = "krayt_pearls", chance = 5000000}
		},
                lootChance = 10000000
		},
        {
            groups = {
                    {group = "krayt_pearls", chance = 5000000},
                    {group = "krayt_pearls", chance = 5000000}
		},
                lootChance = 10000000
		},
        {
            groups = {
                    {group = "krayt_pearls", chance = 5000000},
                    {group = "krayt_pearls", chance = 5000000}
		},
                lootChance = 10000000
		},
		{
            groups = {
                    {group = "krayt_pearls", chance = 5000000},
                    {group = "krayt_pearls", chance = 5000000}
		},
                lootChance = 10000000
		},
        {
            groups = {
                {group = "krayt_tissue_rare", chance = 2500000},
                    {group = "armor_attachments", chance = 2500000},
                    {group = "clothing_attachments", chance = 5000000}
        },
            lootChance = 7000000
        },
        {
            groups = {
                {group = "krayt_tissue_rare", chance = 5000000},
                    {group = "armor_attachments", chance = 2500000},
                    {group = "clothing_attachments", chance = 2500000}
        },
            lootChance = 7000000
        },
		{
			groups = {
				{group = "g_jedi_robes", chance = 10000000}
			},
			lootChance = 1000000
		},
		{
			groups = {
				{group = "krayt_crystal_pack", chance = 10000000}
			},
			lootChance = 1000000
		}

    },
	weapons = {},
	conversationTemplate = "",
	attacks = {
		{"creatureareaattack","stateAccuracyBonus=50"},
		{"stunattack","stateAccuracyBonus=50"}
	}
}

CreatureTemplates:addCreatureTemplate(krayt_king, "krayt_king")
