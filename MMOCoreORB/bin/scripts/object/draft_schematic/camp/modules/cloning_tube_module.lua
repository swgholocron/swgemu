object_draft_schematic_camp_modules_cloning_tube_module = object_draft_schematic_camp_modules_shared_cloning_tube_module:new {

   templateType = DRAFTSCHEMATIC,

   customObjectName = "Camp Module: Cloning Tube",

   craftingToolTab = 524288, -- (See DraftSchematicObjectTemplate.h)
   complexity = 10,
   size = 1,
   factoryCrateType = "object/factory/factory_crate_electronics.iff",

   xpType = "camp",
   xp = 35,

   assemblySkill = "general_assembly",
   experimentingSkill = "general_experimentation",
   customizationSkill = "clothing_customization",

   customizationOptions = {},
   customizationStringNames = {},
   customizationDefaults = {},

   ingredientTemplateNames = {"craft_item_ingredients_n", "craft_item_ingredients_n"},
   ingredientTitleNames = {"tube_housing", "bacta_supply"},
   ingredientSlotType = {0, 0},
   resourceTypes = {"metal", "chemical"},
   resourceQuantities = {15, 20},
   contribution = {100, 100},

   targetTemplate = "object/tangible/component/camp/camp_module_cloning_tube.iff",

   additionalTemplates = {
             }

}
ObjectTemplates:addTemplate(object_draft_schematic_camp_modules_cloning_tube_module, "object/draft_schematic/camp/modules/cloning_tube_module.iff")
