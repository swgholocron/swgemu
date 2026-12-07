object_draft_schematic_camp_modules_battery_module = object_draft_schematic_camp_modules_shared_battery_module:new {

   templateType = DRAFTSCHEMATIC,

   customObjectName = "Camp Module: Battery",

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
   ingredientTitleNames = {"power_conduit", "generator"},
   ingredientSlotType = {0, 1},
   resourceTypes = {"petrochem_inert", "object/tangible/component/weapon/shared_blaster_power_handler_enhancement_durability.iff"},
   resourceQuantities = {10, 1},
   contribution = {100, 100},

   targetTemplate = "object/tangible/component/camp/camp_module_battery.iff",

   additionalTemplates = {
             }

}
ObjectTemplates:addTemplate(object_draft_schematic_camp_modules_battery_module, "object/draft_schematic/camp/modules/battery_module.iff")
