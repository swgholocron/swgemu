-- Darklighter estate (Tatooine): a locked chest guarded by four Forsaken Force Drifters standing at the corners of a
-- square around it. When all four are dead a Forsaken Force Drifter Leader (25% tougher) appears; when the leader dies
-- the chest unlocks, and one player can open it for the World Boss Crate loot. The whole thing resets after a while.
--
-- Drifters and the leader scale with the players in their fight: setLevel() scales an agent's health and damage by
-- newLevel / baseLevel, so the loop below only moves the level.
darklighter_estate = ScreenPlay:new {
	numberOfActs = 1,
	planet = "tatooine",
	chestX = -697,
	chestZ = 8,
	chestY = -6723,
	chestTemplate = "object/tangible/container/general/tech_chest.iff",
	cornerOffset = 7,          -- guards stand this far from the chest on each axis (a square around it)
	guardLevel = 200,
	leaderLevel = 250,
	resetMs = 20 * 60 * 1000,  -- after the leader dies the chest stays open this long, then the encounter resets
	tickMs = 4000,
	fightRange = 50,
	-- health and damage are multiplied by 1 + stepPerPlayer * (players - 1), up to maxMultiplier
	stepPerPlayer = 0.25,
	maxMultiplier = 2.0,
	-- drifters walking around the grounds
	centerX = -706,
	centerY = -6714,
	patrollerCount = 11,
	patrolRingMin = 25,        -- they start between this and patrolRingMax from the center
	patrolRingMax = 90,
	patrolRadius = 15,         -- and wander this far from where they started
	patrolEveryMs = 25000,
	patrolRespawnMs = 10 * 60 * 1000
}

registerScreenPlay("darklighter_estate", true)

local STATE_KEY = "darklighter_estate:state"   -- 0 guarded, 1 leader up, 2 unlocked, 3 looted
local GUARDS_KEY = "darklighter_estate:guardsLeft"
local CHEST_KEY = "darklighter_estate:chestId"

function darklighter_estate:start()
	if (not isZoneEnabled(self.planet)) then
		return
	end

	self:reset()

	for i = 1, self.patrollerCount do
		self:spawnPatroller(i)
	end
end

-- a drifter that walks a small area around its post; it comes back 10 minutes after it dies
function darklighter_estate:spawnPatroller(slot)
	local angle = math.rad((slot - 1) * (360 / self.patrollerCount) + getRandomNumber(-10, 10))
	local dist = getRandomNumber(self.patrolRingMin, self.patrolRingMax)
	local x = self.centerX + math.cos(angle) * dist
	local y = self.centerY + math.sin(angle) * dist

	local pFighter = self:spawnFighter("estate_force_drifter", self.guardLevel, x, y, "patrollerKilled")

	if (pFighter == nil) then
		return
	end

	local id = SceneObject(pFighter):getObjectID()
	writeData(id .. ":estate:slot", slot)
	writeData(id .. ":estate:homeX", x)
	writeData(id .. ":estate:homeY", y)

	createEvent(getRandomNumber(2000, self.patrolEveryMs), "darklighter_estate", "patrolStep", pFighter, "")
end

function darklighter_estate:patrolStep(pFighter)
	if (pFighter == nil or not SceneObject(pFighter):isCreatureObject() or CreatureObject(pFighter):isDead()) then
		return
	end

	if (not CreatureObject(pFighter):isInCombat()) then
		local id = SceneObject(pFighter):getObjectID()
		local x = readData(id .. ":estate:homeX") + getRandomNumber(-self.patrolRadius, self.patrolRadius)
		local y = readData(id .. ":estate:homeY") + getRandomNumber(-self.patrolRadius, self.patrolRadius)

		AiAgent(pFighter):clearPatrolPoints()
		AiAgent(pFighter):addPatrolPoint(x, getTerrainHeight(pFighter, x, y), y, 0)
		AiAgent(pFighter):setMovementState(AI_PATROLLING)
	end

	createEvent(self.patrolEveryMs + getRandomNumber(0, 10000), "darklighter_estate", "patrolStep", pFighter, "")
end

function darklighter_estate:patrollerKilled(pFighter, pKiller)
	createEvent(self.patrolRespawnMs, "darklighter_estate", "respawnPatroller", nil, tostring(readData(SceneObject(pFighter):getObjectID() .. ":estate:slot")))
	return 1
end

function darklighter_estate:respawnPatroller(pNothing, args)
	self:spawnPatroller(tonumber(args))
end

function darklighter_estate:reset()
	-- remove the old chest if there is one
	local oldId = readData(CHEST_KEY)

	if (oldId ~= nil and oldId ~= 0) then
		local pOld = getSceneObject(oldId)

		if (pOld ~= nil) then
			SceneObject(pOld):destroyObjectFromWorld()
		end
	end

	local pChest = spawnSceneObject(self.planet, self.chestTemplate, self.chestX, self.chestZ, self.chestY, 0, 0)

	if (pChest ~= nil) then
		SceneObject(pChest):setObjectMenuComponent("DarklighterChestMenuComponent")
		SceneObject(pChest):setCustomObjectName("Locked Chest")
		writeData(CHEST_KEY, SceneObject(pChest):getObjectID())
	else
		printf("darklighter_estate: could not place the chest\n")
	end

	writeData(STATE_KEY, 0)
	writeData(GUARDS_KEY, 4)

	local d = self.cornerOffset
	local corners = { { d, d }, { d, -d }, { -d, d }, { -d, -d } }

	for _, c in ipairs(corners) do
		self:spawnFighter("estate_force_drifter", self.guardLevel, self.chestX + c[1], self.chestY + c[2], "guardKilled", true)
	end
