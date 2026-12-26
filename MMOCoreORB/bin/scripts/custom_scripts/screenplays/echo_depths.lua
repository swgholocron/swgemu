-- The Echo Depths.
--
-- A roguelike run for a party of up to six. The Warden of the Echo Depths at the Hydian Crossroads sends the party down:
-- each floor is a wild spot somewhere in the galaxy, picked at random, where a fresh set of enemies waits. Clear the floor
-- and choose: DESCEND to a harder one, or LEAVE and keep what the floors so far have earned. Six floors, the third with a
-- mid-boss and the sixth with the final boss (bosses carry random Boss Modifiers). Normal floors may carry an affix:
--   Swarm     half again as many enemies
--   Hardened  half of them are from the next tier up
--   Ambush    a second group arrives forty seconds in
-- Rewards are banked as you go but only paid when you leave (or finish): fall with the whole party, or run out of time, and
-- the run pays nothing. A fallen player is out of the run and shares nothing. Each floor has twenty minutes.
--
-- Weekly progress: the deepest floor each player has cleared this week is remembered. At the Warden, floors 3, 5 and 6 each
-- give a weekly reward once per week.
--
-- State is in shared memory, one maintain() loop does everything. Switch: CustomEchoDepths in conf/config.lua.

EchoDepths = ScreenPlay:new {
	numberOfActs = 1,
	screenplayName = "EchoDepths",

	slots = 3,
	maintainMilliseconds = 5 * 1000,
	maxParty = 6,
	partyRange = 25,
	entryCost = 100000,
	floorSeconds = 20 * 60,
	decideSeconds = 3 * 60,
	nagSeconds = 45,
	ambushSeconds = 40,
	weekSeconds = 7 * 24 * 60 * 60,

	warden = { cell = 8, x = 49.0, z = 0.8, y = -24.0, heading = 225 },

	-- floors: kind 1 = normal, 2 = mid-boss, 3 = final boss; tier picks the enemies' strength; count is for normal floors
	floors = {
		{ kind = 1, tier = 1, count = 5, credits = 40000, loot = { { "tiertwo", 140, 1 } } },
		{ kind = 1, tier = 1, count = 6, credits = 60000, loot = { { "tiertwo", 160, 1 } } },
		{ kind = 2, tier = 2, count = 4, credits = 120000, loot = { { "tierthree", 200, 2 } } },
		{ kind = 1, tier = 2, count = 7, credits = 150000, loot = { { "tierthree", 220, 1 } } },
		{ kind = 1, tier = 3, count = 8, credits = 220000, loot = { { "tierdiamond", 270, 1 } } },
		{ kind = 3, tier = 3, count = 6, credits = 450000, loot = { { "tierdiamond", 300, 2 }, { "eliteWeaponsNamed", 300, 1, 50 } } },
	},

	themes = {
		{ name = "Dark Echoes",
			pools = { { "untrained_wielder_of_the_dark_side", "force_crystal_hunter" }, { "dark_adept", "dark_jedi_knight" }, { "dark_jedi_master", "som_dark_jedi_minion_8" } },
			mid = "som_dark_jedi_minion_3", final = "som_dark_jedi_boss" },
		{ name = "Outlaw Echoes",
			pools = { { "bounty_target_1", "bounty_target_2" }, { "bounty_target_3", "bounty_target_4" }, { "bounty_target_4", "bounty_target_5" } },
			mid = "bounty_target_5", final = "death_watch_overlord" },
		{ name = "Beast Echoes",
			pools = { { "rancor", "bull_rancor", "acklay" }, { "ancient_bull_rancor", "canyon_krayt_dragon" }, { "giant_dune_kimogila", "giant_canyon_krayt_dragon" } },
			mid = "giant_canyon_krayt_dragon", final = "krayt_dragon_ancient" },
	},

	affixes = { "swarm", "hardened", "ambush" },
	affixNames = { swarm = "Swarm", hardened = "Hardened", ambush = "Ambush" },
	noAffixChance = 25,

	places = {
		{ zone = "tatooine", x = -4300, y = -2200 }, { zone = "tatooine", x = 2500, y = -1500 }, { zone = "naboo", x = -1500, y = 3500 },
		{ zone = "corellia", x = -2500, y = -1500 }, { zone = "rori", x = -1500, y = 2500 }, { zone = "talus", x = 1500, y = 500 },
		{ zone = "dantooine", x = -2000, y = -2000 }, { zone = "dathomir", x = -1500, y = 1500 }, { zone = "lok", x = -1500, y = 3000 },
		{ zone = "endor", x = 1500, y = 1500 }, { zone = "yavin4", x = -2500, y = -2500 },
	},
	placeMinRadius = 300,
	placeMaxRadius = 1000,

	-- weekly rewards: the floor needed and what it pays
	weekly = {
		{ floor = 3, credits = 100000, loot = { { "tierthree", 200, 1 } } },
		{ floor = 5, credits = 250000, loot = { { "tierdiamond", 270, 1 } } },
		{ floor = 6, credits = 500000, loot = { { "tierdiamond", 300, 2 } } },
	},

	-- Boss Modifier keys for the final boss to pick two from
	finalModifiers = { "regen", "reflect", "summon", "scorch", "enrage" },
}

