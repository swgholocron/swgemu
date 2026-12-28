-- Dark Jedi Invasions.
--
-- Every few hours the Dark Jedi march on a town. The galaxy gets a warning two minutes ahead, then three waves attack the
-- town (a new wave every four minutes, sooner when the last one is wiped out), the third with a leader. The defenders have
-- twenty-five minutes from the first wave to destroy every attacker.
--   Held:  every Dark Jedi dead in time. Everyone who helped is paid, pooled: each kill gives a point to every player who
--          damaged it (wave 3 kills count double, the leader five), and everyone with three points or more is paid credits
--          scaled by the town's difficulty plus bonus loot rolls (one, and another for every ten points, at most three).
--   Fallen: time runs out. The invaders withdraw and nobody is paid; the town is announced as overrun.
-- Three difficulties by town (low, middle, high level attackers). All Dark Jedi are aggressive, so they go for whoever is near.
--
-- Same rules as the other custom screenplays: state in shared memory, one maintain() loop does everything, a kill only
-- writes its own keys. Switch: CustomDarkJediInvasions in conf/config.lua. A Galactic Season can shorten the wait and raise
-- the pay (invasionDelay, invasionPay).

DarkJediInvasions = ScreenPlay:new {
	numberOfActs = 1,
	screenplayName = "DarkJediInvasions",

	maintainMilliseconds = 10 * 1000,

	firstInvasionSeconds = 20 * 60,
	waitMinSeconds = 3 * 60 * 60,
	waitMaxSeconds = 6 * 60 * 60,
	warningSeconds = 2 * 60,
	waveSeconds = 4 * 60,
	timeLimitSeconds = 25 * 60,

	spawnMinRadius = 30,
	spawnMaxRadius = 90,
	retrySeconds = 60,

	minPoints = 3,
	pointsPerExtraRoll = 10,
	maxRolls = 3,
	leaderPoints = 5,
	lastWavePoints = 2,

	tiers = {
		[1] = { title = "scattered raiders", credits = 60000, loot = { group = "tiertwo", level = 140 },
			waves = {
				{ { "untrained_wielder_of_the_dark_side", 4 } },
				{ { "untrained_wielder_of_the_dark_side", 3 }, { "force_crystal_hunter", 3 } },
				{ { "force_crystal_hunter", 3 }, { "dark_adept", 2 } },
			},
			leader = "dark_adept" },
		[2] = { title = "a Dark Jedi war band", credits = 180000, loot = { group = "tierthree", level = 220 },
			waves = {
				{ { "dark_adept", 4 } },
				{ { "dark_adept", 3 }, { "dark_jedi_knight", 2 } },
				{ { "dark_jedi_knight", 3 }, { "som_dark_jedi_minion_8", 1 } },
			},
			leader = "dark_jedi_master" },
		[3] = { title = "a Dark Jedi host", credits = 420000, loot = { group = "tierdiamond", level = 290 },
			extra = { group = "eliteWeaponsNamed", level = 290, chance = 40 },
			waves = {
				{ { "dark_jedi_knight", 4 } },
				{ { "dark_jedi_master", 2 }, { "som_dark_jedi_minion_8", 2 } },
				{ { "som_dark_jedi_minion_3", 1 }, { "som_dark_jedi_minion_4", 1 }, { "dark_jedi_master", 2 } },
			},
			leader = "som_dark_jedi_minion_7" },
	},

	towns = {
		{ zone = "tatooine", label = "Anchorhead", x = 40, y = -5350, tier = 1 },
		{ zone = "rori", label = "Narmle", x = -5300, y = -2200, tier = 1 },
		{ zone = "talus", label = "Dearic", x = 699, y = -3061, tier = 1 },
		{ zone = "dantooine", label = "the Mining Outpost", x = -636, y = 2480, tier = 1 },
		{ zone = "tatooine", label = "Bestine", x = -1290, y = -3590, tier = 2 },
		{ zone = "naboo", label = "Theed", x = -4795, y = 4238, tier = 2 },
		{ zone = "naboo", label = "Keren", x = 1567, y = 2858, tier = 2 },
		{ zone = "corellia", label = "Coronet", x = -137, y = -4723, tier = 2 },
		{ zone = "corellia", label = "Tyrena", x = -5140, y = -2350, tier = 2 },
		{ zone = "rori", label = "Restuss", x = 5213, y = 5810, tier = 2 },
		{ zone = "tatooine", label = "Mos Eisley", x = 3433, y = -4658, tier = 3 },
		{ zone = "tatooine", label = "Mos Espa", x = -2830, y = 2100, tier = 3 },
		{ zone = "corellia", label = "Kor Vella", x = -3135, y = 2894, tier = 3 },
		{ zone = "talus", label = "Nashal", x = 4314, y = 5431, tier = 3 },
	},
}

registerScreenPlay("DarkJediInvasions", true)

local PHASE_IDLE, PHASE_WARNING, PHASE_ACTIVE = 0, 1, 2

