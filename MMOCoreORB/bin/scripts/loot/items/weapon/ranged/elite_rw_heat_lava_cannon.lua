--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_rw_heat_lava_cannon = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "heat lava cannon",
	directObjectTemplate = "object/weapon/ranged/heavy/heat_lava_cannon.iff",
	craftingValues = {
		{"mindamage",180,180,0},
		{"maxdamage",480,480,0},
		{"attackspeed",8.5,8.5,2},
		{"attackhealthcost",0,0,0},
		{"attackactioncost",0,0,0},
		{"attackmindcost",0,0,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("elite_rw_heat_lava_cannon", elite_rw_heat_lava_cannon)
