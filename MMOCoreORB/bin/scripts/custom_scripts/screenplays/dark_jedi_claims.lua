-- Dark Jedi Territory Claims.
--
-- Up to two dark_jedi camps stand on the ground planets at a time. A claim goes up with a galaxy announcement naming the
-- planet and the wild area, and it grows the longer it is left: every 20 minutes without a fight within 120 m, a stage
-- of reinforcements joins it (three stages, the last bringing a leader). After three hours of being ignored the Dark
-- Jedi move on and a claim goes up somewhere else.
--
-- Clearing a claim (every one of its Dark Jedi dead) pays everyone who helped, pooled: each Dark Jedi killed gives a
-- point to every player who damaged it (the leader is worth three), and every player with two points or more is paid
-- credits scaled by how far the claim had grown, plus bonus loot rolls (one, and another for every six points, at most
-- three). A claim that is cleared small pays little; one left to dig in pays a lot, and is much harder.
--
-- Three difficulties, picked when a claim goes up, each with its own set of Dark Jedi and its own planets:
--   1  Dark Disciples   (levels about 65 to 170)   easy planets
--   2  Dark Adepts      (levels about 115 to 265)  most planets
--   3  Dark Jedi        (levels about 265 to 300)  the harsh planets
--
-- The Dark Jedi are all the dark_jedi faction (so they never fight each other). State lives in shared memory, and every
-- change to a claim is made by the one maintain() loop (events run on different threads); a kill only writes to its own
-- Dark Jedi's keys, which the loop reads when it counts the claim.
--
-- Switch: CustomDarkJediClaims in conf/config.lua.

DarkJediClaims = ScreenPlay:new {
	numberOfActs = 1,
	screenplayName = "DarkJediClaims",

	-- slots that can exist (a season can raise the number in use above the usual two)
	slots = 3,
	baseSlots = 2,
	maintainMilliseconds = 10 * 1000,

	campRadius = 30,
	-- the camp stands 300 to 1000 m from the centre of its area
	areaMinRadius = 300,
	areaMaxRadius = 1000,

	growSeconds = 20 * 60,
	maxStage = 3,
	contestedRange = 120,
	lifetimeSeconds = 3 * 60 * 60,
	-- after a claim ends, the slot waits this long (a random time between the two) for the next
	nextClaimMinSeconds = 30 * 60,
	nextClaimMaxSeconds = 60 * 60,

	minPoints = 2,
	pointsPerExtraRoll = 6,
	maxRolls = 3,
	leaderPoints = 3,

	-- per difficulty: the area list it uses, the pay per stage, the bonus loot, and the Dark Jedi each stage brings
	-- ({ template, count }); the last stage ends with the leader.
	tiers = {
		[1] = {
			title = "Dark Disciples", creditsPerStage = 20000, loot = { group = "tiertwo", level = 140 },
			stages = {
				{ { "dark_side_savage", 2 }, { "untrained_wielder_of_the_dark_side", 2 } },
				{ { "force_crystal_hunter", 2 }, { "lesser_prophet_of_the_dark_side", 1 } },
				{ { "prophet_of_the_dark_side", 1 }, { "senior_prophet_of_the_dark_side", 1 } },
			},
			leader = "master_prophet_of_the_dark_side",
		},
		[2] = {
			title = "Dark Adepts", creditsPerStage = 60000, loot = { group = "tierthree", level = 200 },
			stages = {
				{ { "force_crystal_hunter", 2 }, { "dark_adept", 1 } },
				{ { "prophet_of_the_dark_side", 2 }, { "dark_adept", 2 } },
				{ { "senior_prophet_of_the_dark_side", 2 }, { "master_prophet_of_the_dark_side", 1 } },
			},
			leader = "dark_jedi_knight",
		},
		[3] = {
			title = "Dark Jedi", creditsPerStage = 150000, loot = { group = "tierdiamond", level = 290 },
			extra = { group = "eliteWeaponsNamed", level = 290, chance = 50 },
			stages = {
				{ { "dark_jedi_knight", 2 }, { "som_dark_jedi_minion_8", 1 } },
				{ { "dark_jedi_master", 1 }, { "som_dark_jedi_minion_3", 1 }, { "som_dark_jedi_minion_4", 1 } },
				{ { "dark_jedi_master", 2 } },
			},
			leader = "som_dark_jedi_minion_7",
		},
	},

	-- difficulty weights when a claim goes up (out of 100): 45 easy, 35 middle, 20 hard
	tierWeights = { 45, 35, 20 },

	places = {
		{ zone = "tatooine", label = "the Jundland Wastes", x = -4300, y = -2200, minTier = 1, maxTier = 2 },
		{ zone = "tatooine", label = "the Dune Sea", x = 2500, y = -1500, minTier = 1, maxTier = 2 },
		{ zone = "naboo", label = "the Naboo plains", x = -1500, y = 3500, minTier = 1, maxTier = 2 },
		{ zone = "corellia", label = "the Corellian wilds", x = -2500, y = -1500, minTier = 1, maxTier = 2 },
		{ zone = "rori", label = "the Rori hills", x = -1500, y = 2500, minTier = 1, maxTier = 2 },
		{ zone = "talus", label = "the Talus lowlands", x = 1500, y = 500, minTier = 1, maxTier = 2 },
		{ zone = "dantooine", label = "the Dantooine plains", x = -2000, y = -2000, minTier = 1, maxTier = 3 },
		{ zone = "dathomir", label = "the Dathomir wilds", x = -1500, y = 1500, minTier = 2, maxTier = 3 },
		{ zone = "lok", label = "the Lok wastes", x = -1500, y = 3000, minTier = 2, maxTier = 3 },
		{ zone = "endor", label = "the Endor forest", x = 1500, y = 1500, minTier = 3, maxTier = 3 },
		{ zone = "yavin4", label = "the Yavin 4 jungle", x = -2500, y = -2500, minTier = 3, maxTier = 3 },
	},
}

