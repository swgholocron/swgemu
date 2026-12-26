--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_mw_sword_pvp_bf_01 = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "sword pvp bf 01",
	directObjectTemplate = "object/weapon/melee/sword_pvp_bf_01.iff",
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

addLootItemTemplate("elite_mw_sword_pvp_bf_01", elite_mw_sword_pvp_bf_01)
