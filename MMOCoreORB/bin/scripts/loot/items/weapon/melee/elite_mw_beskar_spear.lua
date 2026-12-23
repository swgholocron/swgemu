--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_mw_beskar_spear = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "beskar spear",
	directObjectTemplate = "object/weapon/melee/polearm/beskar_spear.iff",
	craftingValues = {
		{"mindamage",260,260,0},
		{"maxdamage",560,560,0},
		{"attackspeed",4.2,4.2,2},
		{"attackhealthcost",0,0,0},
		{"attackactioncost",0,0,0},
		{"attackmindcost",0,0,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("elite_mw_beskar_spear", elite_mw_beskar_spear)
