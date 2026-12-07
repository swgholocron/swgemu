object_draft_schematic_camp_modules_crafting_clothing_module = object_draft_schematic_camp_modules_shared_crafting_clothing_module:new {

   templateType = DRAFTSCHEMATIC,

   customObjectName = "Camp Module: Clothing Station",

   craftingToolTab = 524288, -- (See DraftSchematicObjectTemplate.h)
   complexity = 7,
   size = 1,
   factoryCrateType = "object/factory/factory_crate_electronics.iff",

   xpType = "camp",
   xp = 25,

   assemblySkill = "general_assembly",
   experimentingSkill = "general_experimentation",
   customizationSkill = "clothing_customization",

   customizationOptions = {},
   customizationStringNames = {},
   customizationDefaults = {},

   ingredientTemplateNames = {"craft_item_ingredients_n", "craft_item_ingredients_n"},
   ingredientTitleNames = {"field_supplies", "crafting_station"},
   ingredientSlotType = {0, 1},
   resourceTypes = {"fiberplast", "object/tangible/component/clothing/shared_clothing_treatment_crystalline.iff"},
   resourceQuantities = {20, 1},
   contribution = {100, 100},

   targetTemplate = "object/tangible/component/camp/camp_module_crafting_clothing.iff",

   additionalTemplates = {
             }

}
ObjectTemplates:addTemplate(object_draft_schematic_camp_modules_crafting_clothing_module, "object/draft_schematic/camp/modules/crafting_clothing_module.iff")