registerScreenPlay("EchoDepths", true)

-----------------------------------------------------------------------------------------------
-- state (shared memory)
-----------------------------------------------------------------------------------------------
function EchoDepths:key(slot, name)
	return "EchoDepths:" .. slot .. ":" .. name
end

function EchoDepths:getNumber(slot, name)
	return readData(self:key(slot, name))
end

function EchoDepths:setNumber(slot, name, value)
	writeData(self:key(slot, name), value)
end

function EchoDepths:getText(slot, name)
	return readStringData(self:key(slot, name)) or ""
end

function EchoDepths:setText(slot, name, value)
	writeStringData(self:key(slot, name), (string.gsub(value, "%%", "")))
end

function EchoDepths:inKey(playerId)
	return "EchoDepths:in:" .. playerId
end

-- the slot a player's run is in (0 when none)
function EchoDepths:slotOf(pPlayer)
	return readData(self:inKey(SceneObject(pPlayer):getObjectID()))
end

function EchoDepths:weekId()
	return math.floor(getTimestamp() / self.weekSeconds)
end

function EchoDepths:getData(pPlayer, name)
	return readScreenPlayData(pPlayer, "EchoDepths", name) or ""
end

function EchoDepths:setData(pPlayer, name, value)
	writeScreenPlayData(pPlayer, "EchoDepths", name, tostring(value))
end

function EchoDepths:bestDepth(pPlayer)
	return tonumber(self:getData(pPlayer, "best:" .. self:weekId())) or 0
end

function EchoDepths:recordDepth(pPlayer, floor)
	if (floor > self:bestDepth(pPlayer)) then
		self:setData(pPlayer, "best:" .. self:weekId(), floor)
	end
end

-----------------------------------------------------------------------------------------------
-- the Warden
-----------------------------------------------------------------------------------------------
function EchoDepths:start()
	if (not isCustomContentEnabled("EchoDepths")) then
		return
	end

	for slot = 1, self.slots do
		self:setNumber(slot, "active", 0)
	end

	self:spawnWarden()
	createEvent(self.maintainMilliseconds, "EchoDepths", "maintain", nil, "")
end

function EchoDepths:holdStill(pNpc)
	AiAgent(pNpc):addObjectFlag(AI_STATIC)

	if (CreatureObject(pNpc):getPvpStatusBitmask() == 0) then
		CreatureObject(pNpc):clearOptionBit(AIENABLED)
	end
end

