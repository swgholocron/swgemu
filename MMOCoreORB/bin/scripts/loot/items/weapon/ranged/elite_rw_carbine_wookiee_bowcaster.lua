--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_rw_carbine_wookiee_bowcaster = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "carbine wookiee bowcaster",
	directObjectTemplate = "object/weapon/ranged/carbine/carbine_wookiee_bowcaster.iff",
	craftingValues = {
		{"mindamage",90,117,0},
		{"maxdamage",160,208,0},
		{"attackspeed",5.5,5.5,2},
		{"attackhealthcost",0,0,0},
		{"attackactioncost",0,0,0},
		{"attackmindcost",0,0,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("elite_rw_carbine_wookiee_bowcaster", elite_rw_carbine_wookiee_bowcaster)
