-- Jedi Armored Shirt: the Ubese shirt model with the Jedi defensive modifiers (the same ones the Jedi robes carry).
jedi_armored_shirt = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "Jedi Armored Shirt",
	directObjectTemplate = "object/tangible/wearables/armor/ubese/armor_ubese_shirt.iff",
	craftingValues = {
	},
	customizationStringNames = {},
	customizationValues = {},
	skillMods = {{"jedi_toughness", 5}, {"saber_block", 5}, {"lightsaber_resist", 15}}
}

addLootItemTemplate("jedi_armored_shirt", jedi_armored_shirt)
