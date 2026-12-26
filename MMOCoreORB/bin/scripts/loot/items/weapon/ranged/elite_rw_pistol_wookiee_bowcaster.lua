--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_rw_pistol_wookiee_bowcaster = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "pistol wookiee bowcaster",
	directObjectTemplate = "object/weapon/ranged/pistol/pistol_wookiee_bowcaster.iff",
	craftingValues = {
		{"mindamage",50,65,0},
		{"maxdamage",95,124,0},
		{"attackspeed",4.5,4.5,2},
		{"attackhealthcost",0,0,0},
		{"attackactioncost",0,0,0},
		{"attackmindcost",0,0,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("elite_rw_pistol_wookiee_bowcaster", elite_rw_pistol_wookiee_bowcaster)
