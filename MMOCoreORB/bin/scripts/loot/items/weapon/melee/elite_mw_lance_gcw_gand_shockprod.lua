--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_mw_lance_gcw_gand_shockprod = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "lance gcw gand shockprod",
	directObjectTemplate = "object/weapon/melee/lance_gcw_gand_shockprod.iff",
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

addLootItemTemplate("elite_mw_lance_gcw_gand_shockprod", elite_mw_lance_gcw_gand_shockprod)
