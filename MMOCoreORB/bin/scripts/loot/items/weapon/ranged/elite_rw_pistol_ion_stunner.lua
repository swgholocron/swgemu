--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_rw_pistol_ion_stunner = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "pistol ion stunner",
	directObjectTemplate = "object/weapon/ranged/pistol/pistol_ion_stunner.iff",
	craftingValues = {
		{"mindamage",10,13,0},
		{"maxdamage",35,46,0},
		{"attackspeed",3,3,2},
		{"attackhealthcost",0,0,0},
		{"attackactioncost",0,0,0},
		{"attackmindcost",0,0,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("elite_rw_pistol_ion_stunner", elite_rw_pistol_ion_stunner)
