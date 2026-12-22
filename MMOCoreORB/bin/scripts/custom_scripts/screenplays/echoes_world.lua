-- Echoes World Changes.
--
-- Every time a player recovers an echo shard, the galaxy remembers. Each of the five echo sites keeps a count of how many
-- seekers have found its echo, and the site changes as the count grows (changes stay across restarts):
--   1 finder   an Echo Keeper comes to tend the site
--   5 finders  a camp fire is lit and a Pilgrim joins the Keeper
--   15 finders a second Pilgrim comes, and the Keeper has the echo's story to tell
-- The Keeper's menu: rest by the fire (full heal and all wounds, once every 30 minutes), hear the echo's story (once the
-- site has its camp, for those who carry that echo), and see how the site has grown.
--
-- The Convergence: a Warden stands beside the Archivist on Dantooine. Seekers who each carry a DIFFERENT echo can join
-- the Convergence there; when three or more are gathered (each matched to an echo of their own, joined within the last
-- two minutes, within 30 m) the echoes sing together: everyone gets credits and a bonus loot roll, and the galaxy is told.
-- A seeker can take part once a week.
--
-- Only runs when the Echoes unlock is on and CustomEchoesWorldChanges is on in conf/config.lua.

EchoesWorld = ScreenPlay:new {
	numberOfActs = 1,
	screenplayName = "EchoesWorld",

	keyPrefix = "EchoesWorld:",
	stageFinders = { 1, 5, 15 },
	keeperOffsetMin = 4,
	keeperOffsetMax = 12,

	restSeconds = 30 * 60,
	convergeCooldownSeconds = 7 * 24 * 60 * 60,
	joinSeconds = 120,
	gatherSeconds = 15,
	joinRange = 30,
	minParticipants = 3,
	convergeCredits = 150000,
	convergeLoot = { group = "tierthree", level = 220 },
	bigConvergeSize = 5,

	keeperTitles = {
		memory = "Keeper of the Memory Echo",
		shadow = "Keeper of the Shadow Echo",
		sands = "Keeper of the Sands Echo",
		witch = "Keeper of the Witch's Echo",
		pod = "Keeper of the Frozen Echo",
	},

	-- what the Keeper says to those who carry that echo, one line per message
	stories = {
		memory = {
			"Keeper: Ilyra learned to listen here, under trees older than the Republic. This is where she first heard the Force speak back.",
			"Keeper: The stones were a Jedi house once. Everyone who carries this echo hears her voice a little clearer.",
		},
		shadow = {
			"Keeper: Ilyra came to Exar Kun's temple unafraid, and left afraid. She learned that light is not a place, it is a choice made in the dark.",
			"Keeper: Whoever carries this echo has stood where she stood and stepped back. That is worth remembering.",
		},
		sands = {
			"Keeper: Two suns watched her pod burn. She dug through the sand with bare hands to save what she could.",
			"Keeper: The echo is what she saved: the stubbornness to keep digging.",
		},
		witch = {
			"Keeper: The witches took her in when the ship went down, and judged her by what she did, not by what she was.",
			"Keeper: The echo carries their lesson: the strength you need is the strength you share.",
		},
		pod = {
			"Keeper: Her last ship went cold on this rock. She waited in the frozen dark and did not give up the light she carried.",
			"Keeper: Carry this echo and you carry that patience.",
		},
	},
}

registerScreenPlay("EchoesWorld", true)

-----------------------------------------------------------------------------------------------
-- storage
-----------------------------------------------------------------------------------------------
function EchoesWorld:key(name)
	return self.keyPrefix .. name
end

function EchoesWorld:getNumber(name)
	return tonumber(getQuestStatus(self:key(name))) or 0
end

function EchoesWorld:setNumber(name, value)
	if (value == nil or value == 0) then
		removeQuestStatus(self:key(name))
	else
		setQuestStatus(self:key(name), tostring(value))
	end
end

function EchoesWorld:isActive()
	return Echoes ~= nil and Echoes:isEnabled() and isCustomContentEnabled("EchoesWorldChanges")
end

-- Per-player timestamps (persist with the character)
function EchoesWorld:getTime(pPlayer, name)
	return tonumber(readScreenPlayData(pPlayer, "EchoesWorld", name)) or 0
end

