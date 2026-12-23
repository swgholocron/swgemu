--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_mw_2h_sword_maul_legendary = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "2h sword maul legendary",
	directObjectTemplate = "object/weapon/melee/2h_sword_maul_legendary.iff",
	craftingValues = {
		{"mindamage",320,320,0},
		{"maxdamage",600,600,0},
		{"attackspeed",4.6,4.6,2},
		{"attackhealthcost",0,0,0},
		{"attackactioncost",0,0,0},
		{"attackmindcost",0,0,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("elite_mw_2h_sword_maul_legendary", elite_mw_2h_sword_maul_legendary)