registerScreenPlay("DarkJediClaims", true)

-----------------------------------------------------------------------------------------------
-- state (shared memory, keyed by slot)
-----------------------------------------------------------------------------------------------
function DarkJediClaims:key(slot, name)
	return "DarkJediClaims:" .. slot .. ":" .. name
end

function DarkJediClaims:getNumber(slot, name)
	return readData(self:key(slot, name))
end

function DarkJediClaims:setNumber(slot, name, value)
	writeData(self:key(slot, name), value)
end

function DarkJediClaims:getText(slot, name)
	return readStringData(self:key(slot, name)) or ""
end

function DarkJediClaims:setText(slot, name, value)
	writeStringData(self:key(slot, name), (string.gsub(value, "%%", "")))
end

-- A Dark Jedi's own keys, written only by its own kill handler
function DarkJediClaims:memberKey(id, name)
	return "DarkJediClaims:member:" .. id .. ":" .. name
end

function DarkJediClaims:capitalise(text)
	return string.upper(string.sub(text, 1, 1)) .. string.sub(text, 2)
end

-----------------------------------------------------------------------------------------------
-- start and the maintain loop
-----------------------------------------------------------------------------------------------
function DarkJediClaims:start()
	if (not isCustomContentEnabled("DarkJediClaims")) then
		return
	end

	for slot = 1, self.slots do
		self:setNumber(slot, "nextPost", getTimestamp() + slot * 30)
	end

	createEvent(self.maintainMilliseconds, "DarkJediClaims", "maintain", nil, "")
end

function DarkJediClaims:maintain()
	local now = getTimestamp()

	for slot = 1, self.slots do
		if (self:getNumber(slot, "active") == 1) then
			self:tend(slot, now)
		elseif (slot <= self.baseSlots + seasonEffect("claimSlots", 0) and now >= self:getNumber(slot, "nextPost")) then
			self:post(slot, now)
		end
	end

	createEvent(self.maintainMilliseconds, "DarkJediClaims", "maintain", nil, "")