function EchoesWorld:setTime(pPlayer, name, value)
	writeScreenPlayData(pPlayer, "EchoesWorld", name, tostring(value))
end

-----------------------------------------------------------------------------------------------
-- sites
-----------------------------------------------------------------------------------------------
-- Stands an NPC still (no wandering, not attackable)
function EchoesWorld:holdStill(pNpc)
	AiAgent(pNpc):addObjectFlag(AI_STATIC)

	if (CreatureObject(pNpc):getPvpStatusBitmask() == 0) then
		CreatureObject(pNpc):clearOptionBit(AIENABLED)
	end
end

function EchoesWorld:findShard(key)
	for _, shard in ipairs(EchoesConfig.shards) do
		if (shard.key == key) then
			return shard
		end
	end

	return nil
end

function EchoesWorld:finders(key)
	return self:getNumber("found:" .. key)
end

function EchoesWorld:stageFor(finders)
	local stage = 0

	for i, needed in ipairs(self.stageFinders) do
		if (finders >= needed) then
			stage = i
		end
	end

	return stage
end

function EchoesWorld:start()
	if (not self:isActive()) then
		return
	end

	for _, shard in ipairs(EchoesConfig.shards) do
		self:applyStage(shard, self:stageFor(self:finders(shard.key)))
	end

	self:spawnWarden()
end

-- Brings a site up to `stage`. Safe to call again: each piece is only made once per run (tracked in shared memory).
function EchoesWorld:applyStage(shard, stage)
	if (stage >= 1 and readData(self:key("keeper:" .. shard.key)) == 0) then
		self:spawnKeeper(shard)
	end

	if (stage >= 2 and readData(self:key("camp:" .. shard.key)) == 0) then
		self:spawnCamp(shard)
	end

	if (stage >= 3 and readData(self:key("pilgrim2:" .. shard.key)) == 0) then
		self:spawnPilgrim(shard, 2)
	end
end

-- A spot a few metres from the site, or the site itself when the ground won't take it
function EchoesWorld:nearSite(shard, slot)
	local point = getSpawnPoint(shard.planet, shard.x, shard.y, self.keeperOffsetMin + slot, self.keeperOffsetMax + slot)

	if (point ~= nil) then
		return point[1], point[2], point[3]
	end

	return shard.x, 0, shard.y
end

function EchoesWorld:spawnKeeper(shard)
	if (not isZoneEnabled(shard.planet)) then
		return
	end

	writeData(self:key("keeper:" .. shard.key), 1)

	local x, z, y = self:nearSite(shard, 0)
	local pNpc = spawnMobile(shard.planet, "echoes_world_keeper", 0, x, z, y, getRandomNumber(0, 359), 0)

	if (pNpc == nil) then
		printf("EchoesWorld: could not spawn the %s Keeper\n", shard.key)
		writeData(self:key("keeper:" .. shard.key), 0)
		return
	end

	SceneObject(pNpc):setCustomObjectName(self.keeperTitles[shard.key] or "Echo Keeper")
	self:holdStill(pNpc)
	CreatureObject(pNpc):setOptionsBitmask(264)
	writeStringData(self:key("npc:" .. SceneObject(pNpc):getObjectID()), shard.key)
	createObserver(OBJECTRADIALUSED, "EchoesWorld", "keeperUsed", pNpc)
end

function EchoesWorld:spawnCamp(shard)
	if (not isZoneEnabled(shard.planet)) then
		return
	end

	writeData(self:key("camp:" .. shard.key), 1)

	local x, z, y = self:nearSite(shard, 2)

	for _, piece in ipairs(Echoes.campfirePieces) do
		spawnSceneObject(shard.planet, piece[1], x + piece[2], z, y + piece[3], 0, math.rad(piece[4]))
	end

	self:spawnPilgrim(shard, 1)
end

function EchoesWorld:spawnPilgrim(shard, number)
	writeData(self:key("pilgrim" .. number .. ":" .. shard.key), 1)

	local x, z, y = self:nearSite(shard, 3 + number)
	local pNpc = spawnMobile(shard.planet, "echoes_world_pilgrim", 0, x, z, y, getRandomNumber(0, 359), 0)

	if (pNpc ~= nil) then
		self:holdStill(pNpc)
	else
		writeData(self:key("pilgrim" .. number .. ":" .. shard.key), 0)
	end
