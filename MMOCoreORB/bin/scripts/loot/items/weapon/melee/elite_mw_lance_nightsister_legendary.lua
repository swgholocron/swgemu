--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_mw_lance_nightsister_legendary = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "lance nightsister legendary",
	directObjectTemplate = "object/weapon/melee/lance_nightsister_legendary.iff",
	craftingValues = {
		{"mindamage",260,260,0},
		{"maxdamage",560,560,0},
		{"attackspeed",4.2,4.2,2},
		{"attackhealthcost",0,0,0},
		{"attackactioncost",0,0,0},
		{"attackmindcost",0,0,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("elite_mw_lance_nightsister_legendary", elite_mw_lance_nightsister_legendary)
