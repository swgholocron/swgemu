-- The hunt: Attune pull, shard sites and their encounters.

-- Ilyra's memories, told in story order: chapter 1 when the holocron is handed over, then one chapter
-- per shard found, whichever shard it is. Each chapter names its own places, so the order of the hunt
-- never scrambles the story. The Journal (Progress window / Restored Holocron) replays everything heard.
Echoes.chapters = {
	{
		"If you can hear me, the Force has chosen you to find what I hid.",
		"My name is Ilyra Venn. I was a Jedi. Follow the pull. It will not lie to you.",
	},
	{
		"I trained as a Padawan in the old Jedi ruins on Yavin 4, under trees older than the Republic.",
		"Years later I went out across the galaxy to find children with the Force in them. I wrote every name into this holocron.",
	},
	{
		"I was at the enclave on Dantooine the night the clones turned. I felt the Temple die.",
		"I took the holocron and ran to the darkest place I knew, the Temple of Exar Kun. No one looks for a Jedi in a Sith temple. Something there looked anyway.",
	},
	{
		"My pod came down burning in the dunes of Tatooine. That is where I broke the holocron apart.",
		"I buried the first shards in the sand, and sent the core home to Dantooine, to an old archivist I trusted to wait.",
	},
	{
		"An Inquisitor followed me to Dathomir. The Nightsisters killed him for me.",
		"Then they wanted what I carried. I left them a shard, and kept my life.",
	},
	{
		"My last ship came to rest among the rocks of Lok. There I gave the final shard to my Padawan, Oren Kaal.",
		"He was afraid. I don't blame him. Find him. Forgive him, if he cannot forgive himself.",
	},
}

EchoCoreMenuComponent = { }

function EchoCoreMenuComponent:fillObjectMenuResponse(pSceneObject, pMenuResponse, pPlayer)
	local response = LuaObjectMenuResponse(pMenuResponse)
	response:addRadialMenuItem(20, 3, "Attune")
	response:addRadialMenuItem(21, 3, "Listen")
	response:addRadialMenuItem(22, 3, "Progress")
end

function EchoCoreMenuComponent:handleObjectMenuSelect(pSceneObject, pPlayer, selectedID)
	if ((selectedID ~= 20 and selectedID ~= 21 and selectedID ~= 22) or pPlayer == nil) then
		return 0
	end

	if (not SceneObject(pSceneObject):isASubChildOf(pPlayer)) then
		CreatureObject(pPlayer):sendSystemMessage("You must be carrying the holocron to use it.")
		return 0
	end

	if (selectedID == 22) then
		Echoes:showProgress(pPlayer)
	elseif (selectedID == 21) then
		Echoes:listen(pPlayer)
	else
		Echoes:attune(pPlayer)
	end

	return 0
end

EchoRestoredMenuComponent = { }

function EchoRestoredMenuComponent:fillObjectMenuResponse(pSceneObject, pMenuResponse, pPlayer)
	local response = LuaObjectMenuResponse(pMenuResponse)
	response:addRadialMenuItem(20, 3, "Listen")
	response:addRadialMenuItem(21, 3, "Journal")
end