end

-- Called after a player gets a shard for the first time
function EchoesWorld:shardFound(shard)
	if (not self:isActive()) then
		return
	end

	local before = self:finders(shard.key)
	local after = before + 1

	self:setNumber("found:" .. shard.key, after)

	local oldStage, newStage = self:stageFor(before), self:stageFor(after)

	self:applyStage(shard, newStage)

	if (newStage > oldStage) then
		local lines = {
			"A figure has come to tend the place where the echo of the %s was found.",
			"A camp fire burns where the echo of the %s was found, and pilgrims gather.",
			"The place where the echo of the %s was found has become a shrine.",
		}

		broadcastToGalaxy(nil, "\\#99ccff " .. string.format(lines[newStage], shard.key))
	end
end

-- Wraps Echoes:grantShard so a first-time recovery is counted.
local stockGrantShard = Echoes.grantShard

function Echoes:grantShard(pPlayer, shard, shareWithGroup)
	local isNew = pPlayer ~= nil and not self:hasState(pPlayer, shard.bit)

	stockGrantShard(self, pPlayer, shard, shareWithGroup)

	if (isNew and self:hasState(pPlayer, shard.bit)) then
		EchoesWorld:shardFound(shard)
	end
end

-----------------------------------------------------------------------------------------------
-- the Keeper's menu
-----------------------------------------------------------------------------------------------
function EchoesWorld:keeperUsed(pNpc, pPlayer)
	if (pNpc == nil or pPlayer == nil or not SceneObject(pPlayer):isPlayerCreature()) then
		return 0
	end

	local shardKey = readStringData(self:key("npc:" .. SceneObject(pNpc):getObjectID()))

	if (shardKey == nil or shardKey == "") then
		return 0
	end

	local finders = self:finders(shardKey)
	local stage = self:stageFor(finders)
	local next = self.stageFinders[stage + 1]

	local sui = SuiListBox.new("EchoesWorld", "keeperChosen")
	sui.setTitle(self.keeperTitles[shardKey] or "Echo Keeper")
	sui.setPrompt(finders .. " seeker" .. (finders == 1 and " has" or "s have") .. " found this echo."
		.. (next ~= nil and (" The place will change when " .. next .. " have.") or " The place has grown as much as it will."))
	sui.add("Rest by the fire", "")
	sui.add("Hear what the echo remembers", "")
	writeStringData(SceneObject(pPlayer):getObjectID() .. ":echoesWorldSite", shardKey)
	sui.sendTo(pPlayer)

	return 0
end

function EchoesWorld:keeperChosen(pPlayer, pSui, eventIndex, args)
	if (pPlayer == nil or eventIndex == 1) then
		return
	end

	local shardKey = readStringData(SceneObject(pPlayer):getObjectID() .. ":echoesWorldSite")
	local choice = tonumber(args)

	if (shardKey == nil or shardKey == "" or choice == nil) then
		return
	end

	if (choice == 0) then
		self:rest(pPlayer)
	elseif (choice == 1) then
		self:tellStory(pPlayer, shardKey)
	end
end

function EchoesWorld:rest(pPlayer)
	local now = getTimestamp()
	local left = self:getTime(pPlayer, "rest") + self.restSeconds - now

	if (left > 0) then
		CreatureObject(pPlayer):sendSystemMessage("You rested not long ago. Try again in " .. math.ceil(left / 60) .. " minutes.")
		return
	end

	if (CreatureObject(pPlayer):isInCombat()) then
		CreatureObject(pPlayer):sendSystemMessage("You can't rest in the middle of a fight.")
		return
	end

	self:setTime(pPlayer, "rest", now)

	for pool = 0, 8, 3 do
		local max = CreatureObject(pPlayer):getMaxHAM(pool)
		local missing = max - CreatureObject(pPlayer):getHAM(pool)

		if (missing > 0) then
			CreatureObject(pPlayer):healDamage(missing, pool)
		end

		CreatureObject(pPlayer):setWounds(pool, 0)
		CreatureObject(pPlayer):setWounds(pool + 1, 0)
		CreatureObject(pPlayer):setWounds(pool + 2, 0)
	end

	CreatureObject(pPlayer):setShockWounds(0)
	CreatureObject(pPlayer):sendSystemMessage("The fire is warm. You feel rested and whole.")
