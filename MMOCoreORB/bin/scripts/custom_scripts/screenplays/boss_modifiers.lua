-- Rotating boss modifiers.
--
-- Every time a world boss spawns it rolls one or two modifiers (see BossModifiers.mods). The modifiers show in the
-- boss's name, so players can read them on arrival and plan the fight. Nothing here needs engine or client changes.
--
-- Hook a boss in with one line right after it spawns:
--     BossModifiers:apply(pBoss)
--
-- Modifiers (all numbers are in BossModifiers.cfg):
--   Regenerating  heals a slice of its health every few seconds while it fights
--   Reflective    throws part of every hit back at the attacker
--   Summoner      calls reinforcements at 75%, 50% and 25% health
--   Scorching     burns every player standing close to it
--   Enraged       after a few minutes of combat it starts hitting everyone near it, harder and harder
--
-- Tick rule: one 5 second loop per boss handles regenerate, scorch and enrage; reflect and summon run off damage events.

BossModifiers = ScreenPlay:new {
	numberOfActs = 1,
	screenplayName = "BossModifiers",

	-- Players pay attention to colours in names, so the tag is yellow.
	tagColour = "\\#ffff00",

	cfg = {
		tickMs = 5000,

		-- chance of getting a second modifier on top of the first
		secondModifierChance = 35,

		regen = { percentPerTick = 1.0 },
		reflect = { percent = 8, maxPerHit = 4000 },
		scorch = { range = 14, percentOfMaxHealth = 2.5 },
		enrage = { afterSeconds = 180, range = 45, startPercent = 3, stepPercent = 1, maxPercent = 12 },
		summon = { thresholds = { 75, 50, 25 }, addsPerWave = 2, despawnAfterBossDeathMs = 120000 },
	},

	mods = {
		{ key = "regen", name = "Regenerating" },
		{ key = "reflect", name = "Reflective" },
		{ key = "summon", name = "Summoner" },
		{ key = "scorch", name = "Scorching" },
		{ key = "enrage", name = "Enraged" },
	},

	adds = { "som_dark_jedi_minion_3", "som_dark_jedi_minion_4", "som_dark_jedi_minion_8" },
}

registerScreenPlay("BossModifiers", false)

