-- GM testing tools for the Echoes unlock. Opened from /gmFsVillage -> "Echoes unlock tools".
-- Acts on your current target if it is a player, otherwise on yourself. Teleports always move you.

EchoesGmSui = ScreenPlay:new {}

-- Entry point from the village GM panel (VillageGmSui dispatches by name).
function VillageGmSui.echoesTools(pPlayer)
	EchoesGmSui:showMain(pPlayer)
end

function EchoesGmSui:isGm(pPlayer)
	local pGhost = CreatureObject(pPlayer):getPlayerObject()

	return pGhost ~= nil and PlayerObject(pGhost):isPrivileged()
end

function EchoesGmSui:getTarget(pPlayer)
	local pTarget = getSceneObject(CreatureObject(pPlayer):getTargetID())

	if (pTarget ~= nil and SceneObject(pTarget):isPlayerCreature()) then
		return pTarget
	end

	return pPlayer
end

function EchoesGmSui:yesNo(value)
	return value and "yes" or "no"
end

function EchoesGmSui:getStatusText(pTarget)
	local playerID = SceneObject(pTarget):getObjectID()
	local lines = {}

	local function add(label, value)
		table.insert(lines, " \\#pcontrast1 " .. label .. ": \\#pcontrast2 " .. tostring(value))
	end

	add("Player", CreatureObject(pTarget):getFirstName() .. " (" .. playerID .. ")")
	add("System selected", Echoes:isEnabled() and "CUSTOM (Echoes active)" or "not CUSTOM (Echoes off)")
	add("Master professions", Echoes:getMasterCount(pTarget) .. " (needs " .. EchoesConfig.minMasterProfessions .. ")")
	add("GM eligibility bypass", self:yesNo(readScreenPlayData(pTarget, "Echoes", "gmBypass") == "1"))
	add("Eligible", self:yesNo(Echoes:isEligible(pTarget)))
	add("Glowing", self:yesNo(Echoes:isGlowing(pTarget)))
	add("Account already completed", self:yesNo(Echoes:hasAccountCompletion(pTarget)))
	add("Holocron given", self:yesNo(Echoes:hasState(pTarget, Echoes.STARTED)) .. ", carrying: " .. self:yesNo(Echoes:hasCore(pTarget)))

	local shards = {}

	for _, shard in ipairs(EchoesConfig.shards) do
		table.insert(shards, shard.key .. (Echoes:hasState(pTarget, shard.bit) and "+" or "-"))
	end

	add("Shards", table.concat(shards, " "))
	add("Met Oren", self:yesNo(Echoes:hasState(pTarget, Echoes.HERMIT_MET)))

	for _, trial in ipairs({ { "Restraint", Echoes.TRIAL_RESTRAINT }, { "Compassion", Echoes.TRIAL_COMPASSION }, { "Perception", Echoes.TRIAL_PERCEPTION } }) do
		local left = EchoesTrials:getCooldownLeft(pTarget, trial[2])
		local text = Echoes:hasState(pTarget, trial[2]) and "passed" or "not passed"

		if (left > 0) then
			text = text .. ", cooldown " .. math.ceil(left / 60) .. " min"
		end

		add("Trial of " .. trial[1], text)
	end

	add("Unlock complete", self:yesNo(Echoes:hasState(pTarget, Echoes.COMPLETE)))
	add("Active shard fight", self:yesNo(Echoes:isEncounterActive(pTarget)) .. ", active dig: " .. self:yesNo(readStringData(playerID .. ":Echoes:dig") ~= ""))
	add("Active trial", ({ [0] = "none", "Restraint", "Compassion", "Perception", "Reveal" })[EchoesTrials:getActiveTrial(pTarget)] or "?")

	return table.concat(lines, "\n")
end

