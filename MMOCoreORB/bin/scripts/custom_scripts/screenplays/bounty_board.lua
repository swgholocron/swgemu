-- Bounty Hunt Board, run by the Bounty Officer in the hangar of Hydian Crossroads.
--
-- Five bounties are up at a time, one per tier. Each is a named target standing somewhere on the ground planets, with a
-- time limit; the board gives the area, not the exact spot. Kill one and everyone who hurt it is paid.
--
-- The streak is the point: every bounty a player kills adds one to their streak, and the streak
--   * unlocks the higher tiers (tier 2 needs a streak of 2, tier 3 a streak of 4, and so on up to tier 5 at 8),
--   * raises the payout by 10% per point (up to +100%), and
--   * adds an extra loot roll every four points (up to three).
-- A streak that sits for a day without a kill is gone. A player who isn't unlocked for a tier can still kill that target
-- for its normal loot, but gets no bounty for it.
--
-- State is kept in shared memory (the board runs in more than one Lua state), so a restart posts a fresh board. A
-- player's streak is stored on the player.
--
-- Switch: CustomBountyBoard in conf/config.lua.

BountyBoard = ScreenPlay:new {
	numberOfActs = 1,
	screenplayName = "BountyBoard",

	-- The Bounty Officer stands in the hangar (cell 8) beside the registrar and the Galactic Exchange terminals.
	officer = { cell = 8, x = 47.0, z = 0.8, y = -27.0, heading = 225 },

	checkMilliseconds = 60 * 1000,
	streakExpireSeconds = 24 * 60 * 60,
	-- +10% pay per streak point, at most +100%
	streakPayPercent = 10,
	streakPayMax = 10,
	-- an extra loot roll for every this many streak points, at most maxExtraRolls
	streakPerRoll = 4,
	maxExtraRolls = 3,

	-- Targets stand 50 to 400 m from the centre of their area.
	areaMinRadius = 50,
	areaMaxRadius = 400,

	-- unlock: streak needed. expires: seconds a bounty stays up if nobody kills it. repost: seconds before a killed or
	-- expired slot gets a new bounty. loot: the extra roll a kill pays.
	tiers = {
		[1] = { title = "Street Thug", template = "bounty_target_1", unlock = 0, credits = 15000, expires = 2 * 3600, repost = 300, loot = "tierone", lootLevel = 60, colour = "\\#99ff99" },
		[2] = { title = "Hired Gun", template = "bounty_target_2", unlock = 2, credits = 40000, expires = 2 * 3600, repost = 600, loot = "tiertwo", lootLevel = 110, colour = "\\#66ccff" },
		[3] = { title = "Seasoned Killer", template = "bounty_target_3", unlock = 4, credits = 100000, expires = 3 * 3600, repost = 900, loot = "tierthree", lootLevel = 160, colour = "\\#ffcc33" },
		[4] = { title = "Famous Name", template = "bounty_target_4", unlock = 6, credits = 250000, expires = 3 * 3600, repost = 1200, loot = "tierthree", lootLevel = 220, colour = "\\#ff9933" },
		[5] = { title = "Legend of the Underworld", template = "bounty_target_5", unlock = 8, credits = 600000, expires = 4 * 3600, repost = 1800, loot = "tierdiamond", lootLevel = 280, colour = "\\#ff3333" },
	},

	-- Where targets can be: the centre of an area on a ground planet. minTier keeps the dangerous planets for the
	-- bigger names. A planet that is not loaded on this server is skipped.
	places = {
		{ zone = "tatooine", label = "outside Bestine", x = -1290, y = -3590, minTier = 1 },
		{ zone = "tatooine", label = "outside Anchorhead", x = 40, y = -5350, minTier = 1 },
		{ zone = "tatooine", label = "outside Mos Espa", x = -2902, y = 2130, minTier = 1 },
		{ zone = "tatooine", label = "in the Jundland Wastes", x = -4300, y = -2200, minTier = 3 },
		{ zone = "naboo", label = "outside Theed", x = -4856, y = 4160, minTier = 1 },
		{ zone = "naboo", label = "outside Keren", x = 1441, y = 2771, minTier = 1 },
		{ zone = "naboo", label = "outside Moenia", x = 4800, y = -4900, minTier = 1 },
		{ zone = "corellia", label = "outside Coronet", x = -66, y = -4711, minTier = 1 },
		{ zone = "corellia", label = "outside Tyrena", x = -5140, y = -2350, minTier = 1 },
		{ zone = "corellia", label = "outside Kor Vella", x = -3420, y = 3146, minTier = 1 },
		{ zone = "rori", label = "outside Narmle", x = -5137, y = -2300, minTier = 1 },
		{ zone = "rori", label = "outside Restuss", x = 5300, y = 5700, minTier = 1 },
		{ zone = "talus", label = "outside Dearic", x = 500, y = -3000, minTier = 2 },
		{ zone = "talus", label = "outside Nashal", x = 4300, y = 5200, minTier = 2 },
		{ zone = "dantooine", label = "near the Mining Outpost", x = -635, y = 2507, minTier = 3 },
		{ zone = "dantooine", label = "near the Agro Outpost", x = 1569, y = -6415, minTier = 3 },
		{ zone = "dathomir", label = "near the Trade Outpost", x = 595, y = 3090, minTier = 3 },
		{ zone = "endor", label = "near the Smuggler Outpost", x = -940, y = 1550, minTier = 4 },
		{ zone = "endor", label = "near the Research Outpost", x = 3200, y = -3500, minTier = 4 },
	},

	firstNames = { "Kess", "Dolan", "Marek", "Vessa", "Torin", "Jaxa", "Brannic", "Sorra", "Ghent", "Lyra", "Rux", "Nadiv",
		"Orrin", "Zeva", "Hask", "Tamsin", "Corvo", "Ilke", "Draven", "Maelis" },
	lastNames = { "Varrik", "Dorn", "Kaul", "Rhiss", "Thane", "Voss", "Malek", "Sarn", "Quill", "Rade", "Tarrant", "Vex",
		"Brandt", "Ostrane", "Kell", "Ruud", "Dray", "Solenne", "Garrick", "Nox" },
	epithets = { "the Knife", "Redhand", "the Ghost", "Two-Shot", "Ironjaw", "the Butcher", "Sandviper", "Coldeyes",
		"the Hound", "Dead-Eye", "the Widowmaker", "Blackjack" },
}

