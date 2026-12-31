-- Creature survey tool schematic: the stock flora survey tool recipe, crafting the organic survey tool (which finds creature
-- resources). The client files are built by tools/creature_survey_tool.py.
object_draft_schematic_item_shared_item_survey_tool_creature = SharedDraftSchematicObjectTemplate:new {
	clientTemplateFileName = "object/draft_schematic/item/shared_item_survey_tool_creature.iff"
}

ObjectTemplates:addClientTemplate(object_draft_schematic_item_shared_item_survey_tool_creature, "object/draft_schematic/item/shared_item_survey_tool_creature.iff")

object_draft_schematic_item_item_survey_tool_creature = object_draft_schematic_item_shared_item_survey_tool_creature:new {
	templateType = DRAFTSCHEMATIC,

	customObjectName = "Creature Survey Tool",

	craftingToolTab = 524288, -- (See DraftSchematicObjectTemplate.h)
	complexity = 7,
	size = 1,
	factoryCrateType = "object/factory/factory_crate_electronics.iff",

	xpType = "crafting_general",
	xp = 55,

	assemblySkill = "general_assembly",
	experimentingSkill = "general_experimentation",
	customizationSkill = "clothing_customization",

	customizationOptions = {},
	customizationStringNames = {},
	customizationDefaults = {},

	ingredientTemplateNames = {"craft_item_ingredients_n", "craft_item_ingredients_n", "craft_item_ingredients_n", "craft_item_ingredients_n"},
	ingredientTitleNames = {"assembly_enclosure", "controller", "scanner_assembly", "storage_unit"},
	ingredientSlotType = {0, 0, 0, 0},
	resourceTypes = {"metal", "metal", "metal", "mineral"},
	resourceQuantities = {8, 8, 3, 8},
	contribution = {100, 100, 100, 100},

	targetTemplate = "object/tangible/survey_tool/survey_tool_organic.iff",

	additionalTemplates = {
	}
}

ObjectTemplates:addTemplate(object_draft_schematic_item_item_survey_tool_creature, "object/draft_schematic/item/item_survey_tool_creature.iff")
