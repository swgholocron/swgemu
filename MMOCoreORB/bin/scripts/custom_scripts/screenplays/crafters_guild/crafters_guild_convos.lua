-- Conversation handlers for the Crafting Guild. Templates are in custom_scripts/mobile/crafters_guild/conversations.lua

---------------------------------------------------------------------------
-- Trainers: the stock trainer, plus the Tradesmaster's unlock check and the guild's own greetings.
---------------------------------------------------------------------------
craftingGuildTrainerConvoHandler = trainerConvHandler:new {}

function craftingGuildTrainerConvoHandler:getInitialScreen(pPlayer, pNpc, pConvTemplate)
	local trainerType = SkillTrainer:getTrainerType(pPlayer, pNpc, pConvTemplate)

	if (CraftersGuild:getTrainerGate(pPlayer, trainerType) ~= nil) then
		return LuaConversationTemplate(pConvTemplate):getScreen("guild_gate")
	end

	return trainerConvHandler.getInitialScreen(self, pPlayer, pNpc, pConvTemplate)
end

function craftingGuildTrainerConvoHandler:runScreenHandlers(pConvTemplate, pPlayer, pNpc, selectedOption, pConvScreen)
	local screenID = LuaConversationScreen(pConvScreen):getScreenID()
	local trainerType = SkillTrainer:getTrainerType(pPlayer, pNpc, pConvTemplate)

	-- Talk for players who don't qualify yet: an opening line, then questions until they leave.
	if (screenID == "guild_gate" or screenID == "guild_talk" or screenID == "guild_bye") then
		local gate = CraftersGuild:getTrainerGate(pPlayer, trainerType)
		local pCloned = LuaConversationScreen(pConvScreen):cloneScreen()
		local cloned = LuaConversationScreen(pCloned)
		local text

		if (screenID == "guild_bye") then
			cloned:setCustomDialogText(CraftersGuild.trainerInfo[trainerType].goodbye)
			return pCloned
		elseif (screenID == "guild_gate") then
			if (gate == "verify") then
				CraftersGuild:setVerified(pPlayer)
			end

			text = CraftersGuild:getGateText(pPlayer, trainerType, gate)
		elseif (selectedOption == 0) then
			text = CraftersGuild:getRequirementsText(pPlayer, trainerType)
		else
			text = CraftersGuild.trainerInfo[trainerType].lore
		end

		-- Option order matters: guild_talk tells the questions apart by selectedOption.
		cloned:setCustomDialogText(text)
		cloned:addOption("What does it take to train with you?", "guild_talk")
		cloned:addOption("Tell me about the Crafting Guild.", "guild_talk")
		cloned:addOption("Goodbye.", "guild_bye")

		return pCloned
	end

	local pResult = trainerConvHandler.runScreenHandlers(self, pConvTemplate, pPlayer, pNpc, selectedOption, pConvScreen)

	-- The stock cost line names credits only; guild training is paid in skill points and guild experience.
	if (screenID == "learn" and pResult ~= nil) then
		local skillList = SkillTrainer:getTeachableSkills(pPlayer, trainerType, true)
		local text = CraftersGuild:getLearnText(pPlayer, skillList[math.floor(selectedOption + 1)])

		if (text ~= nil) then
			LuaConversationScreen(pResult):setCustomDialogText(text)
		end
	end

	if (screenID == "intro" and pResult ~= nil) then
		local greeting = CraftersGuild:getGreeting(pPlayer, trainerType)

		if (greeting ~= nil) then
			LuaConversationScreen(pResult):setCustomDialogText(greeting)
		end
	end

	return pResult
end

---------------------------------------------------------------------------
-- Ossa Tarlen
---------------------------------------------------------------------------
craftingGuildRecruiterConvoHandler = conv_handler:new {}

function craftingGuildRecruiterConvoHandler:getInitialScreen(pPlayer, pNpc, pConvTemplate)
	local convoTemplate = LuaConversationTemplate(pConvTemplate)

	-- A Grey Jedi took the other road for the Force-sensitive the Order passed over; the Guild won't take them.
	if (CreatureObject(pPlayer):hasSkill(CraftersGuild.greyJediSkill)) then
		return convoTemplate:getScreen("grey_path")
	elseif (CraftersGuild:isRecruited(pPlayer)) then
		return convoTemplate:getScreen("recruited")
	elseif (not CraftersGuild:isGlowing(pPlayer)) then
		return convoTemplate:getScreen("not_ready")
	end

	return convoTemplate:getScreen("intro")
end

function craftingGuildRecruiterConvoHandler:runScreenHandlers(pConvTemplate, pPlayer, pNpc, selectedOption, pConvScreen)
	local screenID = LuaConversationScreen(pConvScreen):getScreenID()

	-- Re-check in case the player sat on an old conversation window.
	if (screenID == "accept" and CraftersGuild:isGlowing(pPlayer)) then
		CraftersGuild:recruit(pPlayer)
		CreatureObject(pPlayer):sendSystemMessage("Ossa Tarlen has vouched for you. Find the Crafting Guild Tradesmaster in the station hangar, by the supply crates.")
	end

	return pConvScreen
end
