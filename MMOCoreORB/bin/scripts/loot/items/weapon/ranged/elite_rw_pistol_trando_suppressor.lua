--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_rw_pistol_trando_suppressor = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "pistol trando suppressor",
	directObjectTemplate = "object/weapon/ranged/pistol/pistol_trando_suppressor.iff",
	craftingValues = {
		{"mindamage",18,18,0},
		{"maxdamage",65,65,0},
		{"attackspeed",3,3,2},
		{"attackhealthcost",0,0,0},
		{"attackactioncost",0,0,0},
		{"attackmindcost",0,0,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("elite_rw_pistol_trando_suppressor", elite_rw_pistol_trando_suppressor)
