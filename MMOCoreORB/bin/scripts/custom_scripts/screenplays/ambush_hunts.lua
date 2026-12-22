-- Scout and Ranger Ambush Hunts.
--
-- Four wary beasts live in the wilds of the ground planets (two lesser, one greater, one rare). They don't attack a
-- hunter and they don't stand for company: anyone within 35 m who isn't hidden makes them bolt. A player is hidden when
-- they are a Scout or Ranger, lying prone, with Mask Scent on. Only a hidden player can crawl close enough to strike
-- first.
--
-- The first hit from a hidden hunter is the ambush: a bonus strike for 4% of the quarry's health, and the quarry stays to
-- fight. A hit from anyone who isn't hidden just sends it running. Kill an ambushed quarry and every hunter who struck
-- it from hiding gets bonus loot on top of the beast's own drops, even if they are revealed or fall before it does.
--
-- Scouts and Rangers who aren't hidden get tracks to follow: within 250 m of a quarry they are told which way it lies.
-- That is the whole map; there is no waypoint.
--
-- State is kept in shared memory; all spawning goes through the one maintain() loop (events run on different threads).
--
-- Switch: CustomAmbushHunts in conf/config.lua.

AmbushHunts = ScreenPlay:new {
	numberOfActs = 1,
	screenplayName = "AmbushHunts",

	-- the quarry slots, by tier
	slots = { 1, 1, 2, 3 },

	maintainMilliseconds = 5 * 1000,
	watchMilliseconds = 3 * 1000,

	spookRadius = 35,
	hintRadius = 250,
	hintRepeatSeconds = 10 * 60,
	-- a spooked or ambushed-and-killed quarry is replaced after this long; an untouched one moves on after 3 hours
	respawnAfterSpookSeconds = 10 * 60,
	respawnAfterKillSeconds = 60 * 60,
	moveOnSeconds = 3 * 60 * 60,

	-- Quarry stand 400 to 1200 m out from the centre of their area.
	areaMinRadius = 400,
	areaMaxRadius = 1200,

	ambushDamagePercent = 4,

	-- the skill that makes a Scout (Rangers come through it)
	scoutSkill = "outdoors_scout_novice",
	-- CreatureState::MASKSCENT, which isn't a Lua constant
	maskScentState = 4194304,

	tiers = {
		[1] = { template = "ambush_quarry_1", colour = "\\#99ff99",
			bonus = { { group = "tiertwo", level = 140, rolls = 2 }, { group = "tierthree", level = 140, rolls = 1, chance = 40 } } },
		[2] = { template = "ambush_quarry_2", colour = "\\#ffcc33",
			bonus = { { group = "tierthree", level = 210, rolls = 2 }, { group = "eliteWeaponsNamed", level = 210, rolls = 1, chance = 25 } } },
		[3] = { template = "ambush_quarry_3", colour = "\\#ff3333",
			bonus = { { group = "tierdiamond", level = 290, rolls = 1 }, { group = "eliteWeaponsNamed", level = 290, rolls = 1, chance = 60 },
				{ group = "eliteWearableMisc", level = 290, rolls = 1, chance = 40 } } },
	},

	-- Where the beasts range: the centre of a wild area. minTier keeps the rare one to the harsher planets.
	places = {
		{ zone = "tatooine", label = "the Jundland Wastes", x = -4300, y = -2200, minTier = 1 },
		{ zone = "tatooine", label = "the Dune Sea", x = 2500, y = -1500, minTier = 1 },
		{ zone = "naboo", label = "the Naboo plains", x = -1500, y = 3500, minTier = 1 },
		{ zone = "corellia", label = "the Corellian wilds", x = -2500, y = -1500, minTier = 1 },
		{ zone = "rori", label = "the Rori hills", x = -1500, y = 2500, minTier = 1 },
		{ zone = "talus", label = "the Talus lowlands", x = 1500, y = 500, minTier = 1 },
		{ zone = "dantooine", label = "the Dantooine plains", x = -2000, y = -2000, minTier = 2 },
		{ zone = "dathomir", label = "the Dathomir wilds", x = -1500, y = 1500, minTier = 2 },
		{ zone = "lok", label = "the Lok wastes", x = -1500, y = 3000, minTier = 2 },
		{ zone = "endor", label = "the Endor forest", x = 1500, y = 1500, minTier = 3 },
		{ zone = "yavin4", label = "the Yavin 4 jungle", x = -2500, y = -2500, minTier = 3 },
	},
}

