--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_mw_pvp_bf_knuckler = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "pvp bf knuckler",
	directObjectTemplate = "object/weapon/melee/pvp_bf_knuckler.iff",
	craftingValues = {
		{"mindamage",39,39,0},
		{"maxdamage",169,169,0},
		{"attackspeed",2.3,2.3,2},
		{"attackhealthcost",0,0,0},
		{"attackactioncost",0,0,0},
		{"attackmindcost",0,0,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("elite_mw_pvp_bf_knuckler", elite_mw_pvp_bf_knuckler)