registerScreenPlay("BountyBoard", true)

-----------------------------------------------------------------------------------------------
-- state (shared memory, keyed by tier)
-----------------------------------------------------------------------------------------------
function BountyBoard:key(tier, name)
	return "BountyBoard:" .. tier .. ":" .. name
end

function BountyBoard:getNumber(tier, name)
	return readData(self:key(tier, name))
end

function BountyBoard:setNumber(tier, name, value)
	writeData(self:key(tier, name), value)
end

function BountyBoard:getText(tier, name)
	return readStringData(self:key(tier, name)) or ""
end

function BountyBoard:setText(tier, name, value)
	-- string.format is applied to values on the way in, so a % would break it
	writeStringData(self:key(tier, name), (string.gsub(value, "%%", "")))
end

-----------------------------------------------------------------------------------------------
-- streaks (stored on the player)
-----------------------------------------------------------------------------------------------
function BountyBoard:getStreak(pPlayer)
	local last = tonumber(readScreenPlayData(pPlayer, "BountyBoard", "lastKill")) or 0
	local streak = tonumber(readScreenPlayData(pPlayer, "BountyBoard", "streak")) or 0

	if (streak > 0 and getTimestamp() - last > self.streakExpireSeconds) then
		streak = 0
		writeScreenPlayData(pPlayer, "BountyBoard", "streak", "0")
	end

	return streak
end

function BountyBoard:addStreak(pPlayer)
	local streak = self:getStreak(pPlayer) + 1

	writeScreenPlayData(pPlayer, "BountyBoard", "streak", tostring(streak))
	writeScreenPlayData(pPlayer, "BountyBoard", "lastKill", tostring(getTimestamp()))

	return streak
end

function BountyBoard:unlockedTier(streak)
	local top = 1

	for tier = 1, #self.tiers do
		if (streak >= self.tiers[tier].unlock) then
			top = tier
		end
	end

	return top
end

-- credits for a kill at the streak the player had before it
function BountyBoard:payout(tier, streak)
	local bonus = math.min(streak, self.streakPayMax) * self.streakPayPercent

	return math.floor(self.tiers[tier].credits * (100 + bonus) / 100 * seasonEffect("bountyPay", 1))
end

function BountyBoard:extraRolls(streak)
	return math.min(1 + math.floor(streak / self.streakPerRoll), self.maxExtraRolls)
end

