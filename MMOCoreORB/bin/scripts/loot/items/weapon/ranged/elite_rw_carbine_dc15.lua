--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_rw_carbine_dc15 = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "carbine dc15",
	directObjectTemplate = "object/weapon/ranged/carbine/carbine_dc15.iff",
	craftingValues = {
		{"mindamage",45,58,0},
		{"maxdamage",125,162,0},
		{"attackspeed",3.5,3.5,2},
		{"attackhealthcost",0,0,0},
		{"attackactioncost",0,0,0},
		{"attackmindcost",0,0,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("elite_rw_carbine_dc15", elite_rw_carbine_dc15)