end

function EchoesWorld:tellStory(pPlayer, shardKey)
	local shard = self:findShard(shardKey)

	if (shard == nil or self:stageFor(self:finders(shardKey)) < 2) then
		CreatureObject(pPlayer):sendSystemMessage("The Keeper shakes their head. The place isn't ready to tell its story yet.")
		return
	end

	if (not Echoes:hasState(pPlayer, shard.bit)) then
		CreatureObject(pPlayer):sendSystemMessage("The Keeper only tells this echo's story to someone who carries it.")
		return
	end

	for _, line in ipairs(self.stories[shardKey] or {}) do
		CreatureObject(pPlayer):sendSystemMessage(line)
	end
end

-----------------------------------------------------------------------------------------------
-- the Convergence
-----------------------------------------------------------------------------------------------
function EchoesWorld:spawnWarden()
	local pNpc = Echoes:spawnStaticNpc({ planet = EchoesConfig.archivist.planet, x = EchoesConfig.archivist.x + 6, y = EchoesConfig.archivist.y + 2,
		heading = EchoesConfig.archivist.heading }, "echoes_world_convergence")

	if (pNpc == nil) then
		printf("EchoesWorld: could not spawn the Warden of the Convergence\n")
		return
	end

	self:holdStill(pNpc)
	CreatureObject(pNpc):setOptionsBitmask(264)
	createObserver(OBJECTRADIALUSED, "EchoesWorld", "wardenUsed", pNpc)
end

