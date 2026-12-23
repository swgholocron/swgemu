--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_rw_rifle_trando_hunter = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "rifle trando hunter",
	directObjectTemplate = "object/weapon/ranged/rifle/rifle_trando_hunter.iff",
	craftingValues = {
		{"mindamage",60,60,0},
		{"maxdamage",150,150,0},
		{"attackspeed",4,4,2},
		{"attackhealthcost",0,0,0},
		{"attackactioncost",0,0,0},
		{"attackmindcost",0,0,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("elite_rw_rifle_trando_hunter", elite_rw_rifle_trando_hunter)
