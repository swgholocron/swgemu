-- In dedication to Ahsoka Tano: a color crystal that looks like a power crystal and turns the blade white.
-- Color 13 is a spare blade color index (no crystal used it); the client archive gives it the white palette entry (tools/frostfang_horn_templates.py).
force_crystal_ahsoka_dedication = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "Ahsoka's Dedication",
	directObjectTemplate = "object/tangible/component/weapon/lightsaber/lightsaber_module_force_crystal.iff",
	craftingValues = {
		{"namedcrystal",1,1,0,true},
		{"mindamage",54,55,0},
		{"maxdamage",84,85,0},
		{"attackspeed",1,-1,5},
		{"woundchance",4,8,5},
		{"hitpoints",850,1700,0},
		{"attackhealthcost",0,5,0},
		{"attackactioncost",0,5,0},
		{"attackmindcost",0,5,0},
		{"forcecost",0,4,0},
		{"color",13,13,0},
		{"quality",7,7,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("force_crystal_ahsoka_dedication", force_crystal_ahsoka_dedication)
