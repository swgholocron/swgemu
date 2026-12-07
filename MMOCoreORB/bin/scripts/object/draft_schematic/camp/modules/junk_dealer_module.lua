object_draft_schematic_camp_modules_junk_dealer_module = object_draft_schematic_camp_modules_shared_junk_dealer_module:new {

   templateType = DRAFTSCHEMATIC,

   customObjectName = "Camp Module: Junk Dealer",

   craftingToolTab = 524288, -- (See DraftSchematicObjectTemplate.h)
   complexity = 8,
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
   ingredientTitleNames = {"item_storage", "money_storage"},
   ingredientSlotType = {0, 1},
   resourceTypes = {"metal", "object/tangible/component/clothing/shared_clasp_heavy_duty.iff"},
   resourceQuantities = {20, 2},
   contribution = {100, 100},

   targetTemplate = "object/tangible/component/camp/camp_module_junk_dealer.iff",

   additionalTemplates = {
             }

}
ObjectTemplates:addTemplate(object_draft_schematic_camp_modules_junk_dealer_module, "object/draft_schematic/camp/modules/junk_dealer_module.iff")
