--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_rw_pistol_dx2 = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "pistol dx2",
	directObjectTemplate = "object/weapon/ranged/pistol/pistol_dx2_elite.iff",
	craftingValues = {
		{"mindamage",40,40,0},
		{"maxdamage",110,110,0},
		{"attackspeed",3.2,3.2,2},
		{"attackhealthcost",0,0,0},
		{"attackactioncost",0,0,0},
		{"attackmindcost",0,0,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("elite_rw_pistol_dx2", elite_rw_pistol_dx2)