-----------------------------------------------------------------------------------------------
-- state (shared memory)
-----------------------------------------------------------------------------------------------
function DarkJediInvasions:key(name)
	return "DarkJediInvasions:" .. name
end

function DarkJediInvasions:getNumber(name)
	return readData(self:key(name))
end

function DarkJediInvasions:setNumber(name, value)
	writeData(self:key(name), value)
end

function DarkJediInvasions:getText(name)
	return readStringData(self:key(name)) or ""
end

function DarkJediInvasions:setText(name, value)
	writeStringData(self:key(name), (string.gsub(value, "%%", "")))
end

function DarkJediInvasions:memberKey(id, name)
	return "DarkJediInvasions:member:" .. id .. ":" .. name
end

function DarkJediInvasions:capitalise(text)
	return string.upper(string.sub(text, 1, 1)) .. string.sub(text, 2)
end

-----------------------------------------------------------------------------------------------
-- loop
-----------------------------------------------------------------------------------------------
function DarkJediInvasions:start()
	if (not isCustomContentEnabled("DarkJediInvasions")) then
		return
	end

	self:setNumber("phase", PHASE_IDLE)
	self:setNumber("nextStart", getTimestamp() + self.firstInvasionSeconds)

	createEvent(self.maintainMilliseconds, "DarkJediInvasions", "maintain", nil, "")
end

function DarkJediInvasions:maintain()
	local now = getTimestamp()
	local phase = self:getNumber("phase")

	if (phase == PHASE_IDLE) then
		if (now >= self:getNumber("nextStart")) then
			self:warn(now)
		end
	elseif (phase == PHASE_WARNING) then
		if (now >= self:getNumber("attackAt")) then
			self:attack(now)
		end
	elseif (phase == PHASE_ACTIVE) then
		self:tend(now)
	end

	createEvent(self.maintainMilliseconds, "DarkJediInvasions", "maintain", nil, "")
end