function EchoRestoredMenuComponent:handleObjectMenuSelect(pSceneObject, pPlayer, selectedID)
	if (pPlayer == nil) then
		return 0
	end

	if (selectedID == 21) then
		Echoes:showJournal(pPlayer, false)
	elseif (selectedID == 20) then
		local lines = Echoes.chapters[getRandomNumber(1, #Echoes.chapters)]
		Echoes:echoMessage(pPlayer, "Ilyra Venn: " .. lines[getRandomNumber(1, #lines)])
	end

	return 0
end

---------------------------------------------------------------------------
-- Attune
---------------------------------------------------------------------------
function Echoes:getShardByKey(key)
	for i = 1, #EchoesConfig.shards, 1 do
		if (EchoesConfig.shards[i].key == key) then
			return EchoesConfig.shards[i]
		end
	end

	return nil
end

-- Nearest unfound shard on this planet, otherwise the first unfound shard anywhere.
function Echoes:getNextShard(pPlayer)
	local zoneName = SceneObject(pPlayer):getZoneName()
	local best = nil
	local bestDist = nil
	local elsewhere = nil

	for i = 1, #EchoesConfig.shards, 1 do
		local shard = EchoesConfig.shards[i]

		if (not self:hasState(pPlayer, shard.bit)) then
			if (shard.planet == zoneName) then
				local dist = self:getDistance(pPlayer, shard.x, shard.y)

				if (bestDist == nil or dist < bestDist) then
					best = shard
					bestDist = dist
				end
			elseif (elsewhere == nil) then
				elsewhere = shard
			end
		end
	end

	return best or elsewhere
end

function Echoes:attune(pPlayer)
	local player = CreatureObject(pPlayer)

	if (not self:isEnabled()) then
		player:sendSystemMessage("The holocron is silent.")
		return
	end

	if (self:hasState(pPlayer, self.COMPLETE)) then
		self:echoMessage(pPlayer, "The holocron is whole. It hums softly, at peace.")
		return
	end

	if (not self:hasState(pPlayer, self.STARTED)) then
		player:sendSystemMessage("The holocron does not answer you.")
		return
	end

	local playerID = SceneObject(pPlayer):getObjectID()
	local fineSearch = EchoesTrials:isPerceptionActive(pPlayer) or readStringData(playerID .. ":Echoes:dig") ~= ""
	local cooldown = EchoesConfig.attuneCooldown

	if (fineSearch) then
		cooldown = 3
	end

	local now = getTimestamp()
	local last = readData(playerID .. ":Echoes:attuneTime")

	if (last ~= 0 and now - last < cooldown) then
		player:sendSystemMessage("The holocron is still settling. Wait a moment before attuning again.")
		return
	end

	writeData(playerID .. ":Echoes:attuneTime", now)

	if (EchoesTrials:isPerceptionActive(pPlayer)) then
		EchoesTrials:attunePerception(pPlayer)
		return
	end

	if (self:hasAllShards(pPlayer)) then
		self:pullToward(pPlayer, EchoesConfig.hermit.planet, EchoesConfig.hermit.x, EchoesConfig.hermit.y, "The last echo is held by a living hand.", 30)
		return
	end

	local shard = self:getNextShard(pPlayer)

	if (shard == nil) then
		return
	end

	if (readStringData(playerID .. ":Echoes:dig") ~= "") then
		self:attuneDig(pPlayer, shard)
		return
	end

	if (shard.planet ~= SceneObject(pPlayer):getZoneName()) then
		self:pullOffworld(pPlayer, shard.planet)
		return
	end

	local dist = self:getDistance(pPlayer, shard.x, shard.y)

	if (dist > shard.radius) then
		self:pullToward(pPlayer, shard.planet, shard.x, shard.y, nil, shard.radius)
		return
	end

	self:wakeSite(pPlayer, shard)
end

-- "Progress": a checklist window. Unfound shards stay "?" so it gives nothing away.
Echoes.shardNames = {
	memory = "Shard of Memory",
	shadow = "Shard of Shadow",
	sands = "Shard of the Sands",
	witch = "Shard of the Witch",
	pod = "Shard of the Frozen Pod",
}

-- Shown in the Progress window once a shard is found.
Echoes.shardPlaces = {
	memory = "Jedi Ruins",
	shadow = "Temple of Exar Kun",
	sands = "Ilyra's crashed lifepod",
	witch = "crashed transport",
	pod = "Ilyra's last ship",
}

Echoes.planetNames = {
	dantooine = "Dantooine",
	dathomir = "Dathomir",
	lok = "Lok",
	tatooine = "Tatooine",
	yavin4 = "Yavin 4",
}

function Echoes:showProgress(pPlayer)
	if (not self:hasState(pPlayer, self.STARTED)) then
		CreatureObject(pPlayer):sendSystemMessage("The holocron is silent.")
		return
	end

	local done = " \\#00FF00[X]\\#. "
	local open = " \\#999999[ ]\\#. "
	local lines = {}

	local function mark(isDone)
		return isDone and done or open
	end

	table.insert(lines, " \\#pcontrast1 Echoes felt: \\#pcontrast2 " .. self:getEchoCount(pPlayer) .. " of " .. self.TOTAL_ECHOES)
	table.insert(lines, "")
	table.insert(lines, done .. "The Core (Dantooine)")

	for _, shard in ipairs(EchoesConfig.shards) do
		if (self:hasState(pPlayer, shard.bit)) then
			table.insert(lines, done .. self.shardNames[shard.key] .. " (" .. self.shardPlaces[shard.key] .. ", " .. (self.planetNames[shard.planet] or shard.planet) .. ")")
		else
			table.insert(lines, open .. "? ? ?")
		end
	end

	table.insert(lines, "")

	if (not self:hasAllShards(pPlayer)) then
		table.insert(lines, open .. "The last shard: ? ? ?")
	elseif (not self:hasState(pPlayer, self.HERMIT_MET)) then
		table.insert(lines, open .. "The last shard: held by a living hand")
	else
		table.insert(lines, mark(self:hasState(pPlayer, self.COMPLETE)) .. "The last shard: held by Oren Kaal")
		table.insert(lines, "")
		table.insert(lines, mark(self:hasState(pPlayer, self.TRIAL_RESTRAINT)) .. "Trial of Restraint")
		table.insert(lines, mark(self:hasState(pPlayer, self.TRIAL_COMPASSION)) .. "Trial of Compassion")
		table.insert(lines, mark(self:hasState(pPlayer, self.TRIAL_PERCEPTION)) .. "Trial of Perception")
	end

	if (self:hasState(pPlayer, self.COMPLETE)) then
		table.insert(lines, "")
		table.insert(lines, " The holocron is whole.")
	end

	local sui = SuiMessageBox.new("Echoes", "progressClosed")
	sui.setTitle("Shattered Holocron")
	sui.setPrompt(table.concat(lines, "\n"))
	sui.setOkButtonText("Close")
	sui.setCancelButtonText("Journal")
	sui.sendTo(pPlayer)
end

-- Cancel is relabelled "Journal".
function Echoes:progressClosed(pPlayer, pSui, eventIndex, args)
	if (pPlayer ~= nil and eventIndex == 1) then
		self:showJournal(pPlayer, true)
	end
end

function Echoes:playChapter(pPlayer, chapter)
	local lines = self.chapters[chapter]

	if (lines == nil) then
		return
	end

	for i = 1, #lines, 1 do
		self:echoMessage(pPlayer, "Ilyra Venn: " .. lines[i])
	end
end

-- Chapters heard so far follow from progress alone: the holocron plus one per shard found.
function Echoes:getChaptersHeard(pPlayer)
	if (not self:hasState(pPlayer, self.STARTED)) then
		return 0
	end

	return math.min(1 + self:getShardCount(pPlayer), #self.chapters)
end

-- Everything Ilyra has said so far, in story order. fromProgress adds a "Back" button.
function Echoes:showJournal(pPlayer, fromProgress)
	local heard = self:getChaptersHeard(pPlayer)

	if (heard == 0) then
		CreatureObject(pPlayer):sendSystemMessage("The holocron is silent.")
		return
	end

	local text = {}

	for i = 1, heard, 1 do
		table.insert(text, " \\#pcontrast1 " .. i .. ". \\#.")

		for _, line in ipairs(self.chapters[i]) do
			table.insert(text, " " .. line)
		end

		table.insert(text, "")
	end

	if (self:hasState(pPlayer, self.COMPLETE)) then
		table.insert(text, " \\#pcontrast1 The seventh shard \\#.")

		for _, line in ipairs(EchoesTrials.revealLines) do
			table.insert(text, " " .. (line == "" and (CreatureObject(pPlayer):getFirstName() .. ".") or line))
		end
	elseif (heard < #self.chapters) then
		table.insert(text, " \\#999999(More echoes are still out there.)\\#.")
	else
		table.insert(text, " \\#999999(One voice is still missing.)\\#.")
	end

	local sui = SuiMessageBox.new("Echoes", "journalClosed")
	sui.setTitle("Ilyra's Journal")
	sui.setPrompt(table.concat(text, "\n"))
	sui.setOkButtonText("Close")

	if (fromProgress) then
		sui.setCancelButtonText("Back")
	else
		sui.hideCancelButton()
	end

	sui.sendTo(pPlayer)
end

function Echoes:journalClosed(pPlayer, pSui, eventIndex, args)
	if (pPlayer ~= nil and eventIndex == 1) then
		self:showProgress(pPlayer)
	end
end

-- "Listen": Ilyra gives a vague clue about wherever the holocron wants to go next.
function Echoes:listen(pPlayer)
	if (not self:isEnabled() or not self:hasState(pPlayer, self.STARTED)) then
		CreatureObject(pPlayer):sendSystemMessage("The holocron is silent.")
		return
	end

	if (self:hasState(pPlayer, self.COMPLETE)) then
		self:echoMessage(pPlayer, "Ilyra Venn: Thank you. Rest now. So will I.")
		return
	end

	local key, planet

	if (self:hasAllShards(pPlayer)) then
		key = "hermit"
		planet = EchoesConfig.hermit.planet
	else
		local shard = self:getNextShard(pPlayer)

		if (shard ~= nil) then
			key = shard.key
			planet = shard.planet
		end
	end

	local lines = EchoesConfig.clues[key]

	if (lines == nil) then
		return
	end

	-- Every Listen about the same target reveals one more line.
	local heard = (tonumber(readScreenPlayData(pPlayer, "Echoes", "listen_" .. key)) or 0) + 1

	if (heard > #lines) then
		heard = #lines
	end

	writeScreenPlayData(pPlayer, "Echoes", "listen_" .. key, tostring(heard))

	self:echoMessage(pPlayer, "Ilyra Venn: " .. lines[1])

	for i = 2, heard, 1 do
		self:echoMessage(pPlayer, lines[i])
	end

	self:echoMessage(pPlayer, "You feel drawn to visit " .. (self.planetNames[planet] or planet) .. "!")

	if (heard < #lines) then
		CreatureObject(pPlayer):sendSystemMessage("(Her voice is faint. Listen again and it may grow clearer.)")
	end
end

function Echoes:pullOffworld(pPlayer, planet)
	local hint = EchoesConfig.planetHints[planet] or "toward another world"

	self:echoMessage(pPlayer, "The pull reaches beyond this world... " .. hint .. ".")
end

function Echoes:pullToward(pPlayer, planet, x, y, prefix, arriveRadius)
	if (planet ~= SceneObject(pPlayer):getZoneName()) then
		if (prefix ~= nil) then
			self:echoMessage(pPlayer, prefix)
		end

		self:pullOffworld(pPlayer, planet)
		return
	end

	local dist = self:getDistance(pPlayer, x, y)
	local dir = self:getDirection(pPlayer, x, y)
	local msg

	local km = math.floor(dist / 1000 + 0.5)

	if (dist > 3000) then
		msg = "A faint whisper reaches you, far to the " .. dir .. " (roughly " .. km .. " km)."
	elseif (dist > 1000) then
		msg = "The pull is steady, to the " .. dir .. " (roughly " .. km .. " km)."
	elseif (dist > 300) then
		msg = "The holocron grows warm in your hands. The pull comes from the " .. dir .. "."
	elseif (dist > arriveRadius) then
		msg = "The holocron burns. It is very close, to the " .. dir .. "."
	else
		msg = "The holocron burns. You are here."
	end

	if (prefix ~= nil) then
		msg = prefix .. " " .. msg
	end

	self:echoMessage(pPlayer, msg)
end

---------------------------------------------------------------------------
-- Shard sites
---------------------------------------------------------------------------
function Echoes:isEncounterActive(pPlayer)
	return readData(SceneObject(pPlayer):getObjectID() .. ":Echoes:encActive") == 1
end

function Echoes:wakeSite(pPlayer, shard)
	if (self:isEncounterActive(pPlayer)) then
		self:echoMessage(pPlayer, "The echo is already stirring. Deal with what guards it.")
		return
	end

	if (shard.type == "find") then
		self:grantShard(pPlayer, shard, true)
	elseif (shard.type == "dig") then
		self:startDig(pPlayer, shard)
	elseif (shard.type == "darkecho") then
		self:startGuardian(pPlayer, shard, "echoes_dark_echo", {}, "You carry her light. I remember putting it out.")
	elseif (shard.type == "witch") then
		self:startGuardian(pPlayer, shard, "echoes_ns_keeper", { "echoes_ns_guard", "echoes_ns_guard" }, "That stone belongs to the Mothers now, outsider.")
	elseif (shard.type == "ambush") then
		self:startAmbush(pPlayer, shard)
	end
end

-- Shard found: progress, memory and (for fights) everyone in the group nearby who still needs it.
function Echoes:grantShard(pPlayer, shard, shareWithGroup)
	if (not self:hasState(pPlayer, shard.bit)) then
		self:setState(pPlayer, shard.bit)
		CreatureObject(pPlayer):playEffect(self.foundEffect, "")
		self:echoMessage(pPlayer, "A shard leaps into the holocron and locks into place. (" .. self:getEchoCount(pPlayer) .. " of " .. self.TOTAL_ECHOES .. " echoes)")

		-- Chapter 1 came with the holocron, so the Nth shard found plays chapter N + 1.
		self:playChapter(pPlayer, self:getShardCount(pPlayer) + 1)

		if (self:hasAllShards(pPlayer)) then
			self:echoMessage(pPlayer, "Six echoes sing together. One voice is missing, and the holocron turns toward Dantooine.")
		end

		self:awardStepBadge(pPlayer, shard.key)
		self:refreshMysteryWaypoints(pPlayer, true)
	end

	if (not shareWithGroup or not CreatureObject(pPlayer):isGrouped()) then
		return
	end

	local playerID = SceneObject(pPlayer):getObjectID()
	local size = CreatureObject(pPlayer):getGroupSize()

	for i = 0, size - 1, 1 do
		local pMember = CreatureObject(pPlayer):getGroupMember(i)

		if (pMember ~= nil and SceneObject(pMember):isPlayerCreature() and SceneObject(pMember):getObjectID() ~= playerID
			and self:hasState(pMember, self.STARTED) and not self:hasState(pMember, shard.bit)
			and SceneObject(pMember):isInRangeWithObject(pPlayer, 128)) then
			self:grantShard(pMember, shard, false)
		end
	end
end

-- Encounter bookkeeping (memory only; a restart simply clears it)
function Echoes:beginEncounter(pPlayer, shard)
	local playerID = SceneObject(pPlayer):getObjectID()
	local token = getTimestamp()

	writeData(playerID .. ":Echoes:encActive", 1)
	writeData(playerID .. ":Echoes:encToken", token)
	writeStringData(playerID .. ":Echoes:encShard", shard.key)
	writeStringData(playerID .. ":Echoes:encMobs", "")

	createEvent(EchoesConfig.encounterTimeout * 1000, "Echoes", "encounterTimeout", pPlayer, tostring(token))
end

function Echoes:trackMob(pPlayer, pMob, isTarget)
	local playerID = SceneObject(pPlayer):getObjectID()
	local mobID = SceneObject(pMob):getObjectID()
	local mobs = readStringData(playerID .. ":Echoes:encMobs")

	writeStringData(playerID .. ":Echoes:encMobs", mobs .. mobID .. ",")
	writeData(mobID .. ":Echoes:owner", playerID)

	if (isTarget) then
		createObserver(OBJECTDESTRUCTION, "Echoes", "onTargetKilled", pMob)
	end
end

function Echoes:endEncounter(pPlayer, despawnMobs)
	local playerID = SceneObject(pPlayer):getObjectID()
	local mobs = readStringData(playerID .. ":Echoes:encMobs")

	for id in string.gmatch(mobs, "(%d+),") do
		local mobID = tonumber(id)

		if (despawnMobs) then
			self:despawn(mobID)
		end

		deleteData(mobID .. ":Echoes:owner")
	end

	deleteData(playerID .. ":Echoes:encActive")
	deleteData(playerID .. ":Echoes:encToken")
	deleteData(playerID .. ":Echoes:encLeft")
	deleteData(playerID .. ":Echoes:encWave")
	deleteStringData(playerID .. ":Echoes:encShard")
	deleteStringData(playerID .. ":Echoes:encMobs")
end

function Echoes:encounterTimeout(pPlayer, token)
	if (pPlayer == nil) then
		return
	end

	local playerID = SceneObject(pPlayer):getObjectID()

	if (readData(playerID .. ":Echoes:encToken") ~= tonumber(token)) then
		return
	end

	self:endEncounter(pPlayer, true)
	deleteStringData(playerID .. ":Echoes:dig")
	CreatureObject(pPlayer):sendSystemMessage("The echo fades back into silence. Attune again when you are ready.")
end

function Echoes:getEncounterShard(pPlayer)
	return self:getShardByKey(readStringData(SceneObject(pPlayer):getObjectID() .. ":Echoes:encShard"))
end

function Echoes:getOwnerOf(pMob)
	local ownerID = readData(SceneObject(pMob):getObjectID() .. ":Echoes:owner")

	if (ownerID == 0) then
		return nil
	end

	return getCreatureObject(ownerID)
end

-- Dark Echo / Nightsister Relic-Keeper: kill the target, get the shard.
function Echoes:startGuardian(pPlayer, shard, targetTemplate, escorts, taunt)
	local pTarget = self:spawnNear(pPlayer, targetTemplate, 10, 16)

	if (pTarget == nil) then
		return
	end

	self:beginEncounter(pPlayer, shard)
	self:trackMob(pPlayer, pTarget, true)
	spatialChat(pTarget, taunt)
	CreatureObject(pTarget):engageCombat(pPlayer)

	for i = 1, #escorts, 1 do
		local pEscort = self:spawnNear(pPlayer, escorts[i], 10, 18)

		if (pEscort ~= nil) then
			self:trackMob(pPlayer, pEscort, false)
			CreatureObject(pEscort):engageCombat(pPlayer)
		end
	end

	self:echoMessage(pPlayer, "Something answers the holocron's call...")
end

function Echoes:onTargetKilled(pMob, pKiller)
	if (pMob == nil) then
		return 1
	end

	local pPlayer = self:getOwnerOf(pMob)

	if (pPlayer == nil) then
		return 1
	end

	local playerID = SceneObject(pPlayer):getObjectID()
	local shard = self:getEncounterShard(pPlayer)

	if (shard == nil) then
		return 1
	end

	if (shard.type == "ambush") then
		local left = readData(playerID .. ":Echoes:encLeft") - 1
		writeData(playerID .. ":Echoes:encLeft", left)

		if (left <= 0) then
			self:nextAmbushWave(pPlayer, shard)
		end

		return 1
	end

	self:endEncounter(pPlayer, true)
	self:grantShard(pPlayer, shard, true)

	return 1
end

-- Lok escape pod: the shard is taken, then three waves of scavengers want it back.
Echoes.ambushWaves = 3
Echoes.ambushWaveSize = 3

function Echoes:startAmbush(pPlayer, shard)
	self:beginEncounter(pPlayer, shard)
	writeData(SceneObject(pPlayer):getObjectID() .. ":Echoes:encWave", 0)
	self:echoMessage(pPlayer, "You pull the shard from the frozen wreck. Boots crunch on the rocks behind you.")
	self:nextAmbushWave(pPlayer, shard)
end

function Echoes:nextAmbushWave(pPlayer, shard)
	local playerID = SceneObject(pPlayer):getObjectID()
	local wave = readData(playerID .. ":Echoes:encWave") + 1

	if (wave > self.ambushWaves) then
		self:endEncounter(pPlayer, true)
		self:grantShard(pPlayer, shard, true)
		return
	end

	writeData(playerID .. ":Echoes:encWave", wave)
	writeData(playerID .. ":Echoes:encLeft", self.ambushWaveSize)

	local shouts = { "That pod's ours!", "Drop the rock and walk away!", "Last chance. Hand it over!" }

	for i = 1, self.ambushWaveSize, 1 do
		local pMob = self:spawnNear(pPlayer, "echoes_pod_scavenger", 18, 26)

		if (pMob ~= nil) then
			self:trackMob(pPlayer, pMob, true)
			CreatureObject(pMob):engageCombat(pPlayer)

			if (i == 1) then
				spatialChat(pMob, shouts[wave])
			end
		else
			writeData(playerID .. ":Echoes:encLeft", readData(playerID .. ":Echoes:encLeft") - 1)
		end
	end
end

-- Tatooine lifepod: the shard is buried; switch Attune to a fine hot/cold search.
function Echoes:startDig(pPlayer, shard)
	local angle = math.rad(getRandomNumber(0, 359))
	local dist = getRandomNumber(EchoesConfig.digMinDistance or 8, EchoesConfig.digMaxDistance or 30)
	local x = shard.x + dist * math.sin(angle)
	local y = shard.y + dist * math.cos(angle)

	writeStringData(SceneObject(pPlayer):getObjectID() .. ":Echoes:dig", math.floor(x) .. "," .. math.floor(y))
	self:echoMessage(pPlayer, "The shard is buried somewhere close. Keep attuning and let the heat guide your hands.")
end

function Echoes:attuneDig(pPlayer, shard)
	local playerID = SceneObject(pPlayer):getObjectID()
	local x, y = string.match(readStringData(playerID .. ":Echoes:dig"), "(-?%d+),(-?%d+)")

	if (self:fineSearch(pPlayer, tonumber(x), tonumber(y), EchoesConfig.digFoundRadius)) then
		deleteStringData(playerID .. ":Echoes:dig")
		self:echoMessage(pPlayer, "You dig into the sand and your fingers close around something cold.")
		self:grantShard(pPlayer, self:getShardByKey("sands"), false)
	end
end

-- Hot/cold guidance for small searches. Returns true when the player is standing on the spot.
-- foundRadius: how close counts as standing on it (default 4 m). The hot/cold bands scale out from it.
function Echoes:fineSearch(pPlayer, x, y, foundRadius)
	if (SceneObject(pPlayer):getParentID() ~= 0) then
		self:echoMessage(pPlayer, "Walls muffle the pull. Step outside.")
		return false
	end

	local found = foundRadius or 4
	local dist = self:getDistance(pPlayer, x, y)
	local dir = self:getDirection(pPlayer, x, y)

	if (dist <= found) then
		return true
	elseif (dist <= found + 6) then
		self:echoMessage(pPlayer, "Burning hot! Just a few steps to the " .. dir .. ".")
	elseif (dist <= found + 21) then
		self:echoMessage(pPlayer, "Warmer. To the " .. dir .. ".")
	elseif (dist <= found + 56) then
		self:echoMessage(pPlayer, "Lukewarm. Somewhere to the " .. dir .. ".")
	else
		self:echoMessage(pPlayer, "Cold. You've wandered too far; it's back to the " .. dir .. ".")
	end

	return false
end
