object_draft_schematic_camp_modules_crafting_weapon_module = object_draft_schematic_camp_modules_shared_crafting_weapon_module:new {

   templateType = DRAFTSCHEMATIC,

   customObjectName = "Camp Module: Weapon Station",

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
   ingredientTitleNames = {"field_supplies", "crafting_station"},
   ingredientSlotType = {0, 1},
   resourceTypes = {"iron", "object/tangible/component/weapon/shared_vibro_unit_enhancement_durability.iff"},
   resourceQuantities = {25, 1},
   contribution = {100, 100},

   targetTemplate = "object/tangible/component/camp/camp_module_crafting_weapon.iff",

   additionalTemplates = {
             }

}
ObjectTemplates:addTemplate(object_draft_schematic_camp_modules_crafting_weapon_module, "object/draft_schematic/camp/modules/crafting_weapon_module.iff")
