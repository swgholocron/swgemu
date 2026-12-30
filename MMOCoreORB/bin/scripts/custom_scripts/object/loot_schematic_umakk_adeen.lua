-- Learnable schematics for Umakk's and Adeen's lightsabers (Gen 5 one-handed stats). Uses the generic schematic disk shared template
-- defined by elite_crafting/loot_schematics.lua, so this file loads after it.

object_tangible_loot_loot_schematic_elite_crafted_sword_lightsaber_umakk_schematic = object_tangible_loot_loot_schematic_elite_crafted_shared_disk:new {
	templateType = LOOTSCHEMATIC,
	objectMenuComponent = "LootSchematicMenuComponent",
	attributeListComponent = "LootSchematicAttributeListComponent",
	requiredSkill = "",
	targetDraftSchematic = "object/draft_schematic/weapon/lightsaber/sword_lightsaber_umakk.iff",
	targetUseCount = 1,
}
ObjectTemplates:addTemplate(object_tangible_loot_loot_schematic_elite_crafted_sword_lightsaber_umakk_schematic, "object/tangible/loot/loot_schematic/elite_crafted/sword_lightsaber_umakk_schematic.iff")

object_tangible_loot_loot_schematic_elite_crafted_sword_lightsaber_adeen_schematic = object_tangible_loot_loot_schematic_elite_crafted_shared_disk:new {
	templateType = LOOTSCHEMATIC,
	objectMenuComponent = "LootSchematicMenuComponent",
	attributeListComponent = "LootSchematicAttributeListComponent",
	requiredSkill = "",
	targetDraftSchematic = "object/draft_schematic/weapon/lightsaber/sword_lightsaber_adeen.iff",
	targetUseCount = 1,
}
ObjectTemplates:addTemplate(object_tangible_loot_loot_schematic_elite_crafted_sword_lightsaber_adeen_schematic, "object/tangible/loot/loot_schematic/elite_crafted/sword_lightsaber_adeen_schematic.iff")
