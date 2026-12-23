--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_mw_baton_stun_legendary = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "baton stun legendary",
	directObjectTemplate = "object/weapon/melee/baton_stun_legendary.iff",
	craftingValues = {
		{"mindamage",220,220,0},
		{"maxdamage",429,429,0},
		{"attackspeed",3.4,3.4,2},
		{"attackhealthcost",0,0,0},
		{"attackactioncost",0,0,0},
		{"attackmindcost",0,0,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("elite_mw_baton_stun_legendary", elite_mw_baton_stun_legendary)
