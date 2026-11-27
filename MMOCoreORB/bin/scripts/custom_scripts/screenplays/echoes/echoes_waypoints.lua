-- "A mysterious location calls to you": a datapad waypoint near (never on) each place the player still
-- has to visit, plus a badge for every step completed. Both are re-checked on login.

-- Badge ids live in the holocron.tre badge table (datatables/badge/badge_map.iff, string/en/badge_n.stf).
-- Until that patch is deployed awardBadge quietly ignores them.
Echoes.badges = {
	memory = 150,
	shadow = 151,
	sands = 152,
	witch = 153,
	pod = 154,
	restored = 155,
}

Echoes.mysteryName = "A mysterious location calls to you"

-- Every place a mystery waypoint can point at: the five shards, then Oren once all shards are in.
function Echoes:getMysteryTargets(pPlayer)
	local targets = {}

	for _, shard in ipairs(EchoesConfig.shards) do
		table.insert(targets, { key = shard.key, planet = shard.planet, x = shard.x, y = shard.y, wanted = not self:hasState(pPlayer, shard.bit) })
	end

	local hermit = EchoesConfig.hermit
	table.insert(targets, { key = "hermit", planet = hermit.planet, x = hermit.x, y = hermit.y, wanted = self:hasAllShards(pPlayer) and not self:hasState(pPlayer, self.HERMIT_MET) })

	return targets
end

-- The fuzzed point is rolled once per player and stored, so a recreated waypoint lands in the same place.
-- Whole numbers keep getWaypointAt (an exact position match) reliable.
function Echoes:getMysteryPoint(pPlayer, target)
	local stored = readScreenPlayData(pPlayer, "Echoes", "wp_" .. target.key)
	local x, y = string.match(stored, "(-?%d+),(-?%d+)")

	if (x ~= nil) then
		return tonumber(x), tonumber(y)
	end

	local radius = EchoesConfig.mysteryRadius or 300
	local angle = math.rad(getRandomNumber(0, 359))
	local dist = getRandomNumber(math.floor(radius / 3), radius)

	x = math.floor(target.x + dist * math.sin(angle) + 0.5)
	y = math.floor(target.y + dist * math.cos(angle) + 0.5)

	writeScreenPlayData(pPlayer, "Echoes", "wp_" .. target.key, x .. "," .. y)

	return x, y
end

function Echoes:addMysteryWaypoint(pPlayer, target)
	local pGhost = CreatureObject(pPlayer):getPlayerObject()

	if (pGhost == nil) then
		return false
	end

	local x, y = self:getMysteryPoint(pPlayer, target)

	if (PlayerObject(pGhost):getWaypointAt(x, y, target.planet) ~= nil) then
		return false
	end

	PlayerObject(pGhost):addWaypoint(target.planet, self.mysteryName, "", x, 0, y, WAYPOINT_PURPLE, true, true, 0)

	return true
end

function Echoes:removeMysteryWaypoint(pPlayer, key)
	local stored = readScreenPlayData(pPlayer, "Echoes", "wp_" .. key)
	local x, y = string.match(stored, "(-?%d+),(-?%d+)")
	local pGhost = CreatureObject(pPlayer):getPlayerObject()

	if (x ~= nil and pGhost ~= nil) then
		local planet = key == "hermit" and EchoesConfig.hermit.planet or (self:getShardByKey(key) or {}).planet

		if (planet ~= nil) then
			local pWaypoint = PlayerObject(pGhost):getWaypointAt(tonumber(x), tonumber(y), planet)

			if (pWaypoint ~= nil) then
				PlayerObject(pGhost):removeWaypoint(SceneObject(pWaypoint):getObjectID(), true)
			end
		end
	end

	deleteScreenPlayData(pPlayer, "Echoes", "wp_" .. key)
end

function Echoes:removeAllMysteryWaypoints(pPlayer)
	for _, target in ipairs(self:getMysteryTargets(pPlayer)) do
		self:removeMysteryWaypoint(pPlayer, target.key)
	end
end

-- Adds any missing waypoint the player still needs and clears ones for places already done.
-- Safe to call any time: it never creates a duplicate.
function Echoes:refreshMysteryWaypoints(pPlayer, announce)
	if (pPlayer == nil or not self:isEnabled() or EchoesConfig.mysteryWaypoints == false) then
		return
	end

	if (not self:hasState(pPlayer, self.STARTED) or self:hasState(pPlayer, self.COMPLETE)) then
		self:removeAllMysteryWaypoints(pPlayer)
		return
	end

	local added = 0

	for _, target in ipairs(self:getMysteryTargets(pPlayer)) do
		if (target.wanted) then
			if (self:addMysteryWaypoint(pPlayer, target)) then
				added = added + 1
			end
		elseif (readScreenPlayData(pPlayer, "Echoes", "wp_" .. target.key) ~= "") then
			self:removeMysteryWaypoint(pPlayer, target.key)
		end
	end

	if (added > 0 and announce) then
		self:echoMessage(pPlayer, "A mysterious location calls to you. (" .. added .. (added == 1 and " waypoint" or " waypoints") .. " added to your datapad)")
	end
end

---------------------------------------------------------------------------
-- Badges
---------------------------------------------------------------------------
function Echoes:awardStepBadge(pPlayer, key)
	local badgeID = self.badges[key]
	local pGhost = CreatureObject(pPlayer):getPlayerObject()

	if (badgeID == nil or pGhost == nil or PlayerObject(pGhost):hasBadge(badgeID)) then
		return
	end

	PlayerObject(pGhost):awardBadge(badgeID)
end

-- Catches up anyone who finished steps before the badges existed.
function Echoes:awardMissedBadges(pPlayer)
	if (not self:isEnabled()) then
		return
	end

	for _, shard in ipairs(EchoesConfig.shards) do
		if (self:hasState(pPlayer, shard.bit)) then
			self:awardStepBadge(pPlayer, shard.key)
		end
	end

	if (self:hasState(pPlayer, self.COMPLETE)) then
		self:awardStepBadge(pPlayer, "restored")
	end
end