-----------------------------------------------------------------------------------------------
-- state helpers (all state lives in screenplay data keyed by the boss's object id)
-----------------------------------------------------------------------------------------------
function BossModifiers:key(pBoss, name)
	return SceneObject(pBoss):getObjectID() .. ":bossmod:" .. name
end

function BossModifiers:has(pBoss, modKey)
	return readData(self:key(pBoss, modKey)) == 1
end

function BossModifiers:isAlive(pBoss)
	return pBoss ~= nil and SceneObject(pBoss):isCreatureObject() and not CreatureObject(pBoss):isDead()
end

function BossModifiers:healthPercent(pBoss)
	local max = CreatureObject(pBoss):getMaxHAM(HEALTH)

	if (max <= 0) then
		return 100
	end

	return CreatureObject(pBoss):getHAM(HEALTH) * 100 / max
end

-- Picks `count` different modifiers. `roll` is a function(n) returning an integer 1..n, so tests can make it deterministic.
function BossModifiers:pick(count, roll)
	local pool = {}

	for i = 1, #self.mods do
		pool[i] = self.mods[i]
	end

	local picked = {}

	for _ = 1, math.min(count, #pool) do
		local index = roll(#pool)
		picked[#picked + 1] = pool[index]
		table.remove(pool, index)
	end

	return picked
end

-----------------------------------------------------------------------------------------------
-- entry point
-----------------------------------------------------------------------------------------------
-- A script error here must never stop a boss from spawning, so the hook is wrapped.
function BossModifiers:apply(pBoss, forcedKeys)
	local ok, result = pcall(self.applyUnsafe, self, pBoss, forcedKeys)

	if (not ok) then
		printf("BossModifiers: apply failed: %s\n", tostring(result))
		return nil
	end

	return result
end

function BossModifiers:applyUnsafe(pBoss, forcedKeys)
	if (not isCustomContentEnabled("BossModifiers")) then
		return nil
	end

	if (pBoss == nil) then
		return nil
	end

	local picked = {}

	if (forcedKeys ~= nil) then
		for _, wanted in ipairs(forcedKeys) do
			for _, mod in ipairs(self.mods) do
				if (mod.key == wanted) then
					picked[#picked + 1] = mod
				end
			end
		end
	else
		local count = 1

		if (getRandomNumber(1, 100) <= seasonEffect("bossSecondChance", self.cfg.secondModifierChance)) then
			count = 2
		end

		picked = self:pick(count, function(n) return getRandomNumber(1, n) end)
	end

	local names = {}

	for _, mod in ipairs(picked) do
		writeData(self:key(pBoss, mod.key), 1)
		names[#names + 1] = mod.name
	end

	if (#names == 0) then
		return nil
	end

	local baseName = SceneObject(pBoss):getDisplayedName()
	SceneObject(pBoss):setCustomObjectName(baseName .. " " .. self.tagColour .. "[" .. table.concat(names, ", ") .. "]")

	print("BossModifiers: " .. baseName .. " rolled " .. table.concat(names, ", "))

	createObserver(DAMAGERECEIVED, "BossModifiers", "onDamaged", pBoss)
	createEvent(self.cfg.tickMs, "BossModifiers", "tick", pBoss, "")

	return names
end

-----------------------------------------------------------------------------------------------
-- damage events: reflect, summon, and the combat timer for enrage
-----------------------------------------------------------------------------------------------
function BossModifiers:onDamaged(pBoss, pAttacker, damage)
	if (pBoss == nil or pAttacker == nil) then
		return 1
	end

	if (not self:isAlive(pBoss)) then
		return 1
	end

	if (readData(self:key(pBoss, "combatStart")) == 0) then
		writeData(self:key(pBoss, "combatStart"), os.time())
	end

	if (not SceneObject(pAttacker):isPlayerCreature()) then
		return 0
	end

	if (self:has(pBoss, "reflect") and damage ~= nil and damage > 0) then
		self:reflect(pBoss, pAttacker, damage)
	end

	if (self:has(pBoss, "summon")) then
		self:checkSummon(pBoss, pAttacker)
	end

	return 0
end

function BossModifiers:reflect(pBoss, pAttacker, damage)
	local back = math.floor(damage * self.cfg.reflect.percent / 100)

	if (back > self.cfg.reflect.maxPerHit) then
		back = self.cfg.reflect.maxPerHit
	end

	if (back <= 0 or CreatureObject(pAttacker):isDead() or CreatureObject(pAttacker):isIncapacitated()) then
		return
	end

	CreatureObject(pAttacker):inflictDamage(pBoss, HEALTH, back, 0)
end

function BossModifiers:checkSummon(pBoss, pAttacker)
	local percent = self:healthPercent(pBoss)

	for _, threshold in ipairs(self.cfg.summon.thresholds) do
		local flag = self:key(pBoss, "summoned" .. threshold)

		if (percent <= threshold and readData(flag) == 0) then
			writeData(flag, 1)
			self:summon(pBoss, pAttacker)
		end
	end
end

function BossModifiers:summon(pBoss, pAttacker)
	local x = SceneObject(pBoss):getWorldPositionX()
	local y = SceneObject(pBoss):getWorldPositionY()
	local z = SceneObject(pBoss):getWorldPositionZ()
	local zone = SceneObject(pBoss):getZoneName()
	local list = {}

	for i = 1, self.cfg.summon.addsPerWave do
		local template = self.adds[getRandomNumber(1, #self.adds)]
		local pAdd = spawnMobile(zone, template, 0, x + getRandomNumber(-6, 6), z, y + getRandomNumber(-6, 6), 0, 0)

		if (pAdd ~= nil) then
			if (pAttacker ~= nil) then
				CreatureObject(pAdd):engageCombat(pAttacker)
			end

			list[#list + 1] = SceneObject(pAdd):getObjectID()
		end
	end

	-- remember the adds so they can be cleaned up when the boss dies
	local old = readStringData(self:key(pBoss, "adds"))
	local all = (old == nil or old == "") and "" or (old .. ",")
	writeStringData(self:key(pBoss, "adds"), all .. table.concat(list, ","))

	spatialChat(pBoss, "Rise! Defend your master!")
end

function BossModifiers:despawnAdds(pBoss)
	local stored = readStringData(self:key(pBoss, "adds"))

	if (stored == nil or stored == "") then
		return
	end

	for id in string.gmatch(stored, "[^,]+") do
		local pAdd = getSceneObject(tonumber(id))

		if (pAdd ~= nil) then
			SceneObject(pAdd):destroyObjectFromWorld()
		end
	end
end

-----------------------------------------------------------------------------------------------
-- 5 second tick: regenerate, scorch, enrage
-----------------------------------------------------------------------------------------------
function BossModifiers:tick(pBoss)
	if (pBoss == nil) then
		return
	end

	if (not self:isAlive(pBoss)) then
		createEvent(self.cfg.summon.despawnAfterBossDeathMs, "BossModifiers", "despawnAdds", pBoss, "")
		return
	end

	if (CreatureObject(pBoss):isInCombat()) then
		if (self:has(pBoss, "regen")) then
			self:regenerate(pBoss)
		end

		if (self:has(pBoss, "scorch")) then
			self:scorch(pBoss)
		end

		if (self:has(pBoss, "enrage")) then
			self:enrage(pBoss)
		end
	else
		-- out of combat: reset the fight (enrage clock and summon waves)
		self:resetFight(pBoss)
	end

	createEvent(self.cfg.tickMs, "BossModifiers", "tick", pBoss, "")
end

function BossModifiers:resetFight(pBoss)
	writeData(self:key(pBoss, "combatStart"), 0)
	writeData(self:key(pBoss, "enrageStep"), 0)

	for _, threshold in ipairs(self.cfg.summon.thresholds) do
		-- waves only reset when the boss is back above them (it healed fully after a wipe)
		if (self:healthPercent(pBoss) > threshold) then
			writeData(self:key(pBoss, "summoned" .. threshold), 0)
		end
	end
end

function BossModifiers:regenerate(pBoss)
	local max = CreatureObject(pBoss):getMaxHAM(HEALTH)
	local heal = math.floor(max * self.cfg.regen.percentPerTick / 100)

	if (CreatureObject(pBoss):getHAM(HEALTH) < max) then
		CreatureObject(pBoss):healDamage(heal, HEALTH)
	end
end

function BossModifiers:playersNear(pBoss, range)
	local result = {}
	local players = SceneObject(pBoss):getPlayersInRange(range)

	if (players == nil) then
		return result
	end

	for i = 1, #players do
		local pPlayer = players[i]

		if (pPlayer ~= nil and not CreatureObject(pPlayer):isDead() and not CreatureObject(pPlayer):isIncapacitated()) then
			result[#result + 1] = pPlayer
		end
	end

	return result
end

function BossModifiers:burn(pBoss, pPlayer, percent)
	local damage = math.floor(CreatureObject(pPlayer):getMaxHAM(HEALTH) * percent / 100)

	if (damage > 0) then
		CreatureObject(pPlayer):inflictDamage(pBoss, HEALTH, damage, 0)
	end
end

function BossModifiers:scorch(pBoss)
	for _, pPlayer in ipairs(self:playersNear(pBoss, self.cfg.scorch.range)) do
		self:burn(pBoss, pPlayer, self.cfg.scorch.percentOfMaxHealth)
		SceneObject(pPlayer):showFlyText("combat_effects", "go_burn", 255, 120, 0)
	end
end

function BossModifiers:enrage(pBoss)
	local start = readData(self:key(pBoss, "combatStart"))

	if (start == 0 or os.time() - start < self.cfg.enrage.afterSeconds) then
		return
	end

	local step = readData(self:key(pBoss, "enrageStep"))
	local percent = math.min(self.cfg.enrage.startPercent + step * self.cfg.enrage.stepPercent, self.cfg.enrage.maxPercent)

	if (step == 0) then
		spatialChat(pBoss, "ENOUGH! I will end this!")
	end

	writeData(self:key(pBoss, "enrageStep"), step + 1)

	for _, pPlayer in ipairs(self:playersNear(pBoss, self.cfg.enrage.range)) do
		self:burn(pBoss, pPlayer, percent)
	end
end
