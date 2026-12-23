--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_rw_rifle_tusken_berserker = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "rifle tusken berserker",
	directObjectTemplate = "object/weapon/ranged/rifle/rifle_tusken_berserker.iff",
	craftingValues = {
		{"mindamage",160,160,0},
		{"maxdamage",452,452,0},
		{"attackspeed",8,8,2},
		{"attackhealthcost",0,0,0},
		{"attackactioncost",0,0,0},
		{"attackmindcost",0,0,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("elite_rw_rifle_tusken_berserker", elite_rw_rifle_tusken_berserker)
