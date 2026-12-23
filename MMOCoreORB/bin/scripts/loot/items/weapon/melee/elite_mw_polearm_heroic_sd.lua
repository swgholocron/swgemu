--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_mw_polearm_heroic_sd = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "polearm heroic sd",
	directObjectTemplate = "object/weapon/melee/polearm_heroic_sd.iff",
	craftingValues = {
		{"mindamage",13,13,0},
		{"maxdamage",247,247,0},
		{"attackspeed",5.15,5.15,2},
		{"attackhealthcost",0,0,0},
		{"attackactioncost",0,0,0},
		{"attackmindcost",0,0,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("elite_mw_polearm_heroic_sd", elite_mw_polearm_heroic_sd)
