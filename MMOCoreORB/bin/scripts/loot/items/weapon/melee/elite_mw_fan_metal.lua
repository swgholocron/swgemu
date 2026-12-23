--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_mw_fan_metal = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "fan metal",
	directObjectTemplate = "object/weapon/melee/fan_metal.iff",
	craftingValues = {
		{"mindamage",130,130,0},
		{"maxdamage",254,254,0},
		{"attackspeed",4,4,2},
		{"attackhealthcost",0,0,0},
		{"attackactioncost",0,0,0},
		{"attackmindcost",0,0,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("elite_mw_fan_metal", elite_mw_fan_metal)