function EchoDepths:spawnWarden()
	if (HydianCrossroads == nil) then
		return
	end

	local pStation = getSceneObject(HydianCrossroads.stationId)

	if (pStation == nil) then
		printf("EchoDepths: the Hydian station is not loaded, no Warden\n")
		return
	end

	local w = self.warden
	local pCell = BuildingObject(pStation):getCell(w.cell)

	if (pCell == nil) then
		printf("EchoDepths: station cell %d is missing, no Warden\n", w.cell)
		return
	end

	local cellId = SceneObject(pCell):getObjectID()

	-- shared memory, because the maintain loop runs in a different Lua state than start()
	writeData("EchoDepths:exitCell", cellId)

	local pNpc = spawnMobile(HydianCrossroads.planet, "echo_depths_warden", 0, w.x, w.z, w.y, w.heading, cellId)

	if (pNpc == nil) then
		printf("EchoDepths: could not spawn the Warden\n")
		return
	end

	self:holdStill(pNpc)
	CreatureObject(pNpc):setOptionsBitmask(264)
	createObserver(OBJECTRADIALUSED, "EchoDepths", "wardenUsed", pNpc)
end

-- Where players come back out
function EchoDepths:exitPoint()
	local w = self.warden

	return HydianCrossroads ~= nil and HydianCrossroads.planet or "dantooine", w.x + 1.5, w.z, w.y + 1.5, readData("EchoDepths:exitCell")
end

