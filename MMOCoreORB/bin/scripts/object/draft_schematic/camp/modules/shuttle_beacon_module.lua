object_draft_schematic_camp_modules_shuttle_beacon_module = object_draft_schematic_camp_modules_shared_shuttle_beacon_module:new {

   templateType = DRAFTSCHEMATIC,

   customObjectName = "Camp Module: Shuttle Beacon",

   craftingToolTab = 524288, -- (See DraftSchematicObjectTemplate.h)
   complexity = 12,
   size = 1,
   factoryCrateType = "object/factory/factory_crate_electronics.iff",

   xpType = "camp",
   xp = 40,

   assemblySkill = "general_assembly",
   experimentingSkill = "general_experimentation",
   customizationSkill = "clothing_customization",

   customizationOptions = {},
   customizationStringNames = {},
   customizationDefaults = {},

   ingredientTemplateNames = {"craft_item_ingredients_n", "craft_item_ingredients_n"},
   ingredientTitleNames = {"beacon_housing", "beacon_light"},
   ingredientSlotType = {0, 1},
   resourceTypes = {"metal", "object/tangible/component/structure/shared_capacitor_bank.iff"},
   resourceQuantities = {15, 1},
   contribution = {100, 100},

   targetTemplate = "object/tangible/component/camp/camp_module_shuttle_beacon.iff",

   additionalTemplates = {
             }

}
ObjectTemplates:addTemplate(object_draft_schematic_camp_modules_shuttle_beacon_module, "object/draft_schematic/camp/modules/shuttle_beacon_module.iff")