-- The shard bits a player carries, as a list of keys
function EchoesWorld:echoesOf(pPlayer)
	local keys = {}

	if (not Echoes:hasState(pPlayer, Echoes.STARTED)) then
		return keys
	end

	for _, shard in ipairs(EchoesConfig.shards) do
		if (Echoes:hasState(pPlayer, shard.bit)) then
			keys[#keys + 1] = shard.key
		end
	end

	return keys
end

function EchoesWorld:wardenUsed(pNpc, pPlayer)
	if (pPlayer == nil or not SceneObject(pPlayer):isPlayerCreature()) then
		return 0
	end

	local sui = SuiListBox.new("EchoesWorld", "wardenChosen")
	sui.setTitle("Warden of the Convergence")
	sui.setPrompt("Seekers who each carry a different echo can sing them together. Gather at least " .. self.minParticipants
		.. " seekers here, each with an echo of their own, and have each of them join within two minutes. " .. self:getNumber("converged")
		.. " Convergences have been sung so far.")
	sui.add("Join the Convergence", "")
	sui.sendTo(pPlayer)

	return 0
end

function EchoesWorld:wardenChosen(pPlayer, pSui, eventIndex, args)
	if (pPlayer == nil or eventIndex == 1 or tonumber(args) ~= 0) then
		return
	end

	self:join(pPlayer)
end

function EchoesWorld:join(pPlayer)
	local now = getTimestamp()
	local left = self:getTime(pPlayer, "converge") + self.convergeCooldownSeconds - now

	if (left > 0) then
		CreatureObject(pPlayer):sendSystemMessage("You sang in a Convergence recently. Try again in " .. math.ceil(left / 3600) .. " hours.")
		return
	end

	if (#self:echoesOf(pPlayer) == 0) then
		CreatureObject(pPlayer):sendSystemMessage("You carry no echo to sing with.")
		return
	end

	writeData(SceneObject(pPlayer):getObjectID() .. ":echoesWorldJoined", now)
	CreatureObject(pPlayer):sendSystemMessage("You join the Convergence. The echoes sing in " .. self.gatherSeconds .. " seconds; any seeker who joins before then is part of it.")

	-- Everyone who joins in the window is counted, so the song is sung a little after the joining
	createEvent(self.gatherSeconds * 1000, "EchoesWorld", "evaluate", pPlayer, "")
end

function EchoesWorld:evaluate(pPlayer)
	if (pPlayer == nil) then
		return
	end

	self:tryConverge(pPlayer, getTimestamp())
end

-- Gives each seeker an echo of their own: returns a list of seekers in an order such that seeker i has echo i, or nil
function EchoesWorld:match(seekers)
	local assigned, used = {}, {}

	local function place(i)
		if (i > #seekers) then
			return true
		end

		for _, key in ipairs(seekers[i].echoes) do
			if (not used[key]) then
				used[key] = true
				assigned[i] = key

				if (place(i + 1)) then
					return true
				end

				used[key] = nil
			end
		end

		return false
	end

	if (place(1)) then
		return assigned
	end

	return nil
end

function EchoesWorld:tryConverge(pPlayer, now)
	local seekers = {}

	for _, pOther in ipairs(SceneObject(pPlayer):getPlayersInRange(self.joinRange)) do
		local joined = readData(SceneObject(pOther):getObjectID() .. ":echoesWorldJoined")

		if (joined > 0 and now - joined <= self.joinSeconds and self:getTime(pOther, "converge") + self.convergeCooldownSeconds <= now) then
			seekers[#seekers + 1] = { player = pOther, echoes = self:echoesOf(pOther) }
		end
	end

	-- the joiner counts even if range lists skip them
	local found = false

	for _, seeker in ipairs(seekers) do
		if (seeker.player == pPlayer) then
			found = true
		end
	end

	local ownJoin = readData(SceneObject(pPlayer):getObjectID() .. ":echoesWorldJoined")

	if (not found and ownJoin > 0 and now - ownJoin <= self.joinSeconds and self:getTime(pPlayer, "converge") + self.convergeCooldownSeconds <= now) then
		seekers[#seekers + 1] = { player = pPlayer, echoes = self:echoesOf(pPlayer) }
	end

	-- fewest echoes first makes the matching quicker and fairer
	table.sort(seekers, function(a, b) return #a.echoes < #b.echoes end)

	if (#seekers < self.minParticipants) then
		-- (a seeker already sung with has no pending join left, so only a real attempt gets this message)
		if (readData(SceneObject(pPlayer):getObjectID() .. ":echoesWorldJoined") > 0) then
			CreatureObject(pPlayer):sendSystemMessage("Only " .. #seekers .. " of " .. self.minParticipants .. " seekers were gathered. The echoes fall quiet.")
		end

		return
	end

	-- the biggest group that can each hold a different echo: try everyone, then drop the one with the fewest options
	while (#seekers >= self.minParticipants) do
		local matched = self:match(seekers)

		if (matched ~= nil) then
			self:converge(seekers)
			return
		end

		table.remove(seekers, 1)
	end

	if (readData(SceneObject(pPlayer):getObjectID() .. ":echoesWorldJoined") > 0) then
		CreatureObject(pPlayer):sendSystemMessage("The echoes in this group are too alike. Each seeker needs an echo the others don't use.")
	end
end

function EchoesWorld:converge(seekers)
	local now = getTimestamp()
	local names = {}

	for _, seeker in ipairs(seekers) do
		-- close the window first so a second joiner can't trigger the same group again
		writeData(SceneObject(seeker.player):getObjectID() .. ":echoesWorldJoined", 0)
		self:setTime(seeker.player, "converge", now)
		names[#names + 1] = CreatureObject(seeker.player):getFirstName()
	end

	local rolls = #seekers >= self.bigConvergeSize and 2 or 1

	for _, seeker in ipairs(seekers) do
		self:reward(seeker.player, rolls)
	end

	self:setNumber("converged", self:getNumber("converged") + 1)

	broadcastToGalaxy(nil, "\\#99ccff The echoes sing together at Dantooine: " .. table.concat(names, ", ") .. " brought their echoes to the Convergence.")
end

function EchoesWorld:reward(pPlayer, rolls)
	CreatureObject(pPlayer):addCashCredits(self.convergeCredits, true)

	local pInventory = SceneObject(pPlayer):getSlottedObject("inventory")
	local got = 0

	if (pInventory ~= nil) then
		for _ = 1, rolls do
			if (not SceneObject(pInventory):isContainerFullRecursive()) then
				createLoot(pInventory, self.convergeLoot.group, self.convergeLoot.level, false)
				got = got + 1
			end
		end
	end

	CreatureObject(pPlayer):playEffect(Echoes.foundEffect, "")
	CreatureObject(pPlayer):sendSystemMessage("The echoes sing together. You receive " .. self.convergeCredits .. " credits and " .. got .. " bonus item" .. (got == 1 and "" or "s") .. ".")
end
