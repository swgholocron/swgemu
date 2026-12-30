-- Darklighter estate (Tatooine): Forsaken Force Drifters spread around the grounds, far enough apart that a player
-- fights one at a time unless they wander into the next one's area. They scale with the players in their fight:
-- setLevel() scales an agent's health and damage by newLevel / baseLevel, so the loop below only moves the level.
darklighter_estate = ScreenPlay:new {
	numberOfActs = 1,
	planet = "tatooine",
	centerX = -715,
	centerY = -6685,
	ringRadius = 90,
	drifters = 5,
	respawnMs = 10 * 60 * 1000,
	baseLevel = 200,
	tickMs = 4000,
	fightRange = 50,
	-- health and damage are multiplied by 1 + stepPerPlayer * (players - 1), up to maxMultiplier
	stepPerPlayer = 0.25,
	maxMultiplier = 2.0
}

registerScreenPlay("darklighter_estate", true)

function darklighter_estate:start()
	if (not isZoneEnabled(self.planet)) then
		return
	end

	for i = 0, self.drifters - 1 do
		local angle = math.rad(i * (360 / self.drifters))
		local x = self.centerX + math.cos(angle) * self.ringRadius
		local y = self.centerY + math.sin(angle) * self.ringRadius
		-- placed directly: the estate is a no-spawn area, which getSpawnPoint refuses
		self:spawnDrifter(x, 0, y)
	end
end

function darklighter_estate:spawnDrifter(x, z, y)
	local pDrifter = spawnMobile(self.planet, "estate_force_drifter", 0, x, z, y, getRandomNumber(0, 359), 0)

	if (pDrifter == nil) then
		printf("darklighter_estate: could not spawn a drifter at %d %d\n", x, y)
		return
	end

	SceneObject(pDrifter):teleport(x, getTerrainHeight(pDrifter, x, y), y, 0)
	z = SceneObject(pDrifter):getPositionZ()

	writeData(SceneObject(pDrifter):getObjectID() .. ":estate:x", x)
	writeData(SceneObject(pDrifter):getObjectID() .. ":estate:z", z)
	writeData(SceneObject(pDrifter):getObjectID() .. ":estate:y", y)
	writeData(SceneObject(pDrifter):getObjectID() .. ":estate:level", self.baseLevel)

	createObserver(OBJECTDESTRUCTION, "darklighter_estate", "drifterKilled", pDrifter)
	createEvent(self.tickMs, "darklighter_estate", "tick", pDrifter, "")
end

function darklighter_estate:drifterKilled(pDrifter, pKiller)
	local id = SceneObject(pDrifter):getObjectID()
	local x = readData(id .. ":estate:x")
	local z = readData(id .. ":estate:z")
	local y = readData(id .. ":estate:y")

	createEvent(self.respawnMs, "darklighter_estate", "respawn", nil, x .. "," .. z .. "," .. y)

	return 1
end

function darklighter_estate:respawn(pNothing, args)
	local x, z, y = string.match(args, "([%-%d%.]+),([%-%d%.]+),([%-%d%.]+)")

	if (x ~= nil) then
		self:spawnDrifter(tonumber(x), tonumber(z), tonumber(y))
	end
end

-- every few seconds: count the players in this drifter's fight and set its level to match
function darklighter_estate:tick(pDrifter)
	if (pDrifter == nil or not SceneObject(pDrifter):isCreatureObject() or CreatureObject(pDrifter):isDead()) then
		return
	end

	local id = SceneObject(pDrifter):getObjectID()
	local players = 0

	if (CreatureObject(pDrifter):isInCombat()) then
		local near = SceneObject(pDrifter):getPlayersInRange(self.fightRange)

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

	local level = math.floor(self.baseLevel * multiplier)

	-- only scale up while a fight is on; drop back to base when it ends
	if (level ~= readData(id .. ":estate:level")) then
		AiAgent(pDrifter):setLevel(level)
		writeData(id .. ":estate:level", level)
	end

	createEvent(self.tickMs, "darklighter_estate", "tick", pDrifter, "")
end
