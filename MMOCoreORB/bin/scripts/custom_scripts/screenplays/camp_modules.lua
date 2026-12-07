-- Camp modules are not in the client's schematic_group datatable, so instead of being
-- learned from a skill group they are granted alongside the camp kit that requires them.
CampModules = { }

local moduleKits = {
	{kit = "object/draft_schematic/scout/item_camp_multi.iff", modules = {"battery", "entertainment_area"}},
	{kit = "object/draft_schematic/scout/item_camp_improved.iff", modules = {"crafting_food", "cloning_tube"}},
	{kit = "object/draft_schematic/scout/item_camp_quality.iff", modules = {"crafting_clothing", "crafting_structure"}},
	{kit = "object/draft_schematic/scout/item_camp_elite.iff", modules = {"crafting_weapon", "crafting_space"}},
	{kit = "object/draft_schematic/scout/item_camp_luxury.iff", modules = {"junk_dealer", "shuttle_beacon"}},
}

function CampModules:playerLoggedIn(pPlayer)
	if (pPlayer == nil) then
		return
	end

	local creature = CreatureObject(pPlayer)

	if (creature == nil) then
		return
	end

	local pGhost = creature:getPlayerObject()

	if (pGhost == nil) then
		return
	end

	local ghost = PlayerObject(pGhost)
	local granted = {}

	for i = 1, #moduleKits do
		local entry = moduleKits[i]

		if (ghost:hasSchematic(entry.kit)) then
			for j = 1, #entry.modules do
				local name = entry.modules[j]
				local applied = ghost:addRewardedSchematic("object/draft_schematic/camp/modules/" .. name .. "_module.iff", 2, 1, true)

				-- addRewardedSchematic returns false when the schematic template could not be found or added.
				granted[#granted + 1] = name .. (applied and "" or " (FAILED)")
			end
		end
	end

	if (#granted > 0) then
		Logger:logEvent("CampModules granted to " .. creature:getFirstName() .. " (" .. creature:getObjectID() .. "): " .. table.concat(granted, ", "), LT_INFO)
	end
end
