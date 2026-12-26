--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_rw_pistol_wookiee = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "pistol wookiee",
	directObjectTemplate = "object/weapon/ranged/pistol/pistol_wookiee.iff",
	craftingValues = {
		{"mindamage",22,29,0},
		{"maxdamage",75,98,0},
		{"attackspeed",3,3,2},
		{"attackhealthcost",0,0,0},
		{"attackactioncost",0,0,0},
		{"attackmindcost",0,0,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("elite_rw_pistol_wookiee", elite_rw_pistol_wookiee)
