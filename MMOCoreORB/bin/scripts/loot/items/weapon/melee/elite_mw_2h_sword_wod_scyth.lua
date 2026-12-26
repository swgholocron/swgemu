--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_mw_2h_sword_wod_scyth = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "2h sword wod scyth",
	directObjectTemplate = "object/weapon/melee/2h_sword_wod_scyth.iff",
	craftingValues = {
		{"mindamage",98,127,0},
		{"maxdamage",162,211,0},
		{"attackspeed",4.5,4.5,2},
		{"attackhealthcost",0,0,0},
		{"attackactioncost",0,0,0},
		{"attackmindcost",0,0,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("elite_mw_2h_sword_wod_scyth", elite_mw_2h_sword_wod_scyth)