registerScreenPlay("AmbushHunts", true)

-----------------------------------------------------------------------------------------------
-- state (shared memory, keyed by slot)
-----------------------------------------------------------------------------------------------
function AmbushHunts:key(slot, name)
	return "AmbushHunts:" .. slot .. ":" .. name
end

function AmbushHunts:getNumber(slot, name)
	return readData(self:key(slot, name))
end

function AmbushHunts:setNumber(slot, name, value)
	writeData(self:key(slot, name), value)
end

function AmbushHunts:getText(slot, name)
	return readStringData(self:key(slot, name)) or ""
end

function AmbushHunts:setText(slot, name, value)
	writeStringData(self:key(slot, name), (string.gsub(value, "%%", "")))
end

function AmbushHunts:slotOf(pQuarry)
	local id = SceneObject(pQuarry):getObjectID()

	for slot = 1, #self.slots do
		if (self:getNumber(slot, "id") == id) then
			return slot
		end
	end

	return nil
end

-----------------------------------------------------------------------------------------------
-- who is a hunter, who is hidden
-----------------------------------------------------------------------------------------------
function AmbushHunts:isScout(pPlayer)
	return CreatureObject(pPlayer):hasSkill(self.scoutSkill)
end

-- prone, Mask Scent on, and a Scout or Ranger
function AmbushHunts:isHidden(pPlayer)
	return self:isScout(pPlayer) and CreatureObject(pPlayer):getPosture() == PRONE and CreatureObject(pPlayer):hasState(self.maskScentState) == 1
end

-----------------------------------------------------------------------------------------------
-- start and the maintain loop
-----------------------------------------------------------------------------------------------
function AmbushHunts:start()
	if (not isCustomContentEnabled("AmbushHunts")) then
		return
	end

	-- first quarry go up a little apart, from maintain() only
	for slot = 1, #self.slots do
		self:setNumber(slot, "nextPost", getTimestamp() + (slot - 1) * 15)
	end

	createEvent(self.maintainMilliseconds, "AmbushHunts", "maintain", nil, "")
	createEvent(self.watchMilliseconds, "AmbushHunts", "watch", nil, "")
end

function AmbushHunts:freePlaces(slot)
	local tier = self.slots[slot]
	local taken = {}

	for other = 1, #self.slots do
		if (other ~= slot and self:getNumber(other, "id") ~= 0) then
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

