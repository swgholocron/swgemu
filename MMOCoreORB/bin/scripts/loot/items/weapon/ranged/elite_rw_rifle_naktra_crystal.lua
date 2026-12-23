--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_rw_rifle_naktra_crystal = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "rifle naktra crystal",
	directObjectTemplate = "object/weapon/ranged/rifle/rifle_naktra_crystal.iff",
	craftingValues = {
		{"mindamage",50,50,0},
		{"maxdamage",120,120,0},
		{"attackspeed",3.5,3.5,2},
		{"attackhealthcost",0,0,0},
		{"attackactioncost",0,0,0},
		{"attackmindcost",0,0,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("elite_rw_rifle_naktra_crystal", elite_rw_rifle_naktra_crystal)
