object_draft_schematic_camp_modules_crafting_food_module = object_draft_schematic_camp_modules_shared_crafting_food_module:new {

   templateType = DRAFTSCHEMATIC,

   customObjectName = "Camp Module: Food Station",

   craftingToolTab = 524288, -- (See DraftSchematicObjectTemplate.h)
   complexity = 6,
   size = 1,
   factoryCrateType = "object/factory/factory_crate_electronics.iff",

   xpType = "camp",
   xp = 20,

   assemblySkill = "general_assembly",
   experimentingSkill = "general_experimentation",
   customizationSkill = "clothing_customization",

   customizationOptions = {},
   customizationStringNames = {},
   customizationDefaults = {},

   ingredientTemplateNames = {"craft_item_ingredients_n", "craft_item_ingredients_n"},
   ingredientTitleNames = {"field_supplies", "crafting_station"},
   ingredientSlotType = {0, 1},
   resourceTypes = {"organic_food", "object/tangible/component/clothing/shared_metal_fasteners.iff"},
   resourceQuantities = {25, 2},
   contribution = {100, 100},

   targetTemplate = "object/tangible/component/camp/camp_module_crafting_food.iff",

   additionalTemplates = {
             }

}
ObjectTemplates:addTemplate(object_draft_schematic_camp_modules_crafting_food_module, "object/draft_schematic/camp/modules/crafting_food_module.iff")
