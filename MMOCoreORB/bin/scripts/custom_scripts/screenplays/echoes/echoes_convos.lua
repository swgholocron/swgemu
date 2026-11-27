-- Conversation handlers for the Echoes NPCs. Templates are in custom_scripts/mobile/echoes/conversations.lua

---------------------------------------------------------------------------
-- Archivist
---------------------------------------------------------------------------
echoesArchivistConvoHandler = conv_handler:new {}

function echoesArchivistConvoHandler:getInitialScreen(pPlayer, pNpc, pConvTemplate)
	local convoTemplate = LuaConversationTemplate(pConvTemplate)

	if (not Echoes:isEnabled()) then
		return convoTemplate:getScreen("quiet")
	elseif (Echoes:hasState(pPlayer, Echoes.COMPLETE)) then
		-- Lost or deleted Ilyra's holocron? The Archivist hands it back without waiting for a relog.
		Echoes:restoreLostRestored(pPlayer)
		return convoTemplate:getScreen("complete")
	elseif (Echoes:hasState(pPlayer, Echoes.STARTED)) then
		return convoTemplate:getScreen("in_progress")
	elseif (Echoes:isGlowing(pPlayer) and not EchoesConfig.cosmeticForGlowing) then
		return convoTemplate:getScreen("quiet")
	elseif (not Echoes:isEligible(pPlayer)) then
		return convoTemplate:getScreen("not_ready")
	elseif (Echoes:hasAccountCompletion(pPlayer)) then
		return convoTemplate:getScreen("account_offer")
	end

	return convoTemplate:getScreen("intro")
end

function echoesArchivistConvoHandler:runScreenHandlers(pConvTemplate, pPlayer, pNpc, selectedOption, pConvScreen)
	local convoTemplate = LuaConversationTemplate(pConvTemplate)
	local screenID = LuaConversationScreen(pConvScreen):getScreenID()

	if (screenID == "give_core" or screenID == "give_assembled" or screenID == "replace_core") then
		if (screenID == "replace_core" and Echoes:hasCore(pPlayer)) then
			return convoTemplate:getScreen("still_have")
		end

		-- Re-check in case the player sat on an old conversation window.
		if (screenID ~= "replace_core" and (Echoes:hasState(pPlayer, Echoes.STARTED) or not Echoes:isEligible(pPlayer))) then
			return convoTemplate:getScreen("goodbye")
		end

		if (Echoes:isInventoryFull(pPlayer) or not Echoes:giveCore(pPlayer)) then
			return convoTemplate:getScreen("inventory_full")
		end

		if (screenID == "give_core") then
			Echoes:setState(pPlayer, Echoes.STARTED)

			Echoes:playChapter(pPlayer, 1)
		elseif (screenID == "give_assembled") then
			Echoes:setState(pPlayer, Echoes.STARTED + Echoes.ALL_SHARDS)
			Echoes:echoMessage(pPlayer, "Six echoes, already joined, hum in your hands. The holocron turns toward Dantooine.")
		end

		Echoes:refreshMysteryWaypoints(pPlayer, true)
	end

	return pConvScreen
end

---------------------------------------------------------------------------
-- Oren Kaal
---------------------------------------------------------------------------
echoesHermitConvoHandler = conv_handler:new {}

echoesHermitConvoHandler.trialOptions = {
	{ bit = 128, text = "The Trial of Restraint.", screen = "start_restraint" },
	{ bit = 256, text = "The Trial of Compassion.", screen = "start_compassion" },
	{ bit = 512, text = "The Trial of Perception.", screen = "start_perception" },
}

function echoesHermitConvoHandler:getInitialScreen(pPlayer, pNpc, pConvTemplate)
	local convoTemplate = LuaConversationTemplate(pConvTemplate)

	if (not Echoes:isEnabled()) then
		return convoTemplate:getScreen("go_away")
	elseif (Echoes:hasState(pPlayer, Echoes.COMPLETE)) then
		return convoTemplate:getScreen("done")
	elseif (not Echoes:hasState(pPlayer, Echoes.STARTED) or not Echoes:hasAllShards(pPlayer)) then
		return convoTemplate:getScreen("go_away")
	end

	-- Found him: make sure he is easy to find again for the trials.
	Echoes:addOrenWaypoint(pPlayer)
	Echoes:restoreLostCore(pPlayer)

	if (EchoesTrials:getActiveTrial(pPlayer) ~= 0) then
		return convoTemplate:getScreen("trial_active")
	elseif (Echoes:getTrialsPassed(pPlayer) == 3) then
		return convoTemplate:getScreen("all_passed")
	elseif (not Echoes:hasState(pPlayer, Echoes.HERMIT_MET)) then
		return convoTemplate:getScreen("first_meet")
	end

	return convoTemplate:getScreen("trials")
end

