--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_mw_sword_wod_sword = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "sword wod sword",
	directObjectTemplate = "object/weapon/melee/sword_wod_sword.iff",
	craftingValues = {
		{"mindamage",26,26,0},
		{"maxdamage",117,117,0},
		{"attackspeed",3.5,3.5,2},
		{"attackhealthcost",0,0,0},
		{"attackactioncost",0,0,0},
		{"attackmindcost",0,0,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("elite_mw_sword_wod_sword", elite_mw_sword_wod_sword)
