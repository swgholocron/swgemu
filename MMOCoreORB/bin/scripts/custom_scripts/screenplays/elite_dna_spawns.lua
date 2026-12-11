-- Elite DNA creatures (see tools/elite_dna_creatures.py): one of each, placed in high-level wilds away from starting
-- cities and newbie areas. Each wanders 200 m around its spawn (AiAgent::generatePatrol) and comes back a random
-- 15 minutes to 2 hours after it dies. Flip this to false to turn them all off.
ELITE_DNA_SPAWNS_ENABLED = true

elite_dna_spawns = ScreenPlay:new {
	numberOfActs = 1,

	respawnMin = 15 * 60,
	respawnMax = 2 * 60 * 60,

	-- { template, planet, x, y }
	spawns = {
		{"elite_dna_rancor", "dathomir", -5000, -6000},
		{"elite_dna_kimogila", "lok", 4185, 72},
		{"elite_dna_graul", "dantooine", -4980, 5030},
		{"elite_dna_sharnaff", "corellia", 4500, 400},
		{"elite_dna_torton", "rori", -500, -500},
		{"elite_dna_dewback", "tatooine", -7127, 1408},
		{"elite_dna_bocatt", "tatooine", 2450, 6570},
		{"elite_dna_narglatch", "naboo", -4279, -6576},
		{"elite_dna_woolamander", "yavin4", 600, -700},
		{"elite_dna_kliknik", "yavin4", 5000, 3000},
		{"elite_dna_vesp", "lok", -7008, 0},
		{"elite_dna_kusak", "lok", -5280, 4544},
		{"elite_dna_bolle_bol", "endor", -5500, -5000},
	},
}

registerScreenPlay("elite_dna_spawns", true)

function elite_dna_spawns:start()
	if (not ELITE_DNA_SPAWNS_ENABLED) then
		return
	end

	local spawned = 0

	for i = 1, #self.spawns, 1 do
		if (self:spawnElite(i)) then
			spawned = spawned + 1
		end
	end

	Logger:log("Elite DNA creatures: spawned " .. spawned .. " of " .. #self.spawns, LT_INFO)
end

function elite_dna_spawns:spawnElite(index)
	local s = self.spawns[index]

	if (s == nil or not isZoneEnabled(s[2])) then
		return false
	end

	local z = getWorldFloor(s[3], s[4], s[2])
	local pMobile = spawnMobile(s[2], s[1], 0, s[3], z, s[4], getRandomNumber(0, 359), 0)

	if (pMobile == nil) then
		Logger:log("Elite DNA creatures: could not spawn " .. s[1] .. " on " .. s[2], LT_ERROR)
		return false
	end

	createObserver(OBJECTDESTRUCTION, "elite_dna_spawns", "notifyEliteDead", pMobile)
	writeData(SceneObject(pMobile):getObjectID() .. ":eliteDnaSpawn", index)

	return true
end

function elite_dna_spawns:notifyEliteDead(pMobile, pKiller)
	if (pMobile == nil) then
		return 1
	end

	local key = SceneObject(pMobile):getObjectID() .. ":eliteDnaSpawn"
	local index = readData(key)
	deleteData(key)

	if (index == 0) then
		return 1
	end

	local delay = getRandomNumber(self.respawnMin, self.respawnMax) * 1000
	createEvent(delay, "elite_dna_spawns", "respawnElite", nil, tostring(index))

	return 1
end

function elite_dna_spawns:respawnElite(pNil, indexString)
	self:spawnElite(tonumber(indexString))
end