function echoesHermitConvoHandler:runScreenHandlers(pConvTemplate, pPlayer, pNpc, selectedOption, pConvScreen)
	local convoTemplate = LuaConversationTemplate(pConvTemplate)
	local screen = LuaConversationScreen(pConvScreen)
	local screenID = screen:getScreenID()

	if (screenID == "first_meet") then
		Echoes:setState(pPlayer, Echoes.HERMIT_MET)
	elseif (screenID == "trials") then
		local pCloned = screen:cloneScreen()
		local cloned = LuaConversationScreen(pCloned)

		cloned:removeAllOptions()

		for _, opt in ipairs(self.trialOptions) do
			if (not Echoes:hasState(pPlayer, opt.bit)) then
				cloned:addOption(opt.text, opt.screen)
			end
		end

		cloned:addOption("Not yet.", "later")

		return pCloned
	elseif (screenID == "start_restraint" or screenID == "start_compassion" or screenID == "start_perception") then
		return self:startTrial(convoTemplate, pConvScreen, pPlayer, pNpc, screenID)
	elseif (screenID == "reveal") then
		if (Echoes:getTrialsPassed(pPlayer) == 3 and not Echoes:hasState(pPlayer, Echoes.COMPLETE)) then
			EchoesTrials:startReveal(pPlayer, pNpc)
		end
	end

	return pConvScreen
end

function echoesHermitConvoHandler:startTrial(convoTemplate, pConvScreen, pPlayer, pNpc, screenID)
	if (EchoesTrials:getActiveTrial(pPlayer) ~= 0) then
		return convoTemplate:getScreen("trial_active")
	end

	local bit

	for _, opt in ipairs(self.trialOptions) do
		if (opt.screen == screenID) then
			bit = opt.bit
		end
	end

	if (Echoes:hasState(pPlayer, bit)) then
		return convoTemplate:getScreen("later")
	end

	local left = EchoesTrials:getCooldownLeft(pPlayer, bit)

	if (left > 0) then
		local pCloned = LuaConversationScreen(convoTemplate:getScreen("cooldown")):cloneScreen()
		local minutes = math.max(1, math.ceil(left / 60))

		LuaConversationScreen(pCloned):setCustomDialogText("Not yet. You failed that one; sit with it a while. Come back in " .. minutes .. " minute" .. (minutes == 1 and "" or "s") .. ".")

		return pCloned
	end

	if (bit == Echoes.TRIAL_RESTRAINT) then
		EchoesTrials:startRestraint(pPlayer)
	elseif (bit == Echoes.TRIAL_COMPASSION) then
		EchoesTrials:startCompassion(pPlayer)
	else
		EchoesTrials:startPerception(pPlayer, pNpc)
	end

	return pConvScreen
end

---------------------------------------------------------------------------
-- Wounded stranger (Trial of Compassion)
---------------------------------------------------------------------------
echoesWoundedConvoHandler = conv_handler:new {}

function echoesWoundedConvoHandler:isOwner(pPlayer, pNpc)
	local pOwner = EchoesTrials:getNpcOwner(pNpc)

	return pOwner ~= nil and SceneObject(pOwner):getObjectID() == SceneObject(pPlayer):getObjectID()
		and EchoesTrials:getActiveTrial(pPlayer) == EchoesTrials.COMPASSION
end

function echoesWoundedConvoHandler:getInitialScreen(pPlayer, pNpc, pConvTemplate)
	local convoTemplate = LuaConversationTemplate(pConvTemplate)

	if (not self:isOwner(pPlayer, pNpc)) then
		return convoTemplate:getScreen("not_yours")
	end

	return convoTemplate:getScreen("plea")
end

function echoesWoundedConvoHandler:runScreenHandlers(pConvTemplate, pPlayer, pNpc, selectedOption, pConvScreen)
	local screen = LuaConversationScreen(pConvScreen)
	local screenID = screen:getScreenID()

	if (screenID == "plea") then
		local pCloned = screen:cloneScreen()

		LuaConversationScreen(pCloned):setCustomDialogText(EchoesTrials:getPlea(pNpc))

		return pCloned
	elseif ((screenID == "helped" or screenID == "took" or screenID == "walked") and self:isOwner(pPlayer, pNpc)) then
		-- Let the npc finish its line before it disappears.
		writeStringData(SceneObject(pPlayer):getObjectID() .. ":EchoesTrial:choice", screenID)
		createEvent(3000, "echoesWoundedConvoHandler", "resolveLater", pPlayer, tostring(SceneObject(pNpc):getObjectID()))
	end

	return pConvScreen
end

function echoesWoundedConvoHandler:resolveLater(pPlayer, npcID)
	if (pPlayer == nil) then
		return
	end

	local playerID = SceneObject(pPlayer):getObjectID()
	local choice = readStringData(playerID .. ":EchoesTrial:choice")
	local pNpc = getSceneObject(tonumber(npcID))

	deleteStringData(playerID .. ":EchoesTrial:choice")

	if (choice == "" or pNpc == nil) then
		return
	end

	EchoesTrials:resolveCompassion(pPlayer, pNpc, choice)
end
