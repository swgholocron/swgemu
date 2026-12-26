--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_mw_sword_mandalorian = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "sword mandalorian",
	directObjectTemplate = "object/weapon/melee/sword_mandalorian.iff",
	craftingValues = {
		{"mindamage",26,34,0},
		{"maxdamage",117,152,0},
		{"attackspeed",3.5,3.5,2},
		{"attackhealthcost",0,0,0},
		{"attackactioncost",0,0,0},
		{"attackmindcost",0,0,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("elite_mw_sword_mandalorian", elite_mw_sword_mandalorian)
