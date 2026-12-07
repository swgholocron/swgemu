object_draft_schematic_camp_modules_crafting_space_module = object_draft_schematic_camp_modules_shared_crafting_space_module:new {

   templateType = DRAFTSCHEMATIC,

   customObjectName = "Camp Module: Space Station",

   craftingToolTab = 524288, -- (See DraftSchematicObjectTemplate.h)
   complexity = 14,
   size = 1,
   factoryCrateType = "object/factory/factory_crate_electronics.iff",

   xpType = "camp",
   xp = 50,

   assemblySkill = "general_assembly",
   experimentingSkill = "general_experimentation",
   customizationSkill = "clothing_customization",

   customizationOptions = {},
   customizationStringNames = {},
   customizationDefaults = {},

   ingredientTemplateNames = {"craft_item_ingredients_n", "craft_item_ingredients_n"},
   ingredientTitleNames = {"field_supplies", "crafting_station"},
   ingredientSlotType = {0, 1},
   resourceTypes = {"petrochem_inert", "object/tangible/component/item/shared_electronics_gp_module.iff"},
   resourceQuantities = {20, 1},
   contribution = {100, 100},

   targetTemplate = "object/tangible/component/camp/camp_module_crafting_space.iff",

   additionalTemplates = {
             }

}
ObjectTemplates:addTemplate(object_draft_schematic_camp_modules_crafting_space_module, "object/draft_schematic/camp/modules/crafting_space_module.iff")
