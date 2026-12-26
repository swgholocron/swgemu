--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_mw_quest_2h_sword_maul = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "quest 2h sword maul",
	directObjectTemplate = "object/weapon/melee/quest_2h_sword_maul.iff",
	craftingValues = {
		{"mindamage",98,127,0},
		{"maxdamage",162,211,0},
		{"attackspeed",4.5,4.5,2},
		{"attackhealthcost",0,0,0},
		{"attackactioncost",0,0,0},
		{"attackmindcost",0,0,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("elite_mw_quest_2h_sword_maul", elite_mw_quest_2h_sword_maul)
