--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_rw_pistol_flare = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "pistol flare",
	directObjectTemplate = "object/weapon/ranged/pistol/pistol_flare.iff",
	craftingValues = {
		{"mindamage",8,10,0},
		{"maxdamage",20,26,0},
		{"attackspeed",4,4,2},
		{"attackhealthcost",0,0,0},
		{"attackactioncost",0,0,0},
		{"attackmindcost",0,0,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("elite_rw_pistol_flare", elite_rw_pistol_flare)
