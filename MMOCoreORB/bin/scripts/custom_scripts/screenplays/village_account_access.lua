-- Account-wide village entry: once any character on an account completes the Village Elder quest, every character on
-- that account may pass the village barrier and sees the Village Shuttleport on travel terminals.
-- Only entry is shared. Jedi progression (Force Sensitive skills, village quests) stays per character.
-- The C++ side reads the flag in src/server/zone/managers/planet/FsVillageTravel.h; the key format must match.

local QuestManager = require("managers.quest.quest_manager")

VillageAccountAccess = {}

function VillageAccountAccess:getKey(pPlayer)
	local pGhost = CreatureObject(pPlayer):getPlayerObject()

	if (pGhost == nil) then
		return nil
	end

	return "VillageAccess:" .. PlayerObject(pGhost):getAccountID()
end

-- Records the account flag if this character has completed the Village Elder quest. Safe to call any time.
function VillageAccountAccess:record(pPlayer)
	if (pPlayer == nil or not QuestManager.hasCompletedQuest(pPlayer, QuestManager.quests.FS_VILLAGE_ELDER)) then
		return
	end

	local key = self:getKey(pPlayer)

	if (key ~= nil and getQuestStatus(key) ~= "1") then
		setQuestStatus(key, "1")
	end
end

-- Record the flag the moment the quest completes, wherever it's completed from.
local stockCompleteQuest = QuestManager.completeQuest

QuestManager.completeQuest = function(pPlayer, quest)
	local result = stockCompleteQuest(pPlayer, quest)

	if (quest == QuestManager.quests.FS_VILLAGE_ELDER) then
		VillageAccountAccess:record(pPlayer)
	end

	return result
end
