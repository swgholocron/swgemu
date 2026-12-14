-- Crafting Guild NPCs on the Hydian Crossroads station. All appearances are vanilla client templates.
-- Spawned from screenplays/village/village_spawn_table.lua (phase 0, all phases).

local function guildNpc(customName, templates, conversationTemplate)
	return Creature:new {
		objectName = "@npc_name:human_base_male",
		customName = customName,
		mobType = MOB_NPC,
		level = 100,
		chanceHit = 0.39,
		damageMin = 290,
		damageMax = 300,
		baseXp = 0,
		baseHAM = 8400,
		baseHAMmax = 10200,
		armor = 0,
		resists = {-1,-1,-1,-1,-1,-1,-1,-1,-1},
		pvpBitmask = NONE,
		creatureBitmask = NONE,
		optionsBitmask = INVULNERABLE + CONVERSABLE,
		diet = HERBIVORE,

		templates = templates,
		lootGroups = {},
		primaryWeapon = "unarmed",
		secondaryWeapon = "none",
		conversationTemplate = conversationTemplate,
		primaryAttacks = {},
		secondaryAttacks = {}
	}
end

trainer_craftingguild_tradesmaster = guildNpc("Crafting Guild Tradesmaster", {
	"object/mobile/dressed_artisan_trainer_01.iff",
	"object/mobile/dressed_artisan_trainer_02.iff",
	"object/mobile/dressed_artisan_trainer_03.iff"
}, "craftingGuildTradesmasterConvoTemplate")
CreatureTemplates:addCreatureTemplate(trainer_craftingguild_tradesmaster, "trainer_craftingguild_tradesmaster")

trainer_craftingguild_quartermaster = guildNpc("Crafting Guild Quartermaster", {
	"object/mobile/dressed_merchant_trainer_01.iff",
	"object/mobile/dressed_merchant_trainer_02.iff",
	"object/mobile/dressed_merchant_trainer_03.iff"
}, "craftingGuildQuartermasterConvoTemplate")
CreatureTemplates:addCreatureTemplate(trainer_craftingguild_quartermaster, "trainer_craftingguild_quartermaster")

trainer_craftingguild_elder = guildNpc("Crafting Guild Elder", {
	"object/mobile/dressed_commoner_old_human_male_01.iff",
	"object/mobile/dressed_commoner_old_twilek_male_01.iff",
	"object/mobile/dressed_commoner_old_zabrak_male_01.iff"
}, "craftingGuildElderConvoTemplate")
CreatureTemplates:addCreatureTemplate(trainer_craftingguild_elder, "trainer_craftingguild_elder")

crafting_guild_recruiter = guildNpc("Ossa Tarlen (Retired Service Corps Quartermaster)", {
	"object/mobile/dressed_commoner_old_zabrak_female_01.iff"
}, "craftingGuildRecruiterConvoTemplate")
crafting_guild_recruiter.objectName = "@npc_name:zabrak_base_female"
CreatureTemplates:addCreatureTemplate(crafting_guild_recruiter, "crafting_guild_recruiter")
