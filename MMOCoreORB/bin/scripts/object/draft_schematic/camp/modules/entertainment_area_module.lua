object_draft_schematic_camp_modules_entertainment_area_module = object_draft_schematic_camp_modules_shared_entertainment_area_module:new {

   templateType = DRAFTSCHEMATIC,

   customObjectName = "Camp Module: Entertainment Area",

   craftingToolTab = 524288, -- (See DraftSchematicObjectTemplate.h)
   complexity = 9,
   size = 1,
   factoryCrateType = "object/factory/factory_crate_electronics.iff",

   xpType = "camp",
   xp = 30,

   assemblySkill = "general_assembly",
   experimentingSkill = "general_experimentation",
   customizationSkill = "clothing_customization",

   customizationOptions = {},
   customizationStringNames = {},
   customizationDefaults = {},

   ingredientTemplateNames = {"craft_item_ingredients_n", "craft_item_ingredients_n"},
   ingredientTitleNames = {"pillow_circle", "seating"},
   ingredientSlotType = {0, 1},
   resourceTypes = {"hide", "object/tangible/component/clothing/shared_leather_heavy_duty.iff"},
   resourceQuantities = {15, 2},
   contribution = {100, 100},

   targetTemplate = "object/tangible/component/camp/camp_module_entertainment_area.iff",

   additionalTemplates = {
             }

}
ObjectTemplates:addTemplate(object_draft_schematic_camp_modules_entertainment_area_module, "object/draft_schematic/camp/modules/entertainment_area_module.iff")
