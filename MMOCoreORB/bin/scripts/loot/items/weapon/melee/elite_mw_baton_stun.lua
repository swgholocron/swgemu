--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_mw_baton_stun = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "baton stun",
	directObjectTemplate = "object/weapon/melee/baton_stun.iff",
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

addLootItemTemplate("elite_mw_baton_stun", elite_mw_baton_stun)
