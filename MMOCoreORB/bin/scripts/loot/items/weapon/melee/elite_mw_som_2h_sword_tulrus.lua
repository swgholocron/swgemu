--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_mw_som_2h_sword_tulrus = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "som 2h sword tulrus",
	directObjectTemplate = "object/weapon/melee/som_2h_sword_tulrus.iff",
	craftingValues = {
		{"mindamage",112,146,0},
		{"maxdamage",188,244,0},
		{"attackspeed",4.5,4.5,2},
		{"attackhealthcost",0,0,0},
		{"attackactioncost",0,0,0},
		{"attackmindcost",0,0,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("elite_mw_som_2h_sword_tulrus", elite_mw_som_2h_sword_tulrus)
