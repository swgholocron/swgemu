object_draft_schematic_camp_modules_crafting_structure_module = object_draft_schematic_camp_modules_shared_crafting_structure_module:new {

   templateType = DRAFTSCHEMATIC,

   customObjectName = "Camp Module: Structure Station",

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
   ingredientTitleNames = {"field_supplies", "crafting_station"},
   ingredientSlotType = {0, 1},
   resourceTypes = {"steel", "object/tangible/component/structure/shared_structural_module.iff"},
   resourceQuantities = {30, 1},
   contribution = {100, 100},

   targetTemplate = "object/tangible/component/camp/camp_module_crafting_structure.iff",

   additionalTemplates = {
             }

}
ObjectTemplates:addTemplate(object_draft_schematic_camp_modules_crafting_structure_module, "object/draft_schematic/camp/modules/crafting_structure_module.iff")