end

function darklighter_estate:spawnFighter(template, baseLevel, x, y, onKill, faceChest)
	local pFighter = spawnMobile(self.planet, template, 0, x, 0, y, getRandomNumber(0, 359), 0)

	if (pFighter == nil) then
		printf("darklighter_estate: could not spawn %s at %d %d\n", template, x, y)
		return nil
	end

	SceneObject(pFighter):teleport(x, getTerrainHeight(pFighter, x, y), y, 0)

	if (faceChest) then
		local pChest = getSceneObject(readData(CHEST_KEY))

		if (pChest ~= nil) then
			SceneObject(pFighter):faceObject(pChest, true)
		end
	end

	local id = SceneObject(pFighter):getObjectID()
	writeData(id .. ":estate:level", baseLevel)
	writeData(id .. ":estate:base", baseLevel)

	createObserver(OBJECTDESTRUCTION, "darklighter_estate", onKill, pFighter)
	createEvent(self.tickMs, "darklighter_estate", "tick", pFighter, "")

	return pFighter
end

function darklighter_estate:guardKilled(pGuard, pKiller)
	local left = readData(GUARDS_KEY) - 1
	writeData(GUARDS_KEY, left)

	if (left <= 0 and readData(STATE_KEY) == 0) then
		writeData(STATE_KEY, 1)
		self:spawnFighter("estate_force_drifter_leader", self.leaderLevel, self.chestX, self.chestY - 6, "leaderKilled")
	end

	return 1
end

function darklighter_estate:leaderKilled(pLeader, pKiller)
	writeData(STATE_KEY, 2)

	local pChest = getSceneObject(readData(CHEST_KEY))

	if (pChest ~= nil) then
		SceneObject(pChest):setCustomObjectName("Unlocked Chest")
	end

	createEvent(self.resetMs, "darklighter_estate", "resetEvent", nil, "")

	return 1
end

function darklighter_estate:resetEvent(pNothing, args)
	self:reset()
end

-- one player opens the unlocked chest and gets the World Boss Crate loot in their inventory
function darklighter_estate:openChest(pChest, pPlayer)
	local state = readData(STATE_KEY)

	if (state ~= 2) then
		if (state == 3) then
			CreatureObject(pPlayer):sendSystemMessage("The chest is empty.")
		else
			CreatureObject(pPlayer):sendSystemMessage("The chest is locked. Its guardians still stand.")
		end

		return
	end

	local pInventory = SceneObject(pPlayer):getSlottedObject("inventory")

	if (pInventory == nil) then
		return
	end

	if (SceneObject(pInventory):isContainerFullRecursive()) then
		CreatureObject(pPlayer):sendSystemMessage("Your inventory is full. Make some room and try again.")
		return
	end

	writeData(STATE_KEY, 3)

	-- the same rolls as the World Boss Crate (boss_loot_crates.lua)
	for i = 1, 6 do
		createLoot(pInventory, "lootcollectiontierdiamond", 300, false)
	end

	for _, group in ipairs({ "clothing_attachments", "armor_attachments", "power_crystals", "tiertwo", "tierthree", "tierone", "tierdiamond" }) do
		createLoot(pInventory, group, 300, false)
	end

	-- plus one guaranteed roll of the Jedi Reliquary
	createLoot(pInventory, "jedi_reliquary", 300, false)

	SceneObject(pChest):setCustomObjectName("Empty Chest")
	CreatureObject(pPlayer):sendSystemMessage("You take the loot from the chest.")
	CreatureObject(pPlayer):playEffect("clienteffect/level_granted.cef", "")
end

-- every few seconds: count the players in this fighter's fight and set its level to match
function darklighter_estate:tick(pFighter)
	if (pFighter == nil or not SceneObject(pFighter):isCreatureObject() or CreatureObject(pFighter):isDead()) then
		return
	end

	local id = SceneObject(pFighter):getObjectID()
	local players = 0

	if (CreatureObject(pFighter):isInCombat()) then
		local near = SceneObject(pFighter):getPlayersInRange(self.fightRange)

		if (near ~= nil) then
			for i = 1, #near do
				local pPlayer = near[i]

				if (pPlayer ~= nil and CreatureObject(pPlayer):isInCombat() and not CreatureObject(pPlayer):isDead()) then
					players = players + 1
				end
			end
		end
	end

	local multiplier = 1.0

	if (players > 1) then
		multiplier = math.min(self.maxMultiplier, 1 + self.stepPerPlayer * (players - 1))
	end

	local level = math.floor(readData(id .. ":estate:base") * multiplier)

	if (level ~= readData(id .. ":estate:level")) then
		AiAgent(pFighter):setLevel(level)
		writeData(id .. ":estate:level", level)
	end

	createEvent(self.tickMs, "darklighter_estate", "tick", pFighter, "")
end

DarklighterChestMenuComponent = { }

function DarklighterChestMenuComponent:fillObjectMenuResponse(pChest, pMenuResponse, pPlayer)
	LuaObjectMenuResponse(pMenuResponse):addRadialMenuItem(20, 3, "Open Chest")
end

function DarklighterChestMenuComponent:handleObjectMenuSelect(pChest, pPlayer, selectedID)
	if (pChest == nil or pPlayer == nil or selectedID ~= 20) then
		return 0
	end

	if (not CreatureObject(pPlayer):isInRangeWithObject(pChest, 6)) then
		CreatureObject(pPlayer):sendSystemMessage("You are too far away.")
		return 0
	end

	darklighter_estate:openChest(pChest, pPlayer)
	return 0
end
