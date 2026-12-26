--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_mw_som_sword_mustafar_bandit = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "som sword mustafar bandit",
	directObjectTemplate = "object/weapon/melee/som_sword_mustafar_bandit.iff",
	craftingValues = {
		{"mindamage",30,39,0},
		{"maxdamage",135,176,0},
		{"attackspeed",3.5,3.5,2},
		{"attackhealthcost",0,0,0},
		{"attackactioncost",0,0,0},
		{"attackmindcost",0,0,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("elite_mw_som_sword_mustafar_bandit", elite_mw_som_sword_mustafar_bandit)
