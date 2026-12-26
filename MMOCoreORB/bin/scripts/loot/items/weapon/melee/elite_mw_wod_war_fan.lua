--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_mw_wod_war_fan = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "wod war fan",
	directObjectTemplate = "object/weapon/melee/wod_war_fan.iff",
	craftingValues = {
		{"mindamage",130,169,0},
		{"maxdamage",254,330,0},
		{"attackspeed",4,4,2},
		{"attackhealthcost",0,0,0},
		{"attackactioncost",0,0,0},
		{"attackmindcost",0,0,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("elite_mw_wod_war_fan", elite_mw_wod_war_fan)