function EchoDepths:unclaimedWeekly(pPlayer)
	local best = self:bestDepth(pPlayer)
	local list = {}

	for _, entry in ipairs(self.weekly) do
		if (best >= entry.floor and self:getData(pPlayer, "claimed:" .. self:weekId() .. ":" .. entry.floor) ~= "1") then
			list[#list + 1] = entry
		end
	end

	return list
end

function EchoDepths:wardenUsed(pNpc, pPlayer)
	if (pPlayer == nil or not SceneObject(pPlayer):isPlayerCreature()) then
		return 0
	end

	local unclaimed = #self:unclaimedWeekly(pPlayer)
	local sui = SuiListBox.new("EchoDepths", "wardenChosen")

	sui.setTitle("The Echo Depths")
	sui.setPrompt("Go down with your group (up to " .. self.maxParty .. " within " .. self.partyRange .. " m of you, " .. self.entryCost .. " credits each, "
		.. "carried in cash). Six floors at random places in the galaxy, a mid-boss on the third and the final boss on the sixth. After each floor "
		.. "you choose to descend or leave; rewards are paid when you leave and lost if the whole party falls.\n\nYour deepest floor this week: "
		.. self:bestDepth(pPlayer) .. " of " .. #self.floors .. ". Weekly rewards at floors 3, 5 and 6." .. (unclaimed > 0 and (" You have " .. unclaimed .. " to claim.") or ""))
	sui.add("Descend into the Echo Depths", "")
	sui.add("Claim this week's rewards", "")
	sui.sendTo(pPlayer)

	return 0
end

function EchoDepths:wardenChosen(pPlayer, pSui, eventIndex, args)
	if (pPlayer == nil or eventIndex == 1) then
		return
	end

	local row = tonumber(args)

	if (row == 0) then
		self:begin(pPlayer)
	elseif (row == 1) then
		self:claimWeekly(pPlayer)
	end
end

function EchoDepths:claimWeekly(pPlayer)
	local list = self:unclaimedWeekly(pPlayer)

	if (#list == 0) then
		CreatureObject(pPlayer):sendSystemMessage("Nothing to claim this week yet. Weekly rewards come from reaching floors 3, 5 and 6 (your best: " .. self:bestDepth(pPlayer) .. ").")
		return
	end

	for _, entry in ipairs(list) do
		self:setData(pPlayer, "claimed:" .. self:weekId() .. ":" .. entry.floor, "1")

		local got, names = self:give(pPlayer, entry.credits, entry.loot)

		self:showReward(pPlayer, "Weekly Reward: Floor " .. entry.floor, entry.credits, names)

		CreatureObject(pPlayer):sendSystemMessage("Weekly reward for reaching floor " .. entry.floor .. ": " .. entry.credits .. " credits and " .. got .. " bonus item" .. (got == 1 and "" or "s") .. ".")
	end
end

-- credits plus loot ({ group, level, rolls, chance }), returns the number of items made
function EchoDepths:give(pPlayer, credits, loot)
	local pInventory = SceneObject(pPlayer):getSlottedObject("inventory")
	local got = 0
	local names = {}

	CreatureObject(pPlayer):addCashCredits(credits, true)

	if (pInventory ~= nil) then
		for _, entry in ipairs(loot) do
			for _ = 1, entry[3] do
				if (not SceneObject(pInventory):isContainerFullRecursive() and (entry[4] == nil or getRandomNumber(1, 100) <= entry[4])) then
					local id = createLoot(pInventory, entry[1], entry[2], false)

					-- count only items that were really made, so the reward message tells the truth
					if (id ~= nil and id ~= 0) then
						got = got + 1

						local pItem = getSceneObject(id)
						names[#names + 1] = pItem ~= nil and SceneObject(pItem):getDisplayedName() or "Bonus item"
					else
						printf("EchoDepths: no item made from %s at level %d for %s\n", entry[1], entry[2], CreatureObject(pPlayer):getFirstName())
					end
				end
			end
		end
	end

	return got, names
end

-- A window listing what a run or a weekly claim paid
function EchoDepths:showReward(pPlayer, title, credits, names)
	local lines = { "Credits: " .. credits .. " (added to your cash)", "" }

	if (#names == 0) then
		lines[#lines + 1] = "Bonus items: none this time."
	else
		lines[#lines + 1] = "Bonus items (in your inventory):"

		for _, name in ipairs(names) do
			lines[#lines + 1] = "  - " .. name
		end
	end

	local sui = SuiMessageBox.new("EchoDepths", "rewardClosed")
	sui.setTitle(title)
	sui.setPrompt(table.concat(lines, "\n"))
	sui.setOkButtonText("Close")
	sui.sendTo(pPlayer)
end

function EchoDepths:rewardClosed(pPlayer, pSui, eventIndex, args)
end

-----------------------------------------------------------------------------------------------
-- starting a run
-----------------------------------------------------------------------------------------------
function EchoDepths:party(pLeader)
	local list = { pLeader }
	local leaderId = SceneObject(pLeader):getObjectID()

	if (CreatureObject(pLeader):isGrouped()) then
		for i = 0, CreatureObject(pLeader):getGroupSize() - 1 do
			local pMember = CreatureObject(pLeader):getGroupMember(i)

			if (pMember ~= nil and #list < self.maxParty and SceneObject(pMember):isPlayerCreature() and SceneObject(pMember):getObjectID() ~= leaderId
				and SceneObject(pMember):isInRangeWithObject(pLeader, self.partyRange)) then
				list[#list + 1] = pMember
			end
		end
	end

	return list
end

function EchoDepths:begin(pLeader)
	if (self:slotOf(pLeader) ~= 0) then
		CreatureObject(pLeader):sendSystemMessage("You are already in the Depths.")
		return
	end

	local free
	for slot = 1, self.slots do
		if (self:getNumber(slot, "active") == 0) then
			free = slot
			break
		end
	end

	if (free == nil) then
		CreatureObject(pLeader):sendSystemMessage("The Depths are full. Wait for another party to finish.")
		return
	end

	local party = self:party(pLeader)

	for _, pMember in ipairs(party) do
		local name = CreatureObject(pMember):getFirstName()

		if (self:slotOf(pMember) ~= 0 or CreatureObject(pMember):isDead() or CreatureObject(pMember):isIncapacitated() or CreatureObject(pMember):isInCombat()) then
			CreatureObject(pLeader):sendSystemMessage(name .. " can't go down right now (already in the Depths, down or in combat).")
			return
		end

		if (CreatureObject(pMember):getCashCredits() < self.entryCost) then
			CreatureObject(pLeader):sendSystemMessage(name .. " doesn't have " .. self.entryCost .. " credits in cash.")
			return
		end
	end

	-- the first floor must be placeable before anyone pays
	local floorPlan = self:planFloor(free, 1)

	if (floorPlan == nil) then
		CreatureObject(pLeader):sendSystemMessage("The Depths are quiet and won't open right now. Try again in a minute.")
		return
	end

	local ids = {}

	for _, pMember in ipairs(party) do
		CreatureObject(pMember):subtractCashCredits(self.entryCost)

		local id = SceneObject(pMember):getObjectID()

		ids[#ids + 1] = tostring(id)
		writeData(self:inKey(id), free)
		CreatureObject(pMember):sendSystemMessage("You step into the Echo Depths.")
	end

	self:setNumber(free, "active", 1)
	self:setNumber(free, "leader", SceneObject(pLeader):getObjectID())
	self:setText(free, "members", table.concat(ids, ","))
	self:setNumber(free, "cleared", 0)
	self:setText(free, "mobs", "")
	self:setNumber(free, "lastPlace", 0)

	self:descend(free, 1, floorPlan)
	printf("EchoDepths: run started in slot %d, party of %d\n", free, #party)
end

-----------------------------------------------------------------------------------------------
-- building a floor
-----------------------------------------------------------------------------------------------
-- Chooses where a floor goes (a place and an arrival point) or nil
function EchoDepths:planFloor(slot, floor)
	local last = self:getNumber(slot, "lastPlace")
	local order = {}

	for index, place in ipairs(self.places) do
		if (index ~= last and isZoneEnabled(place.zone)) then
			order[#order + 1] = index
		end
	end

	while (#order > 0) do
		local pick = table.remove(order, getRandomNumber(1, #order))
		local place = self.places[pick]
		local point = getSpawnPoint(place.zone, place.x, place.y, self.placeMinRadius, self.placeMaxRadius)

		if (point ~= nil) then
			return { index = pick, zone = place.zone, x = point[1], z = point[2], y = point[3] }
		end
	end

	return nil
end

function EchoDepths:pickPool(theme, tier)
	return theme.pools[math.min(tier, #theme.pools)]
end

-- The list of templates for a floor, with its affix and boss info
function EchoDepths:composeFloor(floor)
	local def = self.floors[floor]
	local theme = self.themes[getRandomNumber(1, #self.themes)]
	local list = {}
	local affix

	if (def.kind == 1 and getRandomNumber(1, 100) > self.noAffixChance) then
		affix = self.affixes[getRandomNumber(1, #self.affixes)]
	end

	local count = def.count

	if (affix == "swarm") then
		count = math.floor(count * 1.5)
	end

	local pool = self:pickPool(theme, def.tier)
	local harder = self:pickPool(theme, def.tier + 1)

	for i = 1, count do
		local source = (affix == "hardened" and i % 2 == 0) and harder or pool

		list[#list + 1] = source[getRandomNumber(1, #source)]
	end

	local boss

	if (def.kind == 2) then
		boss = theme.mid
	elseif (def.kind == 3) then
		boss = theme.final
	end

	return { theme = theme, list = list, affix = affix, boss = boss, kind = def.kind }
end

function EchoDepths:spawnAround(zone, cx, cy, template, minR, maxR)
	local point = getSpawnPoint(zone, cx, cy, minR, maxR)

	if (point == nil) then
		return nil
	end

	return spawnMobile(zone, template, 0, point[1], point[2], point[3], getRandomNumber(0, 359), 0)
end

function EchoDepths:addMob(slot, pMob)
	local id = SceneObject(pMob):getObjectID()
	local mobs = self:getText(slot, "mobs")

	self:setText(slot, "mobs", mobs == "" and tostring(id) or (mobs .. "," .. id))
end

-- Moves the party to a new floor and fills it
function EchoDepths:descend(slot, floor, plan)
	plan = plan or self:planFloor(slot, floor)

	if (plan == nil) then
		self:endRun(slot, "The way down is blocked. The Depths close.", true)
		return
	end

	local composition = self:composeFloor(floor)

	self:setNumber(slot, "floor", floor)
	self:setNumber(slot, "lastPlace", plan.index)
	self:setNumber(slot, "phase", 1)
	self:setText(slot, "zone", plan.zone)
	self:setNumber(slot, "x", plan.x)
	self:setNumber(slot, "y", plan.y)
	self:setNumber(slot, "deadline", getTimestamp() + self.floorSeconds)
	self:setNumber(slot, "ambushAt", 0)
	self:setText(slot, "mobs", "")

	local made = 0

	for _, template in ipairs(composition.list) do
		local pMob = self:spawnAround(plan.zone, plan.x, plan.y, template, 15, 45)

		if (pMob ~= nil) then
			self:addMob(slot, pMob)
			made = made + 1
		end
	end

	if (composition.boss ~= nil) then
		local pBoss = self:spawnAround(plan.zone, plan.x, plan.y, composition.boss, 20, 40)

		if (pBoss ~= nil) then
			self:addMob(slot, pBoss)
			made = made + 1
			self:modifyBoss(pBoss, composition.kind)
		end
	end

	if (made == 0) then
		self:endRun(slot, "Nothing answers in the dark. The Depths close.", true)
		return
	end

	if (composition.affix == "ambush") then
		self:setNumber(slot, "ambushAt", getTimestamp() + self.ambushSeconds)
	end

	local text = "Floor " .. floor .. " of " .. #self.floors .. ": " .. composition.theme.name
		.. (composition.affix ~= nil and (". Affix: " .. self.affixNames[composition.affix]) or "")
		.. (composition.boss ~= nil and (composition.kind == 3 and ". THE FINAL BOSS WAITS." or ". A mid-boss waits.") or "") .. "."

	self:setText(slot, "affix", composition.affix or "")
	self:setText(slot, "theme", composition.theme.name)

	for _, pMember in ipairs(self:participants(slot, true)) do
		SceneObject(pMember):switchZone(plan.zone, plan.x, 0, plan.y, 0)
		CreatureObject(pMember):sendSystemMessage(text)
	end
end

function EchoDepths:modifyBoss(pBoss, kind)
	if (BossModifiers == nil) then
		return
	end

	if (kind == 3) then
		local keys = {}
		local pool = {}

		for _, key in ipairs(self.finalModifiers) do
			pool[#pool + 1] = key
		end

		for _ = 1, 2 do
			keys[#keys + 1] = table.remove(pool, getRandomNumber(1, #pool))
		end

		BossModifiers:apply(pBoss, keys)
	else
		BossModifiers:apply(pBoss)
	end
end

-----------------------------------------------------------------------------------------------
-- watching a run
-----------------------------------------------------------------------------------------------
-- The party's players who are online. With aliveOnly, only those on their feet.
function EchoDepths:participants(slot, aliveOnly)
	local list = {}

	for id in string.gmatch(self:getText(slot, "members"), "[^,]+") do
		local pMember = getSceneObject(tonumber(id))

		if (pMember ~= nil and readData(self:inKey(id)) == slot) then
			if (not aliveOnly or (not CreatureObject(pMember):isDead() and not CreatureObject(pMember):isIncapacitated())) then
				list[#list + 1] = pMember
			end
		end
	end

	return list
end

function EchoDepths:livingMobs(slot)
	local alive = {}

	for id in string.gmatch(self:getText(slot, "mobs"), "[^,]+") do
		local pMob = getSceneObject(tonumber(id))

		if (pMob ~= nil and not CreatureObject(pMob):isDead()) then
			alive[#alive + 1] = pMob
		end
	end

	return alive
end

function EchoDepths:maintain()
	local now = getTimestamp()

	for slot = 1, self.slots do
		if (self:getNumber(slot, "active") == 1) then
			self:tend(slot, now)
		end
	end

	createEvent(self.maintainMilliseconds, "EchoDepths", "maintain", nil, "")
end

function EchoDepths:tend(slot, now)
	if (#self:participants(slot, true) == 0) then
		self:endRun(slot, "The party has fallen. The Echo Depths close over you.", false)
		return
	end

	local phase = self:getNumber(slot, "phase")

	if (phase == 1) then
		if (now >= self:getNumber(slot, "deadline")) then
			self:endRun(slot, "Your time is up. The Echo Depths close.", false)
			return
		end

		local ambushAt = self:getNumber(slot, "ambushAt")

		if (ambushAt > 0 and now >= ambushAt) then
			self:springAmbush(slot)
			return
		end

		if (ambushAt == 0) then
			local left = #self:livingMobs(slot)

			if (left == 0) then
				self:floorCleared(slot, now)
			elseif (now >= self:getNumber(slot, "nextNag")) then
				self:setNumber(slot, "nextNag", now + self.nagSeconds)

				local mobs = self:livingMobs(slot)

				for _, pMember in ipairs(self:participants(slot, true)) do
					CreatureObject(pMember):sendSystemMessage("Echo Depths: " .. left .. " enem" .. (left == 1 and "y" or "ies") .. " left on this floor, about "
						.. math.max(1, math.floor((self:getNumber(slot, "deadline") - now) / 60)) .. " minutes remain. " .. self:nearestHint(pMember, mobs))
				end
			end
		end
	elseif (phase == 2) then
		if (now >= self:getNumber(slot, "decideBy")) then
			self:endRun(slot, "Nobody chose, so the party leaves the Depths.", true)
		elseif (now >= self:getNumber(slot, "nextNag")) then
			self:setNumber(slot, "nextNag", now + self.nagSeconds)
			self:askLeader(slot)
		end
	end
end

-- "Nearest is about 60 m to the north-east." for the closest living enemy
function EchoDepths:nearestHint(pMember, mobs)
	local px, py = SceneObject(pMember):getWorldPositionX(), SceneObject(pMember):getWorldPositionY()
	local best, bx, by

	for _, pMob in ipairs(mobs) do
		local dx, dy = SceneObject(pMob):getWorldPositionX() - px, SceneObject(pMob):getWorldPositionY() - py
		local d = math.sqrt(dx * dx + dy * dy)

		if (best == nil or d < best) then
			best, bx, by = d, dx, dy
		end
	end

	if (best == nil) then
		return ""
	end

	local names = { "east", "north-east", "north", "north-west", "west", "south-west", "south", "south-east" }
	local atan2 = math.atan2 or math.atan
	local angle = math.deg(atan2(by, bx))
	local name = names[(math.floor((angle + 22.5) / 45) % 8) + 1]

	return "The nearest is about " .. math.floor(best) .. " m to the " .. name .. "."
end

function EchoDepths:springAmbush(slot)
	local floor = self:getNumber(slot, "floor")
	local def = self.floors[floor]
	local theme
	local zone, cx, cy = self:getText(slot, "zone"), self:getNumber(slot, "x"), self:getNumber(slot, "y")

	for _, candidate in ipairs(self.themes) do
		if (candidate.name == self:getText(slot, "theme")) then
			theme = candidate
		end
	end

	self:setNumber(slot, "ambushAt", 0)

	if (theme == nil) then
		return
	end

	local pool = self:pickPool(theme, def.tier)

	for _ = 1, 4 do
		local pMob = self:spawnAround(zone, cx, cy, pool[getRandomNumber(1, #pool)], 20, 50)

		if (pMob ~= nil) then
			self:addMob(slot, pMob)
		end
	end

	for _, pMember in ipairs(self:participants(slot, true)) do
		CreatureObject(pMember):sendSystemMessage("The echoes stir behind you: more are coming!")
	end
end

function EchoDepths:floorCleared(slot, now)
	local floor = self:getNumber(slot, "floor")

	self:setNumber(slot, "cleared", floor)

	for _, pMember in ipairs(self:participants(slot, true)) do
		self:recordDepth(pMember, floor)
	end

	if (floor >= #self.floors) then
		self:endRun(slot, "The final echo falls silent. You have conquered the Echo Depths!", true)
		return
	end

	self:setNumber(slot, "phase", 2)
	self:setNumber(slot, "decideBy", now + self.decideSeconds)

	local credits, rolls = self:bankedSoFar(floor)

	self:setNumber(slot, "nextNag", now + self.nagSeconds)

	for _, pMember in ipairs(self:participants(slot, true)) do
		CreatureObject(pMember):sendSystemMessage("Floor " .. floor .. " cleared! Banked so far: " .. credits .. " credits and " .. rolls .. " bonus item rolls each. The leader chooses within "
			.. math.floor(self.decideSeconds / 60) .. " minutes (the choice window reopens every " .. self.nagSeconds .. " seconds; with no answer the party leaves with the rewards).")
	end

	self:askLeader(slot)
end

-- Shows the descend / leave window to the leader
function EchoDepths:askLeader(slot)
	local floor = self:getNumber(slot, "floor")
	local credits, rolls = self:bankedSoFar(floor)
	local pLeader = getSceneObject(self:getNumber(slot, "leader"))

	if (pLeader ~= nil and readData(self:inKey(self:getNumber(slot, "leader"))) == slot) then
		local sui = SuiListBox.new("EchoDepths", "decide")

		sui.setTitle("Floor " .. floor .. " cleared")
		sui.setPrompt("Banked so far: " .. credits .. " credits and " .. rolls .. " bonus item rolls for each party member on their feet. "
			.. "Descend to floor " .. (floor + 1) .. ", which is harder, or leave now and keep it all. If the whole party falls, the banked rewards are lost.")
		sui.add("Descend to floor " .. (floor + 1), "")
		sui.add("Leave and keep the rewards", "")
		sui.sendTo(pLeader)
	end
end

function EchoDepths:decide(pPlayer, pSui, eventIndex, args)
	if (pPlayer == nil) then
		return
	end

	local slot = self:slotOf(pPlayer)

	if (slot == 0 or self:getNumber(slot, "active") ~= 1 or self:getNumber(slot, "phase") ~= 2) then
		return
	end

	if (self:getNumber(slot, "leader") ~= SceneObject(pPlayer):getObjectID()) then
		return
	end

	local row = tonumber(args)

	if (eventIndex == 1 or row == nil) then
		return
	end

	if (row == 0) then
		self:setNumber(slot, "phase", 3)
		self:descend(slot, self:getNumber(slot, "floor") + 1)
	elseif (row == 1) then
		self:endRun(slot, "The party leaves the Depths.", true)
	end
end

-----------------------------------------------------------------------------------------------
-- rewards and ending
-----------------------------------------------------------------------------------------------
function EchoDepths:bankedSoFar(cleared)
	local credits, rolls = 0, 0

	for floor = 1, cleared do
		credits = credits + self.floors[floor].credits

		for _, entry in ipairs(self.floors[floor].loot) do
			rolls = rolls + entry[3]
		end
	end

	return credits, rolls
end

-- Ends a run. pay = the party leaves with its banked rewards (a wipe or timeout pays nothing).
function EchoDepths:endRun(slot, message, pay)
	local cleared = self:getNumber(slot, "cleared")

	for _, pMob in ipairs(self:livingMobs(slot)) do
		SceneObject(pMob):destroyObjectFromWorld()
	end

	local planet, x, z, y, cell = self:exitPoint()

	for _, pMember in ipairs(self:participants(slot, false)) do
		local fallen = CreatureObject(pMember):isDead() or CreatureObject(pMember):isIncapacitated()

		CreatureObject(pMember):sendSystemMessage(message)

		if (pay and cleared > 0 and not fallen) then
			self:payFloors(pMember, cleared)
		end

		if (not fallen) then
			SceneObject(pMember):switchZone(planet, x, z, y, cell)
		end
	end

	for id in string.gmatch(self:getText(slot, "members"), "[^,]+") do
		deleteData(self:inKey(id))
	end

	self:setNumber(slot, "active", 0)
	self:setText(slot, "members", "")
	self:setText(slot, "mobs", "")
end

function EchoDepths:payFloors(pPlayer, cleared)
	local credits, items = 0, 0
	local allNames = {}

	for floor = 1, cleared do
		credits = credits + self.floors[floor].credits
		local got, names = self:give(pPlayer, self.floors[floor].credits, self.floors[floor].loot)
		items = items + got

		for _, name in ipairs(names) do
			allNames[#allNames + 1] = name
		end
	end

	CreatureObject(pPlayer):sendSystemMessage("Echo Depths reward: " .. credits .. " credits and " .. items .. " bonus item" .. (items == 1 and "" or "s")
		.. " for clearing " .. cleared .. " floor" .. (cleared == 1 and "" or "s") .. ".")

	self:showReward(pPlayer, "Echo Depths Reward: " .. cleared .. " floor" .. (cleared == 1 and "" or "s"), credits, allNames)
end