-----------------------------------------------------------------------------------------------
-- start
-----------------------------------------------------------------------------------------------
function BountyBoard:start()
	if (not isCustomContentEnabled("BountyBoard")) then
		return
	end

	self:spawnOfficer()

	-- Only maintain() posts bounties, one at a time: events run on different threads, and two posts for the same tier at once
	-- would put up two targets. The first bounties are spaced out so they don't all land on one check.
	for tier = 1, #self.tiers do
		self:setNumber(tier, "nextPost", getTimestamp() + (tier - 1) * 20)
	end

	createEvent(5 * 1000, "BountyBoard", "maintain", nil, "")
end

function BountyBoard:spawnOfficer()
	if (HydianCrossroads == nil) then
		return
	end

	local pStation = getSceneObject(HydianCrossroads.stationId)

	if (pStation == nil) then
		printf("BountyBoard: the Hydian station is not loaded, no Bounty Officer\n")
		return
	end

	local o = self.officer
	local pCell = BuildingObject(pStation):getCell(o.cell)

	if (pCell == nil) then
		printf("BountyBoard: station cell %d is missing, no Bounty Officer\n", o.cell)
		return
	end

	local pNpc = spawnMobile(HydianCrossroads.planet, "hydian_bounty_officer", 0, o.x, o.z, o.y, o.heading, SceneObject(pCell):getObjectID())

	if (pNpc == nil) then
		printf("BountyBoard: could not spawn the Bounty Officer\n")
		return
	end

	HydianCrossroads:holdStill(pNpc)
	CreatureObject(pNpc):setOptionsBitmask(264)
	createObserver(OBJECTRADIALUSED, "BountyBoard", "openBoard", pNpc)
end

