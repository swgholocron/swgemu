-- Account-wide village rules.
--   Entry:   once any character on an account completes the Village Elder quest, every character on that account may
--            pass the village barrier and sees the Village Shuttleport on travel terminals. The C++ side reads the flag
--            in src/server/zone/managers/planet/FsVillageTravel.h; the key format must match.
--   Glowing: once any character on an account becomes glowing, every other character on it is made glowing on its next
--            login and starts the stock village intro (Old Man, Sith Shadow, Village Elder) from there.
-- Village quests and Force Sensitive skills still progress per character.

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


---------------------------------------------------------------------------
-- Account-wide glowing
---------------------------------------------------------------------------
function VillageAccountAccess:getGlowingKey(pPlayer)
	local pGhost = CreatureObject(pPlayer):getPlayerObject()

	if (pGhost == nil) then
		return nil
	end

	return "GlowingAccount:" .. PlayerObject(pGhost):getAccountID()
end

function VillageAccountAccess:isGlowing(pPlayer)
	return VillageJediManagerCommon.hasJediProgressionScreenPlayState(pPlayer, VILLAGE_JEDI_PROGRESSION_GLOWING)
end

function VillageAccountAccess:recordGlowing(pPlayer)
	if (pPlayer == nil or not self:isGlowing(pPlayer)) then
		return
	end

	local key = self:getGlowingKey(pPlayer)

	if (key ~= nil and getQuestStatus(key) ~= "1") then
		setQuestStatus(key, "1")
	end
end

-- Every route to glowing (holocron unlock, badges, GM tools) sets the state through this one function.
local stockSetProgression = VillageJediManagerCommon.setJediProgressionScreenPlayState

VillageJediManagerCommon.setJediProgressionScreenPlayState = function(pPlayer, state)
	stockSetProgression(pPlayer, state)

	if (state == VILLAGE_JEDI_PROGRESSION_GLOWING) then
		VillageAccountAccess:recordGlowing(pPlayer)
	end
end

-- Called from VillageJediManager:onPlayerLoggedIn.
function VillageAccountAccess:onLoggedIn(pPlayer)
	if (pPlayer == nil) then
		return
	end

	self:record(pPlayer)
	self:recordGlowing(pPlayer)

	if (self:isGlowing(pPlayer)) then
		return
	end

	local key = self:getGlowingKey(pPlayer)

	if (key ~= nil and getQuestStatus(key) == "1") then
		-- Let the rest of the login settle before the intro starts.
		createEvent(5 * 1000, "VillageAccountAccess", "inheritGlowing", pPlayer, "")
	end
end

function VillageAccountAccess:inheritGlowing(pPlayer)
	if (pPlayer == nil or self:isGlowing(pPlayer)) then
		return
	end

	VillageJediManagerCommon.setJediProgressionScreenPlayState(pPlayer, VILLAGE_JEDI_PROGRESSION_GLOWING)
	dropObserver(BADGEAWARDED, "Glowing", "badgeAwardedEventHandler", pPlayer)
	FsIntro:startPlayerOnIntro(pPlayer)

	CreatureObject(pPlayer):sendSystemMessage("The Force stirs within you, as it once stirred in someone close to you. You feel strangely watched.")
end
