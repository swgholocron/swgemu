--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_mw_lance_avatar_wke_heartlance = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "lance avatar wke heartlance",
	directObjectTemplate = "object/weapon/melee/lance_avatar_wke_heartlance.iff",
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

addLootItemTemplate("elite_mw_lance_avatar_wke_heartlance", elite_mw_lance_avatar_wke_heartlance)