function DarkJediInvasions:chooseTown()
	local list = {}

	for _, town in ipairs(self.towns) do
		if (isZoneEnabled(town.zone)) then
			list[#list + 1] = town
		end
	end

	if (#list == 0) then
		return nil
	end

	return list[getRandomNumber(1, #list)]
end

function DarkJediInvasions:scheduleNext(now)
	local wait = getRandomNumber(self.waitMinSeconds, self.waitMaxSeconds)

	self:setNumber("nextStart", now + math.floor(wait * seasonEffect("invasionDelay", 1)))
	self:setNumber("phase", PHASE_IDLE)
end

function DarkJediInvasions:warn(now)
	local town = self:chooseTown()

	if (town == nil) then
		self:setNumber("nextStart", now + self.retrySeconds)
		return
	end

	self:setText("zone", town.zone)
	self:setText("label", town.label)
	self:setNumber("x", town.x)
	self:setNumber("y", town.y)
	self:setNumber("tier", town.tier)
	self:setNumber("attackAt", now + self.warningSeconds)
	self:setNumber("phase", PHASE_WARNING)

	broadcastToGalaxy(nil, "\\#ff6666 WARNING: the Dark Jedi are marching on " .. town.label .. " (" .. self:capitalise(town.zone) .. ")! "
		.. self:capitalise(self.tiers[town.tier].title) .. " will attack in " .. math.floor(self.warningSeconds / 60) .. " minutes. Defend the town!")
	printf("DarkJediInvasions: warning, %s on %s (tier %d)\n", town.label, town.zone, town.tier)

	-- a temporary map marker for everyone, taken away when the invasion ends (held, overrun or called off)
	setEventWaypoint(1, town.zone, "Dark Jedi invasion: " .. town.label, town.x, town.y)
end

function DarkJediInvasions:attack(now)
	self:setText("members", "")
	self:setNumber("wave", 0)
	self:setNumber("startedAt", now)
	self:setNumber("phase", PHASE_ACTIVE)

	if (not self:spawnWave(1, now)) then
		-- nothing could be placed: call the whole thing off quietly
		broadcastToGalaxy(nil, "\\#66ff66 The Dark Jedi turned back from " .. self:getText("label") .. ".")
		self:finish(now)
		return
	end

	broadcastToGalaxy(nil, "\\#ff6666 The Dark Jedi are attacking " .. self:getText("label") .. " (" .. self:capitalise(self:getText("zone")) .. ")! Wave 1 has arrived.")
end

-- Spawns a wave around the town; returns false if nothing at all could be placed
function DarkJediInvasions:spawnWave(wave, now)
	local def = self.tiers[self:getNumber("tier")]
	local zone = self:getText("zone")
	local cx, cy = self:getNumber("x"), self:getNumber("y")
	local list = {}
	local weight = wave == 3 and self.lastWavePoints or 1

	for _, entry in ipairs(def.waves[wave]) do
		for _ = 1, entry[2] do
			list[#list + 1] = { template = entry[1], weight = weight }
		end
	end

	if (wave == 3) then
		list[#list + 1] = { template = def.leader, weight = self.leaderPoints }
	end

	local members = self:getText("members")
	local made = 0

	for _, member in ipairs(list) do
		local point = getSpawnPoint(zone, cx, cy, self.spawnMinRadius, self.spawnMaxRadius, true)

		if (point ~= nil) then
			local pMember = spawnMobile(zone, member.template, 0, point[1], point[2], point[3], getRandomNumber(0, 359), 0)

			if (pMember ~= nil) then
				local id = SceneObject(pMember):getObjectID()

				writeData(self:memberKey(id, "weight"), member.weight)
				createObserver(OBJECTDESTRUCTION, "DarkJediInvasions", "memberKilled", pMember)

				members = members == "" and tostring(id) or (members .. "," .. id)
				made = made + 1
			end
		end
	end

	if (made == 0) then
		return false
	end

	self:setText("members", members)
	self:setNumber("wave", wave)
	self:setNumber("waveAt", now)

	return true
end

function DarkJediInvasions:living()
	local alive = {}

	for id in string.gmatch(self:getText("members"), "[^,]+") do
		local pMember = getSceneObject(tonumber(id))

		if (pMember ~= nil and readData(self:memberKey(id, "dead")) == 0 and not CreatureObject(pMember):isDead()) then
			alive[#alive + 1] = pMember
		end
	end

	return alive
end

function DarkJediInvasions:tend(now)
	local alive = self:living()
	local wave = self:getNumber("wave")

	if (now >= self:getNumber("startedAt") + self.timeLimitSeconds) then
		self:fallen(alive, now)
	elseif (wave >= 3 and #alive == 0) then
		self:held(now)
	elseif (wave < 3 and (#alive == 0 or now >= self:getNumber("waveAt") + self.waveSeconds)) then
		if (self:spawnWave(wave + 1, now)) then
			local last = wave + 1 == 3
			broadcastToGalaxy(nil, "\\#ff6666 Wave " .. (wave + 1) .. " has reached " .. self:getText("label") .. (last and " and their leader has come with it!" or "!"))
		else
			self:setNumber("waveAt", now - self.waveSeconds + self.retrySeconds)
		end
	end
end

function DarkJediInvasions:finish(now)
	clearEventWaypoint(1)

	for id in string.gmatch(self:getText("members"), "[^,]+") do
		deleteData(self:memberKey(id, "weight"))
		deleteData(self:memberKey(id, "dead"))
		deleteStringData(self:memberKey(id, "dealers"))
	end

	self:setText("members", "")
	self:scheduleNext(now)
end

function DarkJediInvasions:fallen(alive, now)
	for _, pMember in ipairs(alive) do
		SceneObject(pMember):destroyObjectFromWorld()
	end

	broadcastToGalaxy(nil, "\\#ff6666 " .. self:capitalise(self:getText("label")) .. " has been overrun. The Dark Jedi withdraw with their spoils.")
	self:finish(now)
end

-----------------------------------------------------------------------------------------------
-- kills and rewards
-----------------------------------------------------------------------------------------------
function DarkJediInvasions:memberKilled(pMember, pKiller)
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

function DarkJediInvasions:pointsFor()
	local points, order = {}, {}

	for id in string.gmatch(self:getText("members"), "[^,]+") do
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

function DarkJediInvasions:held(now)
	local tier = self:getNumber("tier")
	local points, order = self:pointsFor()
	local paid = {}

	for _, playerId in ipairs(order) do
		if (points[playerId] >= self.minPoints) then
			local pPlayer = getSceneObject(tonumber(playerId))

			if (pPlayer ~= nil and SceneObject(pPlayer):isPlayerCreature()) then
				self:pay(pPlayer, tier, points[playerId])
				paid[#paid + 1] = CreatureObject(pPlayer):getFirstName()
			end
		end
	end

	local where = self:getText("label") .. " (" .. self:capitalise(self:getText("zone")) .. ")"

	if (#paid > 0) then
		broadcastToGalaxy(nil, "\\#66ff66 " .. self:capitalise(where) .. " has held! The Dark Jedi are broken. Defenders: " .. table.concat(paid, ", ") .. ".")
	else
		broadcastToGalaxy(nil, "\\#66ff66 " .. self:capitalise(where) .. " has held! The Dark Jedi are broken.")
	end

	self:finish(now)
end

function DarkJediInvasions:rollsFor(points)
	return math.min(1 + math.floor(points / self.pointsPerExtraRoll), self.maxRolls)
end

function DarkJediInvasions:pay(pPlayer, tier, points)
	local def = self.tiers[tier]
	local credits = math.floor(def.credits * seasonEffect("invasionPay", 1))
	local pInventory = SceneObject(pPlayer):getSlottedObject("inventory")
	local got = 0

	CreatureObject(pPlayer):addCashCredits(credits, true)

	if (pInventory ~= nil) then
		for _ = 1, self:rollsFor(points) do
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

	CreatureObject(pPlayer):sendSystemMessage("The town has held. Your share: " .. credits .. " credits and " .. got .. " bonus item" .. (got == 1 and "" or "s")
		.. " (" .. points .. " points).")
end
