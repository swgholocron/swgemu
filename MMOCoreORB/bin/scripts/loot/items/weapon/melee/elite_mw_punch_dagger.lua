--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_mw_punch_dagger = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "punch dagger",
	directObjectTemplate = "object/weapon/melee/punch_dagger.iff",
	craftingValues = {
		{"mindamage",39,51,0},
		{"maxdamage",169,220,0},
		{"attackspeed",2.3,2.3,2},
		{"attackhealthcost",0,0,0},
		{"attackactioncost",0,0,0},
		{"attackmindcost",0,0,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("elite_mw_punch_dagger", elite_mw_punch_dagger)
