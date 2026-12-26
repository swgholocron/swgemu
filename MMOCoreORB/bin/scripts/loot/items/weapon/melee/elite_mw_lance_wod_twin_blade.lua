--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_mw_lance_wod_twin_blade = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "lance wod twin blade",
	directObjectTemplate = "object/weapon/melee/lance_wod_twin_blade.iff",
	craftingValues = {
		{"mindamage",13,17,0},
		{"maxdamage",247,321,0},
		{"attackspeed",5.15,5.15,2},
		{"attackhealthcost",0,0,0},
		{"attackactioncost",0,0,0},
		{"attackmindcost",0,0,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("elite_mw_lance_wod_twin_blade", elite_mw_lance_wod_twin_blade)