end

function DarkJediClaims:rollTier()
	local roll = getRandomNumber(1, 100)
	local total = 0
	local hard = seasonEffect("claimHardWeight", self.tierWeights[3])

	-- the hardest difficulty takes `hard` percent; the rest is split between the other two in their usual ratio
	if (roll <= hard) then
		return 3
	end

	roll = math.floor((roll - hard) * 100 / (100 - hard))

	for tier = 1, 2 do
		total = total + self.tierWeights[tier] * 100 / (self.tierWeights[1] + self.tierWeights[2])

		if (roll <= total) then
			return tier
		end
	end

	return 1
end

function DarkJediClaims:freePlaces(slot, tier)
	local taken = {}

	for other = 1, self.slots do
		if (other ~= slot and self:getNumber(other, "active") == 1) then
			taken[self:getText(other, "label") .. "@" .. self:getText(other, "zone")] = true
		end
	end

	local list = {}

	for _, place in ipairs(self.places) do
		if (tier >= place.minTier and tier <= place.maxTier and not taken[place.label .. "@" .. place.zone] and isZoneEnabled(place.zone)) then
			list[#list + 1] = place
		end
	end

	return list
end

function DarkJediClaims:post(slot, now)
	local tier = self:rollTier()
	local choices = self:freePlaces(slot, tier)

	-- no enabled planet for the rolled difficulty: take the nearest difficulty that has one
	for step = 1, 2 do
		if (#choices > 0) then
			break
		end

		for _, other in ipairs({ tier - step, tier + step }) do
			if (#choices == 0 and other >= 1 and other <= #self.tiers) then
				choices = self:freePlaces(slot, other)

				if (#choices > 0) then
					tier = other
				end
			end
		end
	end

	while (#choices > 0) do
		local place = table.remove(choices, getRandomNumber(1, #choices))
		local point = getSpawnPoint(place.zone, place.x, place.y, self.areaMinRadius, self.areaMaxRadius)

		if (point ~= nil) then
			self:setNumber(slot, "active", 1)
			self:setNumber(slot, "tier", tier)
			self:setNumber(slot, "stage", 0)
			self:setText(slot, "zone", place.zone)
			self:setText(slot, "label", place.label)
			self:setNumber(slot, "x", point[1])
			self:setNumber(slot, "z", point[2])
			self:setNumber(slot, "y", point[3])
			self:setText(slot, "members", "")
			self:setNumber(slot, "expires", now + self.lifetimeSeconds)

			if (self:addStage(slot, 1)) then
				self:setNumber(slot, "nextGrow", now + self.growSeconds)

				broadcastToGalaxy(nil, "\\#ff6666 Dark Jedi have claimed territory on " .. self:capitalise(place.zone) .. ", in " .. place.label
					.. " (" .. self.tiers[tier].title .. "). Drive them out before they dig in.")
				printf("DarkJediClaims: slot %d, tier %d claim up in %s (%s)\n", slot, tier, place.label, place.zone)

				-- a temporary map marker for everyone, taken away when the claim ends (cleared, abandoned or after a restart)
				setEventWaypoint(slot + 1, place.zone, "Dark Jedi claim: " .. place.label, math.floor(point[1]), math.floor(point[3]))

				return true
			end

			-- nothing would spawn there: give the slot back and try another place
			self:setNumber(slot, "active", 0)
		end
	end

	self:setNumber(slot, "nextPost", now + 60)

	return false
end

-- Spawns one stage of a claim (stage 3 also brings the leader) and returns how many Dark Jedi went up.
function DarkJediClaims:addStage(slot, stage)
	local tier = self:getNumber(slot, "tier")
	local def = self.tiers[tier]
	local zone = self:getText(slot, "zone")
	local cx, cy = self:getNumber(slot, "x"), self:getNumber(slot, "y")
	local list = {}

	for _, entry in ipairs(def.stages[stage]) do
		for _ = 1, entry[2] do
			list[#list + 1] = { template = entry[1], weight = 1 }
		end
	end

	if (stage == self.maxStage) then
		list[#list + 1] = { template = def.leader, weight = self.leaderPoints }
	end

	local made = 0
	local members = self:getText(slot, "members")

	for _, member in ipairs(list) do
		local point = getSpawnPoint(zone, cx, cy, 0, self.campRadius)

		if (point ~= nil) then
			local pMember = spawnMobile(zone, member.template, 0, point[1], point[2], point[3], getRandomNumber(0, 359), 0)

			if (pMember ~= nil) then
				local id = SceneObject(pMember):getObjectID()

				writeData(self:memberKey(id, "weight"), member.weight)
				createObserver(OBJECTDESTRUCTION, "DarkJediClaims", "memberKilled", pMember)

				members = members == "" and tostring(id) or (members .. "," .. id)
				made = made + 1
			end
		end
	end

	if (made > 0) then
		self:setText(slot, "members", members)
		self:setNumber(slot, "stage", stage)
	end

	return made > 0
end

-----------------------------------------------------------------------------------------------
-- looking after a claim: cleared, abandoned, growing
-----------------------------------------------------------------------------------------------
-- The members still standing, as scene objects
function DarkJediClaims:living(slot)
	local alive = {}

	for id in string.gmatch(self:getText(slot, "members"), "[^,]+") do
		local pMember = getSceneObject(tonumber(id))

		if (pMember ~= nil and readData(self:memberKey(id, "dead")) == 0 and not CreatureObject(pMember):isDead()) then
			alive[#alive + 1] = pMember
		end
	end

	return alive
end

function DarkJediClaims:tend(slot, now)
	local alive = self:living(slot)

	if (#alive == 0) then
		self:cleared(slot, now)
	elseif (now >= self:getNumber(slot, "expires")) then
		self:abandon(slot, alive, now)
	elseif (now >= self:getNumber(slot, "nextGrow") and self:getNumber(slot, "stage") < self.maxStage) then
		self:grow(slot, alive, now)
	end
end

function DarkJediClaims:grow(slot, alive, now)
	local contested = SceneObject(alive[1]):getPlayersInRange(self.contestedRange)

	if (contested ~= nil and #contested > 0) then
		-- someone is there: the claim waits until they are gone
		self:setNumber(slot, "nextGrow", now + 60)

		return
	end

	local stage = self:getNumber(slot, "stage") + 1

	if (self:addStage(slot, stage)) then
		self:setNumber(slot, "nextGrow", now + self.growSeconds)

		broadcastToGalaxy(nil, "\\#ff6666 The Dark Jedi on " .. self:capitalise(self:getText(slot, "zone")) .. ", in " .. self:getText(slot, "label")
			.. ", have dug in deeper" .. (stage == self.maxStage and " and called a leader" or "") .. ".")
	else
		self:setNumber(slot, "nextGrow", now + 60)
	end
end

function DarkJediClaims:abandon(slot, alive, now)
	for _, pMember in ipairs(alive) do
		SceneObject(pMember):destroyObjectFromWorld()
	end

	broadcastToGalaxy(nil, "\\#ff6666 The Dark Jedi have left " .. self:capitalise(self:getText(slot, "zone")) .. ", in " .. self:getText(slot, "label")
		.. ". Nobody stopped them.")

	self:finish(slot, now)
end

function DarkJediClaims:finish(slot, now)
	-- drop the per-member keys so shared memory doesn't fill up over weeks
	for id in string.gmatch(self:getText(slot, "members"), "[^,]+") do
		deleteData(self:memberKey(id, "weight"))
		deleteData(self:memberKey(id, "dead"))
		deleteStringData(self:memberKey(id, "dealers"))
	end

	clearEventWaypoint(slot + 1)

	self:setNumber(slot, "active", 0)
	self:setText(slot, "members", "")
	self:setNumber(slot, "nextPost", now + math.floor(getRandomNumber(self.nextClaimMinSeconds, self.nextClaimMaxSeconds) * seasonEffect("claimDelay", 1)))
end

-----------------------------------------------------------------------------------------------
-- a Dark Jedi dies
-----------------------------------------------------------------------------------------------
function DarkJediClaims:memberKilled(pMember, pKiller)
	if (pMember == nil) then
		return 1
	end

	local id = SceneObject(pMember):getObjectID()
	local dealers = CreatureObject(pMember):getDamageDealerList()
	local ids = {}

	if (dealers ~= nil) then
		for i = 1, #dealers do
			if (dealers[i] ~= nil and SceneObject(dealers[i]):isPlayerCreature()) then
				ids[#ids + 1] = tostring(SceneObject(dealers[i]):getObjectID())
			end
		end
	end

	writeStringData(self:memberKey(id, "dealers"), table.concat(ids, ","))
	writeData(self:memberKey(id, "dead"), 1)

	return 1
end

-----------------------------------------------------------------------------------------------
-- a claim is cleared: pool the points and pay
-----------------------------------------------------------------------------------------------
function DarkJediClaims:pointsFor(slot)
	local points, order = {}, {}

	for id in string.gmatch(self:getText(slot, "members"), "[^,]+") do
		local weight = readData(self:memberKey(id, "weight"))

		for player in string.gmatch(readStringData(self:memberKey(id, "dealers")) or "", "[^,]+") do
			if (points[player] == nil) then
				points[player] = 0
				order[#order + 1] = player
			end

			points[player] = points[player] + weight
		end
	end

	return points, order
end

function DarkJediClaims:cleared(slot, now)
	local tier = self:getNumber(slot, "tier")
	local stage = self:getNumber(slot, "stage")
	local points, order = self:pointsFor(slot)
	local paid = {}

	for _, playerId in ipairs(order) do
		if (points[playerId] >= self.minPoints) then
			local pPlayer = getSceneObject(tonumber(playerId))

			if (pPlayer ~= nil and SceneObject(pPlayer):isPlayerCreature()) then
				self:pay(pPlayer, tier, stage, points[playerId])
				paid[#paid + 1] = CreatureObject(pPlayer):getFirstName()
			end
		end
	end

	local where = self:capitalise(self:getText(slot, "zone")) .. ", in " .. self:getText(slot, "label")

	if (#paid > 0) then
		broadcastToGalaxy(nil, "\\#66ff66 The Dark Jedi claim on " .. where .. " has been cleared by " .. table.concat(paid, ", ") .. ".")
	else
		broadcastToGalaxy(nil, "\\#66ff66 The Dark Jedi claim on " .. where .. " has been cleared.")
	end

	self:finish(slot, now)
end

function DarkJediClaims:rollsFor(points)
	return math.min(1 + math.floor(points / self.pointsPerExtraRoll), self.maxRolls)
end

function DarkJediClaims:pay(pPlayer, tier, stage, points)
	local def = self.tiers[tier]
	local credits = math.floor(def.creditsPerStage * stage * seasonEffect("claimPay", 1))
	local rolls = self:rollsFor(points)
	local pInventory = SceneObject(pPlayer):getSlottedObject("inventory")
	local got = 0

	CreatureObject(pPlayer):addCashCredits(credits, true)

	if (pInventory ~= nil) then
		for _ = 1, rolls do
			if (not SceneObject(pInventory):isContainerFullRecursive()) then
				createLoot(pInventory, def.loot.group, def.loot.level, false)
				got = got + 1

				if (def.extra ~= nil and getRandomNumber(1, 100) <= def.extra.chance) then
					createLoot(pInventory, def.extra.group, def.extra.level, false)
					got = got + 1
				end
			end
		end
	end

	CreatureObject(pPlayer):sendSystemMessage("The claim is cleared. Your share: " .. credits .. " credits and " .. got .. " bonus item" .. (got == 1 and "" or "s")
		.. " (" .. points .. " points).")
end
