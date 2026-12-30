-- Kyber Crystal: the Refined Crystal Pack (the crystal component used by the elite lightsaber schematics) with a
-- stronger random roll than anything that can be crafted. A crafted pack gives 10-25 min and 10-25 max damage;
-- a Kyber Crystal rolls 10-25 min and 25-50 max, a plain uniform roll (6th value 1 = uniform).
kyber_crystal = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "Kyber Crystal",
	directObjectTemplate = "object/tangible/component/weapon/lightsaber/lightsaber_refined_crystal_pack.iff",
	craftingValues = {
		{"mindamage", 10, 25, 0, false, 1},
		{"maxdamage", 25, 50, 0, false, 1},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("kyber_crystal", kyber_crystal)