function EchoesGmSui:showMain(pPlayer)
	if (pPlayer == nil or not self:isGm(pPlayer)) then
		return
	end

	local pTarget = self:getTarget(pPlayer)

	local sui = SuiListBox.new("EchoesGmSui", "mainCallback")
	sui.setTargetNetworkId(SceneObject(pTarget):getObjectID())
	sui.setTitle("Echoes GM Tools")
	sui.setPrompt(self:getStatusText(pTarget))

	sui.add("-- STAGES (each one includes everything before it) --", "")
	sui.add("Stage 0: Reset ALL Echoes progress", "reset")
	sui.add("Stage 1: Give Holocron (hunt started)", "stage1")
	sui.add("Stage 2: All 5 shards (ready for Oren)", "stage2")
	sui.add("Stage 3: Met Oren (trials menu open)", "stage3")
	sui.add("Stage 4: All 3 trials passed (ready for reveal)", "stage4")
	sui.add("Stage 5: Force complete unlock (glow + Old Man intro)", "stage5")

	sui.add("-- SINGLE STEPS --", "")

	for _, shard in ipairs(EchoesConfig.shards) do
		sui.add("Grant shard: " .. shard.key .. " (" .. shard.planet .. ")", "shard_" .. shard.key)
	end

	sui.add("Pass Trial of Restraint", "trial_restraint")
	sui.add("Pass Trial of Compassion", "trial_compassion")
	sui.add("Pass Trial of Perception", "trial_perception")

	sui.add("-- FIXES --", "")
	sui.add("Toggle eligibility bypass (no master badge needed)", "bypass")
	sui.add("Clear trial cooldowns", "cooldowns")
	sui.add("End active fight / dig / trial", "cleanup")
	sui.add("Give a replacement Holocron", "givecore")
	sui.add("Set account-completed flag (alt shortcut)", "account_set")
	sui.add("Clear account-completed flag", "account_clear")

	sui.add("-- TELEPORT YOURSELF --", "")
	sui.add("Teleport to the Archivist", "tp_archivist")
	sui.add("Teleport to Oren Kaal", "tp_hermit")

	for _, shard in ipairs(EchoesConfig.shards) do
		sui.add("Teleport to shard site: " .. shard.key, "tp_" .. shard.key)
	end

	sui.sendTo(pPlayer)
end

function EchoesGmSui:mainCallback(pPlayer, pSui, eventIndex, args)
	if (eventIndex == 1 or args == nil or tonumber(args) == nil or tonumber(args) < 0) then
		return
	end

	if (not self:isGm(pPlayer)) then
		return
	end

	local pPageData = LuaSuiBoxPage(pSui):getSuiPageData()

	if (pPageData == nil) then
		return
	end

	local pageData = LuaSuiPageData(pPageData)
	local action = pageData:getStoredData(tostring(args))
	local pTarget = getSceneObject(pageData:getTargetNetworkId())

	if (pTarget == nil or not SceneObject(pTarget):isPlayerCreature()) then
		CreatureObject(pPlayer):sendSystemMessage("Echoes GM: target player not found.")
		return
	end

	if (action ~= nil and action ~= "") then
		local result = self:runAction(pPlayer, pTarget, action)

		-- Keep the target's mystery waypoints in step with whatever just changed.
		Echoes:refreshMysteryWaypoints(pTarget, false)

		if (result ~= nil) then
			CreatureObject(pPlayer):sendSystemMessage("Echoes GM: " .. result)
		end
	end

	-- Teleports move the GM away, so don't reopen the window for them.
	if (action == nil or string.sub(action, 1, 3) ~= "tp_") then
		self:showMain(pPlayer)
	end
end

function EchoesGmSui:ensureCore(pTarget)
	Echoes:setState(pTarget, Echoes.STARTED)

	if (not Echoes:hasCore(pTarget)) then
		Echoes:giveCore(pTarget)
	end
end

function EchoesGmSui:teleport(pPlayer, planet, x, y)
	if (not isZoneEnabled(planet)) then
		return planet .. " is not enabled on this server."
	end

	SceneObject(pPlayer):switchZone(planet, x, 0, y, 0)
	return "teleported to " .. planet .. " " .. x .. ", " .. y
end