-----------------------------------------------------------------------------------------------
-- posting and expiring bounties
-----------------------------------------------------------------------------------------------
function BountyBoard:randomName(tier)
	local first = self.firstNames[getRandomNumber(1, #self.firstNames)]
	local last = self.lastNames[getRandomNumber(1, #self.lastNames)]
	local epithet = self.epithets[getRandomNumber(1, #self.epithets)]

	return first .. " " .. last .. ", " .. epithet
end

-- The areas a tier can use that no other bounty is standing in right now.
function BountyBoard:freePlaces(tier)
	local taken = {}

	for other = 1, #self.tiers do
		if (other ~= tier and self:getNumber(other, "targetId") ~= 0) then
			taken[self:getText(other, "label") .. "@" .. self:getText(other, "zone")] = true
		end
	end

	local list = {}

	for _, place in ipairs(self.places) do
		if (place.minTier <= tier and not taken[place.label .. "@" .. place.zone] and isZoneEnabled(place.zone)) then
			list[#list + 1] = place
		end
	end

	return list
end

function BountyBoard:post(tier)
	local def = self.tiers[tier]

	if (def == nil or self:getNumber(tier, "targetId") ~= 0) then
		return false
	end

	local choices = self:freePlaces(tier)

	-- try the areas in random order until one gives a spawn point
	while (#choices > 0) do
		local index = getRandomNumber(1, #choices)
		local place = table.remove(choices, index)
		local point = getSpawnPoint(place.zone, place.x, place.y, self.areaMinRadius, self.areaMaxRadius)

		if (point ~= nil) then
			local pTarget = spawnMobile(place.zone, def.template, 0, point[1], point[2], point[3], getRandomNumber(0, 359), 0)

			if (pTarget ~= nil) then
				local name = self:randomName(tier)

				SceneObject(pTarget):setCustomObjectName(def.colour .. name .. " \\#ffffff[Bounty T" .. tier .. "]")

				self:setNumber(tier, "targetId", SceneObject(pTarget):getObjectID())
				self:setText(tier, "name", name)
				self:setText(tier, "zone", place.zone)
				self:setText(tier, "label", place.label)
				self:setNumber(tier, "x", place.x)
				self:setNumber(tier, "y", place.y)
				self:setNumber(tier, "expires", getTimestamp() + def.expires)

				createObserver(OBJECTDESTRUCTION, "BountyBoard", "targetKilled", pTarget)

				printf("BountyBoard: tier %d bounty up: %s %s (%s)\n", tier, name, place.label, place.zone)

				return true
			end
		end
	end

	-- nowhere to put one: try again on the next check
	self:setNumber(tier, "nextPost", getTimestamp() + 60)

	return false
end

-- Bounty search-area waypoints use special type 7200 + tier, so they can be found and removed again
function BountyBoard:removeMarkers(tier)
	for id in string.gmatch(self:getText(tier, "markers"), "[^,]+") do
		local pMarked = getSceneObject(tonumber(id))

		if (pMarked ~= nil) then
			local pGhost = CreatureObject(pMarked):getPlayerObject()

			if (pGhost ~= nil) then
				PlayerObject(pGhost):removeWaypointBySpecialType(7200 + tier)
			end
		end
	end

	self:setText(tier, "markers", "")
end

function BountyBoard:clearSlot(tier)
	self:removeMarkers(tier)
	self:setNumber(tier, "targetId", 0)
	self:setNumber(tier, "nextPost", getTimestamp() + math.floor(self.tiers[tier].repost * seasonEffect("bountyRepost", 1)))
end

function BountyBoard:maintain()
	local now = getTimestamp()

	for tier = 1, #self.tiers do
		local id = self:getNumber(tier, "targetId")

		if (id ~= 0) then
			local pTarget = getSceneObject(id)

			if (pTarget == nil) then
				-- gone without a kill (despawned, or the world was reloaded)
				self:clearSlot(tier)
			elseif (now >= self:getNumber(tier, "expires") and not CreatureObject(pTarget):isInCombat()) then
				SceneObject(pTarget):destroyObjectFromWorld()
				self:clearSlot(tier)
			end
		elseif (now >= self:getNumber(tier, "nextPost")) then
			self:post(tier)
		end
	end

	createEvent(self.checkMilliseconds, "BountyBoard", "maintain", nil, "")
end

-----------------------------------------------------------------------------------------------
-- a bounty target dies
-----------------------------------------------------------------------------------------------
function BountyBoard:tierOfTarget(pTarget)
	local id = SceneObject(pTarget):getObjectID()

	for tier = 1, #self.tiers do
		if (self:getNumber(tier, "targetId") == id) then
			return tier
		end
	end

	return nil
end

function BountyBoard:targetKilled(pTarget, pKiller)
	if (pTarget == nil) then
		return 1
	end

	local tier = self:tierOfTarget(pTarget)

	if (tier == nil) then
		return 1
	end

	local name = self:getText(tier, "name")
	local dealers = CreatureObject(pTarget):getDamageDealerList()
	local paid = {}
	local pFirstPaid = nil

	if (dealers ~= nil) then
		for i = 1, #dealers do
			local pPlayer = dealers[i]

			if (pPlayer ~= nil and SceneObject(pPlayer):isPlayerCreature()) then
				if (self:payBounty(pPlayer, tier, name)) then
					paid[#paid + 1] = CreatureObject(pPlayer):getFirstName()
					pFirstPaid = pFirstPaid or pPlayer
				end
			end
		end
	end

	if (tier >= 4 and pFirstPaid ~= nil) then
		broadcastToGalaxy(pFirstPaid, "\\#ff9933 Bounty collected: " .. name .. " (tier " .. tier .. ") was brought down by " .. table.concat(paid, ", ") .. ".")
	end

	self:clearSlot(tier)

	return 1
end

-- Pays one player for a kill. Returns true when the player was unlocked for the tier and got paid.
function BountyBoard:payBounty(pPlayer, tier, name)
	local streak = self:getStreak(pPlayer)

	if (self:unlockedTier(streak) < tier) then
		CreatureObject(pPlayer):sendSystemMessage("You brought down " .. name .. ", but your streak of " .. streak
			.. " isn't high enough to collect a tier " .. tier .. " bounty (you need " .. self.tiers[tier].unlock .. ").")
		return false
	end

	local def = self.tiers[tier]
	local credits = self:payout(tier, streak)
	local newStreak = self:addStreak(pPlayer)

	CreatureObject(pPlayer):addCashCredits(credits, true)

	local rolls = self:extraRolls(streak)
	local pInventory = SceneObject(pPlayer):getSlottedObject("inventory")
	local got = 0

	if (pInventory ~= nil) then
		for _ = 1, rolls do
			if (not SceneObject(pInventory):isContainerFullRecursive()) then
				createLoot(pInventory, def.loot, def.lootLevel, false)
				got = got + 1
			end
		end
	end

	local message = "Bounty collected on " .. name .. ": " .. credits .. " credits"

	if (got > 0) then
		message = message .. " and " .. got .. " bonus loot roll" .. (got > 1 and "s" or "")
	end

	CreatureObject(pPlayer):sendSystemMessage(message .. ". Your streak is now " .. newStreak .. ".")

	return true
end

-----------------------------------------------------------------------------------------------
-- the board window
-----------------------------------------------------------------------------------------------
function BountyBoard:timeLeft(seconds)
	if (seconds <= 0) then
		return "expiring"
	end

	local hours = math.floor(seconds / 3600)
	local minutes = math.floor((seconds % 3600) / 60)

	if (hours > 0) then
		return hours .. "h " .. minutes .. "m"
	end

	return minutes .. "m"
end

function BountyBoard:describe(tier, streak)
	local def = self.tiers[tier]
	local head = "Tier " .. tier .. " " .. def.title
	local unlocked = self:unlockedTier(streak) >= tier

	if (self:getNumber(tier, "targetId") == 0) then
		return head .. " - no bounty posted right now", nil
	end

	local zone = self:getText(tier, "zone")
	local line = head .. " - " .. self:getText(tier, "name") .. " - " .. string.upper(string.sub(zone, 1, 1)) .. string.sub(zone, 2)
		.. ", " .. self:getText(tier, "label") .. " - " .. self:timeLeft(self:getNumber(tier, "expires") - getTimestamp())

	if (unlocked) then
		line = line .. " - pays " .. self:payout(tier, streak) .. " cr"
	else
		line = line .. " - LOCKED (streak " .. def.unlock .. ")"
	end

	return line, tier
end

function BountyBoard:openBoard(pNpc, pPlayer)
	if (pPlayer == nil or not SceneObject(pPlayer):isPlayerCreature()) then
		return 0
	end

	local streak = self:getStreak(pPlayer)
	local lines = {}
	local rows = {}
	local pGhost = CreatureObject(pPlayer):getPlayerObject()

	for tier = 1, #self.tiers do
		-- a search-area waypoint of a bounty that is gone (killed, expired, or left over from before a restart) goes with it
		if (pGhost ~= nil and self:getNumber(tier, "targetId") == 0) then
			PlayerObject(pGhost):removeWaypointBySpecialType(7200 + tier)
		end

		local line, row = self:describe(tier, streak)

		lines[#lines + 1] = line
		rows[#rows + 1] = row and tostring(row) or "0"
	end

	local longest = 0

	for i = 1, #lines do
		longest = math.max(longest, #lines[i])
	end

	local sui = SuiListBox.new("BountyBoard", "boardChosen")
	local width = math.min(1200, math.max(600, longest * 8 + 60))
	sui.setProperty("", "Size", width .. "," .. math.max(300, #lines * 18 + 230))
	sui.setTitle("Bounty Board")
	sui.setPrompt("Your streak: " .. streak .. " (+" .. math.min(streak, self.streakPayMax) * self.streakPayPercent .. "% pay, "
		.. self:extraRolls(streak) .. " bonus loot roll" .. (self:extraRolls(streak) > 1 and "s" or "") .. "). Higher tiers unlock as your streak grows, "
		.. "and a streak left for a day is lost. Pick a bounty to mark its area on your map.")

	for i = 1, #lines do
		sui.add(lines[i], "")
	end

	writeStringData(SceneObject(pPlayer):getObjectID() .. ":bountyBoardRows", table.concat(rows, ","))
	sui.sendTo(pPlayer)

	return 0
end

function BountyBoard:boardChosen(pPlayer, pSui, eventIndex, args)
	if (pPlayer == nil or eventIndex == 1) then
		return
	end

	local rows = {}

	for part in string.gmatch(readStringData(SceneObject(pPlayer):getObjectID() .. ":bountyBoardRows") or "", "[^,]+") do
		rows[#rows + 1] = part
	end

	local tier = tonumber(rows[tonumber(args) + 1])

	if (tier == nil or tier == 0 or self:getNumber(tier, "targetId") == 0) then
		return
	end

	local pGhost = CreatureObject(pPlayer):getPlayerObject()

	if (pGhost == nil) then
		return
	end

	local name = self:getText(tier, "name")
	local zone = self:getText(tier, "zone")
	local x = self:getNumber(tier, "x")
	local y = self:getNumber(tier, "y")

	PlayerObject(pGhost):removeWaypointBySpecialType(7200 + tier)
	PlayerObject(pGhost):addWaypoint(zone, "Bounty: " .. name, "", x, 0, y, WAYPOINT_ORANGE, true, true, 7200 + tier)

	self:setText(tier, "markers", self:getText(tier, "markers") .. SceneObject(pPlayer):getObjectID() .. ",")

	CreatureObject(pPlayer):sendSystemMessage("Marked the search area for " .. name .. " on your map. The target is within a few hundred metres of it.")
end
