--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_mw_som_lance_xandank = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "som lance xandank",
	directObjectTemplate = "object/weapon/melee/som_lance_xandank.iff",
	craftingValues = {
		{"mindamage",15,20,0},
		{"maxdamage",285,370,0},
		{"attackspeed",5.15,5.15,2},
		{"attackhealthcost",0,0,0},
		{"attackactioncost",0,0,0},
		{"attackmindcost",0,0,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("elite_mw_som_lance_xandank", elite_mw_som_lance_xandank)