function EchoesGmSui:runAction(pPlayer, pTarget, action)
	local name = CreatureObject(pTarget):getFirstName()

	if (action == "reset") then
		EchoesTrials:finish(pTarget)
		Echoes:endEncounter(pTarget, true)
		deleteStringData(SceneObject(pTarget):getObjectID() .. ":Echoes:dig")
		CreatureObject(pTarget):removeScreenPlayState(2047, Echoes.stateName)

		for _, bit in ipairs({ Echoes.TRIAL_RESTRAINT, Echoes.TRIAL_COMPASSION, Echoes.TRIAL_PERCEPTION }) do
			deleteScreenPlayData(pTarget, "Echoes", "failed" .. bit)
		end

		deleteScreenPlayData(pTarget, "Echoes", "compassionAttempts")

		for key, _ in pairs(EchoesConfig.clues) do
			deleteScreenPlayData(pTarget, "Echoes", "listen_" .. key)
		end
		Echoes:removeOrenWaypoint(pTarget)

		local pInventory = Echoes:getInventory(pTarget)
		local pCore = pInventory and getContainerObjectByTemplate(pInventory, Echoes.coreTemplate, true)

		if (pCore ~= nil) then
			SceneObject(pCore):destroyObjectFromWorld()
			SceneObject(pCore):destroyObjectFromDatabase()
		end

		return name .. ": all Echoes progress reset. (Glowing / village progress is NOT touched.)"
	elseif (action == "stage1") then
		self:ensureCore(pTarget)
		return name .. ": at Stage 1, holocron given."
	elseif (action == "stage2" or action == "stage3" or action == "stage4") then
		self:ensureCore(pTarget)
		Echoes:setState(pTarget, Echoes.ALL_SHARDS)

		if (action ~= "stage2") then
			Echoes:setState(pTarget, Echoes.HERMIT_MET)
		end

		if (action == "stage4") then
			Echoes:setState(pTarget, Echoes.ALL_TRIALS)
		end

		return name .. ": moved to " .. action .. "."
	elseif (action == "stage5") then
		self:ensureCore(pTarget)
		Echoes:setState(pTarget, Echoes.ALL_SHARDS + Echoes.HERMIT_MET + Echoes.ALL_TRIALS)
		EchoesTrials:finish(pTarget)
		Echoes:completeUnlock(pTarget)
		return name .. ": unlock completed."
	elseif (string.sub(action, 1, 6) == "shard_") then
		local shard = Echoes:getShardByKey(string.sub(action, 7))

		if (shard == nil) then
			return "unknown shard."
		end

		self:ensureCore(pTarget)
		Echoes:grantShard(pTarget, shard, false)
		return name .. ": granted shard " .. shard.key .. "."
	elseif (string.sub(action, 1, 6) == "trial_") then
		local bits = { restraint = Echoes.TRIAL_RESTRAINT, compassion = Echoes.TRIAL_COMPASSION, perception = Echoes.TRIAL_PERCEPTION }
		local bit = bits[string.sub(action, 7)]

		Echoes:setState(pTarget, bit + Echoes.HERMIT_MET)
		return name .. ": trial passed."
	elseif (action == "bypass") then
		if (readScreenPlayData(pTarget, "Echoes", "gmBypass") == "1") then
			deleteScreenPlayData(pTarget, "Echoes", "gmBypass")
			return name .. ": eligibility bypass OFF."
		end

		writeScreenPlayData(pTarget, "Echoes", "gmBypass", "1")
		return name .. ": eligibility bypass ON."
	elseif (action == "cooldowns") then
		for _, bit in ipairs({ Echoes.TRIAL_RESTRAINT, Echoes.TRIAL_COMPASSION, Echoes.TRIAL_PERCEPTION }) do
			deleteScreenPlayData(pTarget, "Echoes", "failed" .. bit)
		end

		return name .. ": trial cooldowns cleared."
	elseif (action == "cleanup") then
		EchoesTrials:finish(pTarget)
		Echoes:endEncounter(pTarget, true)
		deleteStringData(SceneObject(pTarget):getObjectID() .. ":Echoes:dig")
		return name .. ": active fight, dig and trial cleared."
	elseif (action == "givecore") then
		if (Echoes:hasCore(pTarget)) then
			return name .. " already carries a holocron."
		end

		Echoes:giveCore(pTarget)
		return name .. ": holocron given."
	elseif (action == "account_set") then
		Echoes:setAccountCompletion(pTarget)
		return name .. ": account flag set. Alts on this account skip to Oren."
	elseif (action == "account_clear") then
		local key = Echoes:getAccountKey(pTarget)

		if (key ~= nil) then
			removeQuestStatus(key)
		end

		return name .. ": account flag cleared."
	elseif (action == "tp_archivist") then
		local loc = EchoesConfig.archivist
		return self:teleport(pPlayer, loc.planet, loc.x + 3, loc.y + 3)
	elseif (action == "tp_hermit") then
		local loc = EchoesConfig.hermit
		return self:teleport(pPlayer, loc.planet, loc.x + 3, loc.y + 3)
	elseif (string.sub(action, 1, 3) == "tp_") then
		local shard = Echoes:getShardByKey(string.sub(action, 4))

		if (shard ~= nil) then
			return self:teleport(pPlayer, shard.planet, shard.x, shard.y)
		end
	end

	return nil
end
