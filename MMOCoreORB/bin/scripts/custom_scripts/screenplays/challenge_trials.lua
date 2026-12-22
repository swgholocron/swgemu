-- Challenge Trials.
--
-- Trial Master Varek stands in the Hydian Crossroads hangar. A player takes a trial against one of the galaxy's hardest
-- bosses, with a handicap: while the trial is running, healing items and stims are forbidden (the medical commands refuse,
-- see QueueCommand::doCommonMedicalCommandChecks, which looks at the player's "ChallengeTrial" screenplay state).
--
--   Complete  land the killing blow on the trial's boss. Grouped players who are also on that trial and within 150 m
--             complete it with you.
--   Fail      you are incapacitated or killed, you log out, three hours pass, or you abandon it.
--
-- Rewards (credits and bonus loot) can be earned once every 20 hours per trial, and the first completion of each trial
-- also gives a Trial Medal to keep. Completed trials are counted on the player and shown by the Trial Master.
--
-- Switch: CustomChallengeTrials in conf/config.lua.

ChallengeTrials = ScreenPlay:new {
	numberOfActs = 1,
	screenplayName = "ChallengeTrials",

	stateName = "ChallengeTrial",
	timeLimitSeconds = 3 * 60 * 60,
	rewardCooldownSeconds = 20 * 60 * 60,
	tickMilliseconds = 5 * 1000,
	shareRange = 150,
	medalTemplate = "object/tangible/loot/misc/medallion_dark_jedi_s01.iff",

	master = { cell = 8, x = 44.0, z = 0.8, y = -24.0, heading = 225 },

	trials = {
		{ key = "warren", name = "The Warren", boss = "warren_agro_droid_boss", where = "the Warren, Dantooine",
			credits = 150000, loot = { group = "tierthree", level = 200, rolls = 2 } },
		{ key = "overlord", name = "Death Watch Overlord", boss = "death_watch_overlord", where = "the Death Watch Bunker, Endor",
			credits = 250000, loot = { group = "tierthree", level = 230, rolls = 2 } },
		{ key = "axkva", name = "Axkva Min", boss = "axkva_min", where = "the Dathomir nightsister stronghold",
			credits = 400000, loot = { group = "tierdiamond", level = 280, rolls = 2 } },
		{ key = "krayt", name = "Ancient Krayt Dragon", boss = "krayt_dragon_ancient", where = "the Tatooine wastes",
			credits = 450000, loot = { group = "tierdiamond", level = 290, rolls = 2 }, extra = { group = "eliteWeaponsNamed", level = 290, chance = 30 } },
		{ key = "snoke", name = "Snoke", boss = "som_dark_jedi_boss", where = "the General's Bunker, Lok",
			credits = 600000, loot = { group = "tierdiamond", level = 300, rolls = 3 }, extra = { group = "eliteWeaponsNamed", level = 300, chance = 50 } },
	},
}

registerScreenPlay("ChallengeTrials", true)

-----------------------------------------------------------------------------------------------
-- player data (persists with the character)
-----------------------------------------------------------------------------------------------
function ChallengeTrials:getData(pPlayer, name)
	return readScreenPlayData(pPlayer, "ChallengeTrials", name) or ""
end

function ChallengeTrials:setData(pPlayer, name, value)
	writeScreenPlayData(pPlayer, "ChallengeTrials", name, tostring(value))
end

function ChallengeTrials:getTime(pPlayer, name)
	return tonumber(self:getData(pPlayer, name)) or 0
end

function ChallengeTrials:findTrial(key)
	for index, trial in ipairs(self.trials) do
		if (trial.key == key) then
			return trial, index
		end
	end

	return nil
end

function ChallengeTrials:activeTrial(pPlayer)
	if ((CreatureObject(pPlayer):hasScreenPlayState(1, self.stateName)) == false) then
		return nil
	end

	return self:findTrial(self:getData(pPlayer, "active"))
end

function ChallengeTrials:completedCount(pPlayer)
	local count = 0

	for _, trial in ipairs(self.trials) do
		if (self:getData(pPlayer, "done:" .. trial.key) == "1") then
			count = count + 1
		end
	end

	return count
end

-----------------------------------------------------------------------------------------------
-- the Trial Master
-----------------------------------------------------------------------------------------------
function ChallengeTrials:start()
	if (not isCustomContentEnabled("ChallengeTrials")) then
		return
	end

	self:spawnMaster()
end

function ChallengeTrials:spawnMaster()
	if (HydianCrossroads == nil) then
		return
	end

	local pStation = getSceneObject(HydianCrossroads.stationId)

	if (pStation == nil) then
		printf("ChallengeTrials: the Hydian station is not loaded, no Trial Master\n")
		return
	end

	local m = self.master
	local pCell = BuildingObject(pStation):getCell(m.cell)

	if (pCell == nil) then
		printf("ChallengeTrials: station cell %d is missing, no Trial Master\n", m.cell)
		return
	end

	local pNpc = spawnMobile(HydianCrossroads.planet, "hydian_trial_master", 0, m.x, m.z, m.y, m.heading, SceneObject(pCell):getObjectID())

	if (pNpc == nil) then
		printf("ChallengeTrials: could not spawn the Trial Master\n")
		return
	end

	HydianCrossroads:holdStill(pNpc)
	CreatureObject(pNpc):setOptionsBitmask(264)
	createObserver(OBJECTRADIALUSED, "ChallengeTrials", "masterUsed", pNpc)
end

function ChallengeTrials:describe(pPlayer, trial)
	local line = trial.name .. " (" .. trial.where .. ")"
	local done = self:getData(pPlayer, "done:" .. trial.key) == "1"
	local left = self:getTime(pPlayer, "reward:" .. trial.key) + self.rewardCooldownSeconds - getTimestamp()

	if (done) then
		line = line .. " - completed"
	end

	if (left > 0) then
		line = line .. " (reward again in " .. math.ceil(left / 3600) .. "h)"
	else
		line = line .. " - " .. trial.credits .. " credits"
	end

	return line
end

function ChallengeTrials:masterUsed(pNpc, pPlayer)
	if (pPlayer == nil or not SceneObject(pPlayer):isPlayerCreature()) then
		return 0
	end

	local active = self:activeTrial(pPlayer)
	local sui = SuiListBox.new("ChallengeTrials", "masterChosen")

	sui.setTitle("Challenge Trials")
	sui.setPrompt("Take on one of the galaxy's greatest bosses with a handicap: healing items and stims are forbidden until you finish. "
		.. "You fail if you fall, log out, abandon it, or three hours pass. Land the killing blow on the boss to complete it (grouped trial-takers "
		.. "within " .. self.shareRange .. " m complete it with you). Trials completed: " .. self:completedCount(pPlayer) .. " of " .. #self.trials .. "."
		.. (active ~= nil and ("\n\nCurrent trial: " .. active.name .. ".") or ""))

	for _, trial in ipairs(self.trials) do
		sui.add(self:describe(pPlayer, trial), "")
	end

	if (active ~= nil) then
		sui.add("Abandon the current trial", "")
	end

	sui.sendTo(pPlayer)

	return 0
end

function ChallengeTrials:masterChosen(pPlayer, pSui, eventIndex, args)
	if (pPlayer == nil or eventIndex == 1) then
		return
	end

	local row = tonumber(args)

	if (row == nil) then
		return
	end

	if (row == #self.trials) then
		if (self:activeTrial(pPlayer) ~= nil) then
			self:fail(pPlayer, "You abandon the trial.")
		end

		return
	end

	local trial = self.trials[row + 1]

	if (trial ~= nil) then
		self:begin(pPlayer, trial)
	end
end

-----------------------------------------------------------------------------------------------
-- running a trial
-----------------------------------------------------------------------------------------------
function ChallengeTrials:begin(pPlayer, trial)
	if (self:activeTrial(pPlayer) ~= nil) then
		CreatureObject(pPlayer):sendSystemMessage("You are already on a trial. Abandon it first.")
		return
	end

	if (CreatureObject(pPlayer):isInCombat()) then
		CreatureObject(pPlayer):sendSystemMessage("Finish your fight first.")
		return
	end

	local token = tostring(getTimestamp())

	self:setData(pPlayer, "active", trial.key)
	self:setData(pPlayer, "started", token)
	CreatureObject(pPlayer):setScreenPlayState(1, self.stateName)

	dropObserver(KILLEDCREATURE, "ChallengeTrials", "killed", pPlayer)
	createObserver(KILLEDCREATURE, "ChallengeTrials", "killed", pPlayer)

	CreatureObject(pPlayer):sendSystemMessage("Challenge Trial begun: " .. trial.name .. " (" .. trial.where .. "). Healing items and stims are forbidden. "
		.. "Land the killing blow on the boss within three hours.")

	createEvent(self.tickMilliseconds, "ChallengeTrials", "tick", pPlayer, token)
end

function ChallengeTrials:endState(pPlayer)
	CreatureObject(pPlayer):removeScreenPlayState(1, self.stateName)
	dropObserver(KILLEDCREATURE, "ChallengeTrials", "killed", pPlayer)
	self:setData(pPlayer, "active", "")
	self:setData(pPlayer, "started", "")
end

function ChallengeTrials:fail(pPlayer, reason)
	local trial = self:activeTrial(pPlayer)

	self:endState(pPlayer)

	CreatureObject(pPlayer):sendSystemMessage((reason or "Your trial is over.") .. (trial ~= nil and (" The " .. trial.name .. " trial is failed. You can try again whenever you like.") or ""))
end

-- Every few seconds: still the same trial, alive, in time?
function ChallengeTrials:tick(pPlayer, token)
	if (pPlayer == nil) then
		return
	end

	if (self:getData(pPlayer, "started") ~= token or self:activeTrial(pPlayer) == nil) then
		return
	end

	local started = tonumber(token) or 0

	if (CreatureObject(pPlayer):isDead() or CreatureObject(pPlayer):isIncapacitated()) then
		self:fail(pPlayer, "You have fallen.")
	elseif (getTimestamp() - started >= self.timeLimitSeconds) then
		self:fail(pPlayer, "Your three hours are up.")
	else
		createEvent(self.tickMilliseconds, "ChallengeTrials", "tick", pPlayer, token)
	end
end

-- A trial is over when you log out: the handicap state is cleared on login
function ChallengeTrials:playerLoggedIn(pPlayer)
	if (pPlayer == nil) then
		return
	end

	if (CreatureObject(pPlayer):hasScreenPlayState(1, self.stateName)) then
		self:endState(pPlayer)
		CreatureObject(pPlayer):sendSystemMessage("Your Challenge Trial ended when you logged out.")
	end
end

-----------------------------------------------------------------------------------------------
-- completing
-----------------------------------------------------------------------------------------------
function ChallengeTrials:killed(pPlayer, pVictim)
	if (pVictim == nil) then
		return 0
	end

	if (pPlayer == nil) then
		return 1
	end

	local trial = self:activeTrial(pPlayer)

	if (trial == nil) then
		return 1
	end

	if (not SceneObject(pVictim):isAiAgent() or AiAgent(pVictim):getCreatureTemplateName() ~= trial.boss) then
		return 0
	end

	self:complete(pPlayer, trial)

	-- grouped trial-takers on the same trial, near enough, complete it too
	if (CreatureObject(pPlayer):isGrouped()) then
		local myId = SceneObject(pPlayer):getObjectID()

		for i = 0, CreatureObject(pPlayer):getGroupSize() - 1 do
			local pMember = CreatureObject(pPlayer):getGroupMember(i)

			if (pMember ~= nil and SceneObject(pMember):isPlayerCreature() and SceneObject(pMember):getObjectID() ~= myId
				and SceneObject(pMember):isInRangeWithObject(pPlayer, self.shareRange)) then
				local memberTrial = self:activeTrial(pMember)

				if (memberTrial ~= nil and memberTrial.key == trial.key) then
					self:complete(pMember, memberTrial)
				end
			end
		end
	end

	return 1
end

function ChallengeTrials:complete(pPlayer, trial)
	local now = getTimestamp()
	local first = self:getData(pPlayer, "done:" .. trial.key) ~= "1"
	local rewarded = now >= self:getTime(pPlayer, "reward:" .. trial.key) + self.rewardCooldownSeconds

	self:endState(pPlayer)
	self:setData(pPlayer, "done:" .. trial.key, "1")

	local message = "Challenge Trial complete: " .. trial.name .. "!"

	if (rewarded) then
		self:setData(pPlayer, "reward:" .. trial.key, now)
		message = message .. " " .. self:reward(pPlayer, trial, first)
	else
		message = message .. " (Its reward is on cooldown.)"
	end

	CreatureObject(pPlayer):sendSystemMessage(message)

	if (first) then
		broadcastToGalaxy(pPlayer, "has completed the " .. trial.name .. " Challenge Trial without a single healing item!")
	end
end

function ChallengeTrials:reward(pPlayer, trial, first)
	local pInventory = SceneObject(pPlayer):getSlottedObject("inventory")
	local got = 0

	CreatureObject(pPlayer):addCashCredits(trial.credits, true)

	if (pInventory ~= nil) then
		for _ = 1, trial.loot.rolls do
			if (not SceneObject(pInventory):isContainerFullRecursive()) then
				createLoot(pInventory, trial.loot.group, trial.loot.level, false)
				got = got + 1

				if (trial.extra ~= nil and getRandomNumber(1, 100) <= trial.extra.chance) then
					createLoot(pInventory, trial.extra.group, trial.extra.level, false)
					got = got + 1
				end
			end
		end

		if (first and not SceneObject(pInventory):isContainerFullRecursive()) then
			local pMedal = giveItem(pInventory, self.medalTemplate, -1)

			if (pMedal ~= nil) then
				SceneObject(pMedal):setCustomObjectName("Trial Medal: " .. trial.name)
			end
		end
	end

	return trial.credits .. " credits, " .. got .. " bonus item" .. (got == 1 and "" or "s") .. (first and ", and a Trial Medal" or "") .. "."
end
