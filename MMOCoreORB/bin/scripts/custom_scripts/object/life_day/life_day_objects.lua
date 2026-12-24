-- Life Day Festival objects (custom_scripts/screenplays/life_day_festival.lua). Both reuse client models that already
-- exist, so no client files are needed: the present looks like the Life Day presents pile (the stock event perk), the Life Day Crate like the
-- Life Day orb. The paths below are server-only names; the client is sent the model named in clientTemplateFileName.
object_tangible_item_loot_crates_shared_life_day_present = SharedTangibleObjectTemplate:new {
	clientTemplateFileName = "object/tangible/event_perk/shared_life_day_presents.iff"
}
ObjectTemplates:addClientTemplate(object_tangible_item_loot_crates_shared_life_day_present, "object/tangible/item/loot_crates/shared_life_day_present.iff")

object_tangible_item_loot_crates_life_day_present = object_tangible_item_loot_crates_shared_life_day_present:new {
	objectMenuComponent = "LifeDayPresentMenuComponent",
	noTrade = 1
}
ObjectTemplates:addTemplate(object_tangible_item_loot_crates_life_day_present, "object/tangible/item/loot_crates/life_day_present.iff")

object_tangible_item_loot_crates_shared_life_day_crate = SharedTangibleObjectTemplate:new {
	clientTemplateFileName = "object/tangible/loot/quest/shared_lifeday_orb.iff"
}
ObjectTemplates:addClientTemplate(object_tangible_item_loot_crates_shared_life_day_crate, "object/tangible/item/loot_crates/shared_life_day_crate.iff")

object_tangible_item_loot_crates_life_day_crate = object_tangible_item_loot_crates_shared_life_day_crate:new {
	objectMenuComponent = "LifeDayCrateMenuComponent"
}
ObjectTemplates:addTemplate(object_tangible_item_loot_crates_life_day_crate, "object/tangible/item/loot_crates/life_day_crate.iff")

-- Frostfang's horn: the client template is ours (holocron3.tre, made by tools/frostfang_horn_templates.py): the bantha horn model
-- with the name and description of the horn.
object_tangible_item_loot_crates_shared_life_day_horn = SharedTangibleObjectTemplate:new {
	clientTemplateFileName = "object/tangible/item/loot_crates/shared_life_day_horn.iff"
}
ObjectTemplates:addClientTemplate(object_tangible_item_loot_crates_shared_life_day_horn, "object/tangible/item/loot_crates/shared_life_day_horn.iff")

object_tangible_item_loot_crates_life_day_horn = object_tangible_item_loot_crates_shared_life_day_horn:new {
	objectMenuComponent = "LifeDayHornMenuComponent",
	noTrade = 1
}
ObjectTemplates:addTemplate(object_tangible_item_loot_crates_life_day_horn, "object/tangible/item/loot_crates/life_day_horn.iff")

-- The Frostfang pup pet deed and its control device. The client has no wampa pet deed or control device, so their client
-- templates are copies of the woolamander ones that show the wampa model (made by tools/frostfang_pup_templates.py, shipped in
-- holocron3.tre). The pet that comes out is a wampa (frostfang_pup).
object_tangible_deed_pet_deed_shared_frostfang_pup_deed = SharedTangibleObjectTemplate:new {
	clientTemplateFileName = "object/tangible/deed/pet_deed/shared_frostfang_pup_deed.iff"
}
ObjectTemplates:addClientTemplate(object_tangible_deed_pet_deed_shared_frostfang_pup_deed, "object/tangible/deed/pet_deed/shared_frostfang_pup_deed.iff")

object_intangible_pet_shared_frostfang_pup_hue = SharedIntangibleObjectTemplate:new {
	clientTemplateFileName = "object/intangible/pet/shared_frostfang_pup_hue.iff"
}
ObjectTemplates:addClientTemplate(object_intangible_pet_shared_frostfang_pup_hue, "object/intangible/pet/shared_frostfang_pup_hue.iff")

object_tangible_deed_pet_deed_frostfang_pup_deed = object_tangible_deed_pet_deed_shared_frostfang_pup_deed:new {
	templateType = PETDEED,
	numberExperimentalProperties = {1, 1},
	experimentalProperties = {"XX", "XX"},
	experimentalWeights = {1, 1},
	experimentalGroupTitles = {"null", "null"},
	experimentalSubGroupTitles = {"null", "null"},
	experimentalMin = {0, 0},
	experimentalMax = {0, 0},
	experimentalPrecision = {0, 0},
	experimentalCombineType = {0, 0},
	generatedObjectTemplate = "mobile/pet/sharnaff_be.iff",
	controlDeviceObjectTemplate = "object/intangible/pet/frostfang_pup_hue.iff",
	mobileTemplate = "frostfang_pup",
	noTrade = 1
}
ObjectTemplates:addTemplate(object_tangible_deed_pet_deed_frostfang_pup_deed, "object/tangible/deed/pet_deed/frostfang_pup_deed.iff")

object_intangible_pet_frostfang_pup_hue = object_intangible_pet_shared_frostfang_pup_hue:new {
}
ObjectTemplates:addTemplate(object_intangible_pet_frostfang_pup_hue, "object/intangible/pet/frostfang_pup_hue.iff")