function AmbushHunts:post(slot)
	local tier = self.slots[slot]
	local def = self.tiers[tier]
	local choices = self:freePlaces(slot)

	while (#choices > 0) do
		local place = table.remove(choices, getRandomNumber(1, #choices))
		local point = getSpawnPoint(place.zone, place.x, place.y, self.areaMinRadius, self.areaMaxRadius)

		if (point ~= nil) then
			local pQuarry = spawnMobile(place.zone, def.template, 0, point[1], point[2], point[3], getRandomNumber(0, 359), 0)

			if (pQuarry ~= nil) then
				local base = SceneObject(pQuarry):getDisplayedName()

				SceneObject(pQuarry):setCustomObjectName(def.colour .. base .. " \\#ffffff[Ambush Hunt]")

				self:setNumber(slot, "id", SceneObject(pQuarry):getObjectID())
				self:setText(slot, "zone", place.zone)
				self:setText(slot, "label", place.label)
				self:setNumber(slot, "engaged", 0)
				self:setText(slot, "ambushers", "")
				self:setNumber(slot, "expires", getTimestamp() + self.moveOnSeconds)

				createObserver(DAMAGERECEIVED, "AmbushHunts", "onStruck", pQuarry)
				createObserver(OBJECTDESTRUCTION, "AmbushHunts", "onKilled", pQuarry)

				printf("AmbushHunts: %s is out in %s (%s)\n", base, place.label, place.zone)

				return true
			end
		end
	end

	self:setNumber(slot, "nextPost", getTimestamp() + 60)

	return false
end

function AmbushHunts:clearSlot(slot, delaySeconds)
	self:setNumber(slot, "id", 0)
	self:setNumber(slot, "engaged", 0)
	self:setText(slot, "ambushers", "")
	self:setNumber(slot, "nextPost", getTimestamp() + math.floor(delaySeconds * seasonEffect("huntRespawn", 1)))
end

function AmbushHunts:maintain()
	local now = getTimestamp()

	for slot = 1, #self.slots do
		local id = self:getNumber(slot, "id")

		if (id ~= 0) then
			local pQuarry = getSceneObject(id)

			if (pQuarry == nil) then
				self:clearSlot(slot, self.respawnAfterSpookSeconds)
			elseif (now >= self:getNumber(slot, "expires") and self:getNumber(slot, "engaged") == 0 and not CreatureObject(pQuarry):isInCombat()) then
				-- nobody found it: it moves on and turns up somewhere else
				SceneObject(pQuarry):destroyObjectFromWorld()
				self:clearSlot(slot, 0)
			end
		elseif (now >= self:getNumber(slot, "nextPost")) then
			self:post(slot)
		end
	end

	createEvent(self.maintainMilliseconds, "AmbushHunts", "maintain", nil, "")
end

-----------------------------------------------------------------------------------------------
-- watching: spook, and tracks for Scouts
-----------------------------------------------------------------------------------------------
local COMPASS = { "east", "north-east", "north", "north-west", "west", "south-west", "south", "south-east" }

function AmbushHunts:direction(fromX, fromY, toX, toY)
	local angle = math.atan(toY - fromY, toX - fromX)
	local index = math.floor((angle / (math.pi / 4)) + 0.5) % 8

	return COMPASS[index + 1]
end

function AmbushHunts:watch()
	local now = getTimestamp()

	for slot = 1, #self.slots do
		local pQuarry = nil
		local id = self:getNumber(slot, "id")

		if (id ~= 0) then
			pQuarry = getSceneObject(id)
		end

		if (pQuarry ~= nil and not CreatureObject(pQuarry):isDead()) then
			self:watchQuarry(slot, pQuarry, now)
		end
	end

	createEvent(self.watchMilliseconds, "AmbushHunts", "watch", nil, "")
end

function AmbushHunts:watchQuarry(slot, pQuarry, now)
	local players = SceneObject(pQuarry):getPlayersInRange(self.hintRadius)

	if (players == nil) then
		return
	end

	local engaged = self:getNumber(slot, "engaged") == 1 or CreatureObject(pQuarry):isInCombat()
	local qx, qy = SceneObject(pQuarry):getWorldPositionX(), SceneObject(pQuarry):getWorldPositionY()

	for i = 1, #players do
		local pPlayer = players[i]

		if (pPlayer ~= nil and not CreatureObject(pPlayer):isDead()) then
			local distance = SceneObject(pQuarry):getDistanceTo(pPlayer)
			local hidden = self:isHidden(pPlayer)

			if (not engaged and not hidden and distance <= self.spookRadius) then
				self:spook(slot, pQuarry)

				return
			end

			if (not engaged and not hidden and self:isScout(pPlayer)) then
				self:giveTracks(slot, pQuarry, pPlayer, qx, qy, now)
			end
		end
	end
end

function AmbushHunts:giveTracks(slot, pQuarry, pPlayer, qx, qy, now)
	local key = SceneObject(pPlayer):getObjectID() .. ":ambushHint:" .. slot
	local last = readData(key)

	if (last ~= 0 and now - last < self.hintRepeatSeconds) then
		return
	end

	writeData(key, now)

	local px, py = SceneObject(pPlayer):getWorldPositionX(), SceneObject(pPlayer):getWorldPositionY()
	local name = SceneObject(pQuarry):getDisplayedName()

	CreatureObject(pPlayer):sendSystemMessage("You find fresh tracks. Something big has been this way, and it leads " .. self:direction(px, py, qx, qy)
		.. ". Stay low and mask your scent: it won't let anyone it can see get close.")
end

function AmbushHunts:spook(slot, pQuarry)
	local name = SceneObject(pQuarry):getDisplayedName()
	local players = SceneObject(pQuarry):getPlayersInRange(80)

	if (players ~= nil) then
		for i = 1, #players do
			CreatureObject(players[i]):sendSystemMessage("Something large catches sight of you and bolts into the wilds.")
		end
	end

	SceneObject(pQuarry):destroyObjectFromWorld()
	self:clearSlot(slot, self.respawnAfterSpookSeconds)
end

-----------------------------------------------------------------------------------------------
-- the ambush and the kill
-----------------------------------------------------------------------------------------------
function AmbushHunts:addAmbusher(slot, pPlayer)
	local id = tostring(SceneObject(pPlayer):getObjectID())
	local list = self:getText(slot, "ambushers")

	for existing in string.gmatch(list, "[^,]+") do
		if (existing == id) then
			return false
		end
	end

	self:setText(slot, "ambushers", list == "" and id or (list .. "," .. id))

	return true
end

function AmbushHunts:onStruck(pQuarry, pAttacker, damage)
	if (pQuarry == nil or pAttacker == nil or not SceneObject(pAttacker):isPlayerCreature()) then
		return 0
	end

	local slot = self:slotOf(pQuarry)

	if (slot == nil) then
		return 1
	end

	local hidden = self:isHidden(pAttacker)

	if (self:getNumber(slot, "engaged") == 1) then
		if (hidden) then
			self:addAmbusher(slot, pAttacker)
		end

		return 0
	end

	if (not hidden) then
		-- hit by someone it could see: it takes off
		self:spook(slot, pQuarry)

		return 1
	end

	-- set first: the bonus strike below hits this observer again
	self:setNumber(slot, "engaged", 1)
	self:addAmbusher(slot, pAttacker)

	local bonus = math.floor(CreatureObject(pQuarry):getMaxHAM(HEALTH) * self.ambushDamagePercent / 100)

	if (bonus > 0) then
		CreatureObject(pQuarry):inflictDamage(pAttacker, HEALTH, bonus, 0)
	end

	CreatureObject(pAttacker):sendSystemMessage("Ambush! You strike from hiding, and it has no chance to run.")

	return 0
end

function AmbushHunts:payAmbusher(pPlayer, tier)
	local pInventory = SceneObject(pPlayer):getSlottedObject("inventory")
	local rewards = {}

	if (pInventory == nil) then
		return 0
	end

	for index, entry in ipairs(self.tiers[tier].bonus) do
		-- a season can add rolls to the main (first) reward
		for _ = 1, entry.rolls + (index == 1 and seasonEffect("huntBonusRolls", 0) or 0) do
			if (entry.chance == nil or getRandomNumber(1, 100) <= entry.chance) then
				if (SceneObject(pInventory):isContainerFullRecursive()) then
					return #rewards
				end

				createLoot(pInventory, entry.group, entry.level, false)
				rewards[#rewards + 1] = entry.group
			end
		end
	end

	return #rewards
end

function AmbushHunts:onKilled(pQuarry, pKiller)
	if (pQuarry == nil) then
		return 1
	end

	local slot = self:slotOf(pQuarry)

	if (slot == nil) then
		return 1
	end

	if (self:getNumber(slot, "engaged") == 1) then
		local tier = self.slots[slot]

		for id in string.gmatch(self:getText(slot, "ambushers"), "[^,]+") do
			local pPlayer = getSceneObject(tonumber(id))

			if (pPlayer ~= nil and SceneObject(pPlayer):isPlayerCreature()) then
				local count = self:payAmbusher(pPlayer, tier)

				CreatureObject(pPlayer):sendSystemMessage("Your ambush paid off: " .. count .. " bonus item" .. (count == 1 and "" or "s") .. " from the kill.")
			end
		end
	end

	self:clearSlot(slot, self.respawnAfterKillSeconds)

	return 1
end
