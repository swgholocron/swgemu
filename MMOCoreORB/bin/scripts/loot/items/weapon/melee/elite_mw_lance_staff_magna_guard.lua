--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_mw_lance_staff_magna_guard = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "lance staff magna guard",
	directObjectTemplate = "object/weapon/melee/lance_staff_magna_guard.iff",
	craftingValues = {
		{"mindamage",13,13,0},
		{"maxdamage",247,247,0},
		{"attackspeed",5.15,5.15,2},
		{"attackhealthcost",0,0,0},
		{"attackactioncost",0,0,0},
		{"attackmindcost",0,0,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("elite_mw_lance_staff_magna_guard", elite_mw_lance_staff_magna_guard)
