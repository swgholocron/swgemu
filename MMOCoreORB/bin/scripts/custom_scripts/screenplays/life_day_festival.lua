-- Life Day Festival: a seasonal event that starts on its own date and ends two weeks later.
--
--   * The Gift Keeper (Chief Rorrwa) stands in the Hydian Crossroads hangar. Festive Tokens, earned from presents and from
--     Frostfang, buy gifts from him: Life Day Crates, a snowspeeder deed, snow backpacks, paintings and more.
--   * A hundred presents lie at the starports of the ground planets (one outside by the landing pad, one in the ticket hall of
--     each) and in the rooms of Hydian Crossroads. Opening one pays two tokens, credits and now and then a gift. There is no
--     daily limit, and a present comes back somewhere new a while after it is opened. Every spot is written to the log.
--   * Frostfang, a giant white wampa, prowls the deepest part of the Hoth wampa cave. Everyone who hurt him gets fifteen
--     tokens, and he always drops a Life Day Crate besides the usual world boss rewards. He returns half an hour after he falls.
--   * When the event ends everything it put in the world is removed. Tokens a player still holds just sit unused until next year.
--
-- Config (Custom Content in conf/config.lua): CustomLifeDay (switch), CustomLifeDayStartMonth / StartDay, CustomLifeDayDays
-- (length, two weeks), CustomLifeDayForce (1 = run whatever the date, for testing).
--
-- The winter vault (tier 2, unlocked by earning 50 tokens in all) sells rolls on the elite loot groups plus three
-- Frostfang pieces: a Pelt Rug, the Pup Deed (a wampa pup pet) and Frostfang's Horn.
--
-- No tree: the client has no tree model that looks like one, so the keeper stands on his own.

LifeDayFestival = ScreenPlay:new {
	numberOfActs = 1,
	screenplayName = "LifeDayFestival",

	-- the keeper's spot in the Hydian hangar (cell 8, next to the Bounty Officer)
	keeper = { cell = 8, x = 41.0, z = 0.8, y = -29.0, heading = 200 },

	-- Frostfang's lair: the deepest wampa cave cell, where a wampa already stands
	frostfang = { planet = "hoth", cell = 6452973, x = -87.8, z = -103.4, y = -122.7, heading = 0 },
	frostfangTokens = 15,
	frostfangRespawnMs = 30 * 60 * 1000,

	presentTemplate = "object/tangible/item/loot_crates/life_day_present.iff",
	presentTokens = 2,
	presentMinCredits = 5000,
	presentMaxCredits = 25000,
	presentGiftChance = 10,
	presentTotal = 100,
	presentRespawnMs = 20 * 60 * 1000,
	presentGlowMs = 6 * 1000,
	presentGlowEffect = "clienteffect/level_granted.cef",

	checkMs = 5 * 60 * 1000,

	-- where presents lie, built by buildPresentPlaces: one outside and one inside at every starport in
	-- hydian_crossroads/starports.lua, the rest in the Hydian Crossroads rooms below
	presentPlaces = {},

	-- Hydian Crossroads rooms (open floor, next to things already placed there): { cell, x, z, y, radius, label }
	presentStationSpots = {
		{ 8, 44.0, 0.8, -37.0, 8, "the hangar" },
		{ 8, 47.0, 0.8, -27.0, 6, "the hangar" },
		{ 1, -5.4, 0.0, -21.5, 2, "the cantina" },
		{ 14, -14.0, 0.8, -43.2, 3, "the cloning bay" },
		{ 11, -47.6, 0.8, 24.9, 4, "the armory" },
		{ 28, -7.9, 29.5, -4.8, 4, "the greenhouse" },
		{ 27, 38.6, 29.7, 0.7, 1.5, "the elevator lobby, top deck" },
		{ 27, 38.6, -0.4, 0.7, 1.5, "the elevator lobby, middle deck" },
		{ 27, 38.6, -30.3, 0.7, 1.5, "the elevator lobby, bottom deck" },
	},

	-- what the keeper sells
	shop = {
		{ name = "Life Day Orb", cost = 5, template = "object/tangible/loot/quest/lifeday_orb.iff" },
		{ name = "Life Day Tree Painting", cost = 8, template = "object/tangible/painting/painting_trees_s01.iff" },
		{ name = "Deed of 10000 Resources", cost = 12, template = "object/tangible/veteran_reward/resource_10000.iff" },
		{ name = "Snowtrooper Backpack", cost = 15, template = "object/tangible/wearables/backpack/backpack_snowtrooper.iff" },
		{ name = "Alliance Snow Backpack", cost = 15, template = "object/tangible/wearables/backpack/backpack_rebel_snow_soldier.iff" },
		{ name = "Wookiee Life Day Robe (Wookiee only)", cost = 20, template = "object/tangible/wearables/wookiee/wke_lifeday_robe.iff" },
		{ name = "Life Day Crate", cost = 25, template = "object/tangible/item/loot_crates/life_day_crate.iff" },
		{ name = "Snowspeeder Deed", cost = 40, template = "object/tangible/deed/vehicle_deed/snowspeeder_deed.iff" },

		-- Tier 2, the winter vault: a roll on the named loot group, the same quality Frostfang himself drops. A player
		-- unlocks it by earning vaultUnlock tokens in all (spent tokens still count).
		{ name = "Vault: Elite Weapon", cost = 60, group = "eliteWeaponsNamed", vault = true },
		{ name = "Vault: Elite Armor Schematic", cost = 75, group = "eliteArmorSchematics", vault = true },
		{ name = "Vault: Frostfang Pelt Rug", cost = 80, group = "g_life_day_pelt", vault = true },
		{ name = "Vault: Elite Vehicle Deed", cost = 90, group = "eliteVehicleDeeds", vault = true },
		{ name = "Vault: Frostfang's Horn", cost = 100, group = "g_life_day_horn", vault = true },
		{ name = "Vault: Elite Harvester Deed", cost = 100, group = "eliteharvesterdeeds", vault = true },
		{ name = "Vault: Frostfang Pup Deed (pet)", cost = 120, group = "g_life_day_pup", vault = true },
		{ name = "Vault: Elite Walker Deed", cost = 150, group = "eliteWalkerDeeds", vault = true },
	},
	vaultUnlock = 50,

	-- Frostfang's horn: calls Frostfang (frostfang_ally) to fight beside the owner for allySeconds, then he goes. One horn
	-- sounding per player every hornCooldownSeconds. It only works while the festival runs and only outdoors.
	allySeconds = 60,
	allyTickMs = 3000,
	hornCooldownSeconds = 10 * 60,
}

registerScreenPlay("LifeDayFestival", true)

-----------------------------------------------------------------------------------------------
-- dates
-----------------------------------------------------------------------------------------------
-- The end time (seconds) of the festival now running, or nil when none is.
function LifeDayFestival:runningUntil()
	if (not isCustomContentEnabled("LifeDay")) then
		return nil
	end

	local days = getCustomConfigNumber("CustomLifeDayDays", 14)

	if (getCustomConfigNumber("CustomLifeDayForce", 0) == 1) then
		return os.time() + days * 86400
	end

	local month = getCustomConfigNumber("CustomLifeDayStartMonth", 12)
	local day = getCustomConfigNumber("CustomLifeDayStartDay", 22)
	local now = os.time()
	local year = tonumber(os.date("%Y"))

	for y = year - 1, year do
		local startAt = os.time({ year = y, month = month, day = day, hour = 0, min = 0, sec = 0 })
		local endAt = startAt + days * 86400

		if (now >= startAt and now < endAt) then
			return endAt
		end
	end

	return nil
end

function LifeDayFestival:isRunning()
	return self:runningUntil() ~= nil
end

-- Builds the list of present spots: two at every starport (outside by the landing pad, inside the ticket hall), then the
-- rest of presentTotal spread over the Hydian Crossroads rooms.
function LifeDayFestival:buildPresentPlaces()
	local places = {}

	if (HydianStarports ~= nil) then
		for i = 1, #HydianStarports do
			local sp = HydianStarports[i]
			-- sp: label, planet, name, landing x, z, y, ticket hall cell id, hall x, z, y, heading
			places[#places + 1] = { zone = sp[2], label = sp[3] .. " (outside)", x = sp[4], z = sp[5] + 0.3, y = sp[6], rMin = 8, rMax = 22 }
			places[#places + 1] = { zone = sp[2], label = sp[3] .. " (ticket hall)", cell = sp[7], x = sp[8], z = sp[9], y = sp[10], rMin = 0, rMax = 2 }
		end
	end

	local spots = self.presentStationSpots
	local n = 0

	while (#places < self.presentTotal) do
		local sp = spots[(n % #spots) + 1]
		places[#places + 1] = { zone = HydianCrossroads.planet, label = "Hydian Crossroads, " .. sp[6], stationCell = sp[1], x = sp[2], z = sp[3], y = sp[4], rMin = 0, rMax = sp[5] }
		n = n + 1
	end

	self.presentPlaces = places
end

-----------------------------------------------------------------------------------------------
-- start and stop
-----------------------------------------------------------------------------------------------
function LifeDayFestival:start()
	local untilAt = self:runningUntil()

	if (untilAt == nil) then
		return
	end

	printf("LifeDayFestival: running until %s\n", os.date("%Y-%m-%d", untilAt))

	deleteData("LifeDayFestival:keeper")
	deleteData("LifeDayFestival:frostfang")

	self:spawnKeeper()
	self:spawnFrostfang()
	self:buildPresentPlaces()

	for i = 1, #self.presentPlaces do
		deleteData("LifeDayFestival:present:" .. i)
		self:spawnPresent(i)
	end

	createEvent(self.checkMs, "LifeDayFestival", "maintain", nil, "")
end

-- Every few minutes: when the festival is over, take everything it put in the world away and stop checking.
function LifeDayFestival:maintain(pNil, arg)
	if (self:isRunning()) then
		createEvent(self.checkMs, "LifeDayFestival", "maintain", nil, "")
		return
	end

	self:shutdown()
end

function LifeDayFestival:removeById(key)
	local id = readData(key)

	if (id ~= nil and id ~= 0) then
		local pObject = getSceneObject(id)

		if (pObject ~= nil) then
			SceneObject(pObject):destroyObjectFromWorld()
		end
	end

	deleteData(key)
end

function LifeDayFestival:shutdown()
	printf("LifeDayFestival: over, removing the keeper, Frostfang and the presents\n")

	self:removeById("LifeDayFestival:keeper")
	self:removeById("LifeDayFestival:frostfang")

	for i = 1, #self.presentPlaces do
		self:removeById("LifeDayFestival:present:" .. i)
	end
end

-----------------------------------------------------------------------------------------------
-- the Gift Keeper
-----------------------------------------------------------------------------------------------
function LifeDayFestival:spawnKeeper()
	if (HydianCrossroads == nil) then
		return
	end

	local pStation = getSceneObject(HydianCrossroads.stationId)

	if (pStation == nil) then
		printf("LifeDayFestival: the Hydian station is not loaded, no Gift Keeper\n")
		return
	end

	local k = self.keeper
	local pCell = BuildingObject(pStation):getCell(k.cell)

	if (pCell == nil) then
		printf("LifeDayFestival: station cell %d is missing, no Gift Keeper\n", k.cell)
		return
	end

	local pNpc = spawnMobile(HydianCrossroads.planet, "life_day_gift_keeper", 0, k.x, k.z, k.y, k.heading, SceneObject(pCell):getObjectID())

	if (pNpc == nil) then
		printf("LifeDayFestival: could not spawn the Gift Keeper\n")
		return
	end

	HydianCrossroads:holdStill(pNpc)
	CreatureObject(pNpc):setOptionsBitmask(264)
	writeData("LifeDayFestival:keeper", SceneObject(pNpc):getObjectID())
	createObserver(OBJECTRADIALUSED, "LifeDayFestival", "openKeeper", pNpc)
end

function LifeDayFestival:getTokens(pPlayer)
	return tonumber(readScreenPlayData(pPlayer, "LifeDayFestival", "tokens")) or 0
end

function LifeDayFestival:getEarned(pPlayer)
	return tonumber(readScreenPlayData(pPlayer, "LifeDayFestival", "earned")) or 0
end

function LifeDayFestival:addTokens(pPlayer, amount)
	local total = self:getTokens(pPlayer) + amount

	writeScreenPlayData(pPlayer, "LifeDayFestival", "tokens", tostring(total))

	if (amount > 0) then
		writeScreenPlayData(pPlayer, "LifeDayFestival", "earned", tostring(self:getEarned(pPlayer) + amount))
	end

	return total
end

-- /festiveTokens: the tokens are a stored count, not an inventory item, so players check them here.
function LifeDayFestival:showTokens(pPlayer)
	if (pPlayer == nil or not SceneObject(pPlayer):isPlayerCreature()) then
		return
	end

	local earned = self:getEarned(pPlayer)
	local message = "Festive Tokens: you hold " .. self:getTokens(pPlayer) .. " (" .. earned .. " earned in all)."

	if (earned >= self.vaultUnlock) then
		message = message .. " The winter vault is open."
	else
		message = message .. " " .. (self.vaultUnlock - earned) .. " more earned tokens open the winter vault."
	end

	local untilAt = self:runningUntil()

	if (untilAt == nil) then
		message = message .. " The festival is over; tokens keep until next year."
	else
		message = message .. " Spend them with the Gift Keeper on Hydian Crossroads. The festival ends on " .. os.date("%B %d", untilAt) .. "."
	end

	CreatureObject(pPlayer):sendSystemMessage(message)
end

function LifeDayFestival:openKeeper(pNpc, pPlayer)
	if (pPlayer == nil or not SceneObject(pPlayer):isPlayerCreature()) then
		return 0
	end

	local untilAt = self:runningUntil()

	if (untilAt == nil) then
		CreatureObject(pPlayer):sendSystemMessage("The Life Day festival is over. Come back next year.")
		return 0
	end

	local sui = SuiListBox.new("LifeDayFestival", "keeperChosen")
	sui.setProperty("", "Size", "640,520")
	sui.setTitle("Life Day Gift Keeper")
	sui.setPrompt("Happy Life Day! You have " .. self:getTokens(pPlayer) .. " Festive Tokens. Earn them by opening the presents at "
		.. "the starports and on Hydian Crossroads (" .. self.presentTokens .. " tokens each, no daily limit) and by helping bring down Frostfang in the Hoth wampa cave ("
		.. self.frostfangTokens .. " tokens). The festival ends on " .. os.date("%B %d", untilAt) .. ". Pick Check my Festive Tokens to see your count, or a gift to buy it. "
		.. "The winter vault (Vault entries) opens once you have earned " .. self.vaultUnlock .. " tokens in all; you have earned " .. self:getEarned(pPlayer) .. ".")

	sui.add("Check my Festive Tokens", "")

	for i = 1, #self.shop do
		local item = self.shop[i]

		sui.add(item.name .. " - " .. item.cost .. " tokens", "")
	end

	sui.sendTo(pPlayer)

	return 0
end

function LifeDayFestival:keeperChosen(pPlayer, pSui, eventIndex, args)
	if (pPlayer == nil or eventIndex == 1) then
		return
	end

	local choice = tonumber(args)

	if (choice == nil) then
		return
	end

	-- entry 0 is "Check my Festive Tokens", the gifts follow it
	if (choice == 0) then
		self:showTokens(pPlayer)
		return
	end

	local item = self.shop[choice]

	if (item == nil) then
		return
	end

	if (not self:isRunning()) then
		CreatureObject(pPlayer):sendSystemMessage("The Life Day festival is over.")
		return
	end

	local tokens = self:getTokens(pPlayer)

	if (tokens < item.cost) then
		CreatureObject(pPlayer):sendSystemMessage("The " .. item.name .. " costs " .. item.cost .. " Festive Tokens. You have " .. tokens .. ".")
		return
	end

	local pInventory = SceneObject(pPlayer):getSlottedObject("inventory")

	if (pInventory == nil or SceneObject(pInventory):isContainerFullRecursive()) then
		CreatureObject(pPlayer):sendSystemMessage("Your inventory is full. Make some room and try again.")
		return
	end

	if (item.vault and self:getEarned(pPlayer) < self.vaultUnlock) then
		CreatureObject(pPlayer):sendSystemMessage("The winter vault opens once you have earned " .. self.vaultUnlock .. " Festive Tokens in all. You have earned " .. self:getEarned(pPlayer) .. ".")
		return
	end

	local pItem = nil

	if (item.group ~= nil) then
		if (createLoot(pInventory, item.group, 300, true) ~= 0) then
			pItem = pInventory
		end
	else
		pItem = giveItem(pInventory, item.template, -1)
	end

	if (pItem == nil) then
		CreatureObject(pPlayer):sendSystemMessage("The Gift Keeper could not find that gift. No tokens were taken.")
		return
	end

	local left = self:addTokens(pPlayer, -item.cost)

	CreatureObject(pPlayer):sendSystemMessage("You trade " .. item.cost .. " Festive Tokens for: " .. item.name .. ". You have " .. left .. " left.")
end

-----------------------------------------------------------------------------------------------
-- presents
-----------------------------------------------------------------------------------------------
function LifeDayFestival:spawnPresent(index)
	local place = self.presentPlaces[index]

	if (place == nil or not isZoneEnabled(place.zone) or not self:isRunning()) then
		return
	end

	local parent = 0

	if (place.cell ~= nil) then
		parent = place.cell
	elseif (place.stationCell ~= nil) then
		local pStation = getSceneObject(HydianCrossroads.stationId)
		local pCell = nil

		if (pStation ~= nil) then
			pCell = BuildingObject(pStation):getCell(place.stationCell)
		end

		if (pCell == nil) then
			printf("LifeDayFestival: no present at %s: the room is not loaded\n", place.label)
			return
		end

		parent = SceneObject(pCell):getObjectID()
	end

	local angle = math.rad(getRandomNumber(0, 359))
	local radius = place.rMin + (place.rMax - place.rMin) * getRandomNumber(0, 100) / 100
	local px = place.x + math.cos(angle) * radius
	local py = place.y + math.sin(angle) * radius

	local pPresent = spawnSceneObject(place.zone, self.presentTemplate, px, place.z, py, parent, math.rad(getRandomNumber(0, 359)))

	if (pPresent == nil) then
		printf("LifeDayFestival: could not place a present at %s\n", place.label)
		return
	end

	printf("LifeDayFestival: present %d at %s on %s: x %.1f z %.1f y %.1f%s\n", index, place.label, place.zone, px, place.z, py, parent ~= 0 and (" cell " .. parent) or "")

	SceneObject(pPresent):setCustomObjectName("Life Day Present")
	writeData("LifeDayFestival:present:" .. index, SceneObject(pPresent):getObjectID())
	writeStringData("LifeDayFestival:presentSpot:" .. SceneObject(pPresent):getObjectID(), tostring(index))
	createEvent(self.presentGlowMs, "LifeDayFestival", "glowPresent", nil, tostring(SceneObject(pPresent):getObjectID()))
end

-- a sparkle on every present every few seconds so it is easier to spot; it stops once the present is gone
function LifeDayFestival:glowPresent(pNil, arg)
	local id = tonumber(arg)

	if (id == nil) then
		return
	end

	local pPresent = getSceneObject(id)

	if (pPresent == nil or not self:isRunning()) then
		return
	end

	SceneObject(pPresent):playEffect(self.presentGlowEffect, "")
	createEvent(self.presentGlowMs, "LifeDayFestival", "glowPresent", nil, arg)
end

function LifeDayFestival:respawnPresent(pNil, arg)
	local index = tonumber(arg)

	if (index ~= nil) then
		self:spawnPresent(index)
	end
end

function LifeDayFestival:openPresent(pPresent, pPlayer)
	if (pPresent == nil or pPlayer == nil) then
		return 0
	end

	if (not self:isRunning()) then
		CreatureObject(pPlayer):sendSystemMessage("The Life Day festival is over.")
		return 0
	end

	local pInventory = SceneObject(pPlayer):getSlottedObject("inventory")

	if (pInventory == nil or SceneObject(pInventory):isContainerFullRecursive()) then
		CreatureObject(pPlayer):sendSystemMessage("Your inventory is full. Make some room and try again.")
		return 0
	end

	local credits = getRandomNumber(self.presentMinCredits, self.presentMaxCredits)
	CreatureObject(pPlayer):addCashCredits(credits, true)

	local total = self:addTokens(pPlayer, self.presentTokens)
	local message = "You open the present: " .. credits .. " credits and " .. self.presentTokens .. " Festive Tokens (" .. total .. " in all)."

	if (getRandomNumber(1, 100) <= self.presentGiftChance) then
		if (createLoot(pInventory, "g_life_day_gifts", 300, true) ~= 0) then
			message = message .. " There is a gift inside too, check your inventory."
		end
	end

	CreatureObject(pPlayer):sendSystemMessage(message)

	local presentId = SceneObject(pPresent):getObjectID()
	local index = readStringData("LifeDayFestival:presentSpot:" .. presentId)

	deleteStringData("LifeDayFestival:presentSpot:" .. presentId)
	SceneObject(pPresent):destroyObjectFromWorld()
	SceneObject(pPresent):destroyObjectFromDatabase()

	if (index ~= nil and index ~= "") then
		deleteData("LifeDayFestival:present:" .. index)
		createEvent(self.presentRespawnMs, "LifeDayFestival", "respawnPresent", nil, index)
	end

	return 0
end

LifeDayPresentMenuComponent = { }

function LifeDayPresentMenuComponent:fillObjectMenuResponse(pSceneObject, pMenuResponse, pPlayer)
	LuaObjectMenuResponse(pMenuResponse):addRadialMenuItem(16, 3, "Open Present")
end

function LifeDayPresentMenuComponent:handleObjectMenuSelect(pSceneObject, pPlayer, selectedID)
	if (selectedID ~= 16 and selectedID ~= 20) then
		return 0
	end

	return LifeDayFestival:openPresent(pSceneObject, pPlayer)
end

-----------------------------------------------------------------------------------------------
-- Frostfang
-----------------------------------------------------------------------------------------------
function LifeDayFestival:spawnFrostfang()
	local f = self.frostfang

	if (not isZoneEnabled(f.planet) or not self:isRunning()) then
		return
	end

	local existing = readData("LifeDayFestival:frostfang")

	if (existing ~= nil and existing ~= 0 and getSceneObject(existing) ~= nil) then
		return
	end

	local pBoss = spawnMobile(f.planet, "frostfang", 0, f.x, f.z, f.y, f.heading, f.cell)

	if (pBoss == nil) then
		printf("LifeDayFestival: could not spawn Frostfang, trying again in a minute\n")
		createEvent(60 * 1000, "LifeDayFestival", "respawnFrostfang", nil, "")
		return
	end

	writeData("LifeDayFestival:frostfang", SceneObject(pBoss):getObjectID())
	createObserver(OBJECTDESTRUCTION, "LifeDayFestival", "frostfangKilled", pBoss)
end

function LifeDayFestival:respawnFrostfang(pNil, arg)
	self:spawnFrostfang()
end

function LifeDayFestival:frostfangKilled(pBoss, pKiller)
	if (pBoss == nil) then
		return 1
	end

	deleteData("LifeDayFestival:frostfang")

	local dealers = CreatureObject(pBoss):getDamageDealerList()
	local names = {}

	if (dealers ~= nil) then
		for i = 1, #dealers do
			local pPlayer = dealers[i]

			if (pPlayer ~= nil and SceneObject(pPlayer):isPlayerCreature()) then
				local total = self:addTokens(pPlayer, self.frostfangTokens)

				names[#names + 1] = CreatureObject(pPlayer):getFirstName()
				CreatureObject(pPlayer):sendSystemMessage("Frostfang falls. You earn " .. self.frostfangTokens .. " Festive Tokens (" .. total .. " in all).")
			end
		end
	end

	createEvent(self.frostfangRespawnMs, "LifeDayFestival", "respawnFrostfang", nil, "")

	return 1
end

-----------------------------------------------------------------------------------------------
-- Life Day Crate
-----------------------------------------------------------------------------------------------
LifeDayCrateMenuComponent = { }

function LifeDayCrateMenuComponent:fillObjectMenuResponse(pSceneObject, pMenuResponse, pPlayer)
	LuaObjectMenuResponse(pMenuResponse):addRadialMenuItem(16, 3, "Open Life Day Crate")
end

function LifeDayCrateMenuComponent:handleObjectMenuSelect(pSceneObject, pPlayer, selectedID)
	if (selectedID ~= 16 and selectedID ~= 20) then
		return 0
	end

	if (pSceneObject == nil or pPlayer == nil) then
		return 0
	end

	if (not SceneObject(pSceneObject):isASubChildOf(pPlayer)) then
		CreatureObject(pPlayer):sendSystemMessage("The crate must be in your inventory to open it.")
		return 0
	end

	local pInventory = SceneObject(pPlayer):getSlottedObject("inventory")

	if (pInventory == nil) then
		return 0
	end

	if (SceneObject(pInventory):isContainerFullRecursive()) then
		CreatureObject(pPlayer):sendSystemMessage("Your inventory is full. Make some room and try again.")
		return 0
	end

	for i = 1, 3 do
		createLoot(pInventory, "g_life_day_gifts", 300, true)
	end

	createLoot(pInventory, "armor_attachments", 300, false)
	createLoot(pInventory, "clothing_attachments", 300, false)

	SceneObject(pSceneObject):destroyObjectFromWorld()
	SceneObject(pSceneObject):destroyObjectFromDatabase()
	CreatureObject(pPlayer):playEffect("clienteffect/level_granted.cef", "")
	CreatureObject(pPlayer):sendSystemMessage("Happy Life Day! The crate held three gifts and two attachments.")

	return 0
end

-----------------------------------------------------------------------------------------------
-- Frostfang's horn
-----------------------------------------------------------------------------------------------
LifeDayHornMenuComponent = { }

function LifeDayHornMenuComponent:fillObjectMenuResponse(pSceneObject, pMenuResponse, pPlayer)
	LuaObjectMenuResponse(pMenuResponse):addRadialMenuItem(16, 3, "Sound the Horn")
end

function LifeDayHornMenuComponent:handleObjectMenuSelect(pSceneObject, pPlayer, selectedID)
	if (selectedID ~= 16 and selectedID ~= 20) then
		return 0
	end

	if (pSceneObject == nil or pPlayer == nil) then
		return 0
	end

	if (not SceneObject(pSceneObject):isASubChildOf(pPlayer)) then
		CreatureObject(pPlayer):sendSystemMessage("The horn must be in your inventory to sound it.")
		return 0
	end

	return LifeDayFestival:soundHorn(pPlayer)
end

function LifeDayFestival:soundHorn(pPlayer)
	if (not self:isRunning()) then
		CreatureObject(pPlayer):sendSystemMessage("The horn is silent. Its magic only lasts while the Life Day festival does.")
		return 0
	end

	if (CreatureObject(pPlayer):isDead() or CreatureObject(pPlayer):isIncapacitated()) then
		return 0
	end

	if (SceneObject(pPlayer):getParentID() ~= 0) then
		CreatureObject(pPlayer):sendSystemMessage("Frostfang will not come indoors. Sound the horn outside.")
		return 0
	end

	local now = getTimestamp()
	local ready = tonumber(readScreenPlayData(pPlayer, "LifeDayFestival", "hornReady")) or 0

	if (now < ready) then
		local left = ready - now

		CreatureObject(pPlayer):sendSystemMessage("The horn is still cold. You can sound it again in " .. math.floor(left / 60) .. " minutes " .. (left % 60) .. " seconds.")
		return 0
	end

	local playerId = SceneObject(pPlayer):getObjectID()
	local existing = readData("LifeDayFestival:ally:" .. playerId)

	if (existing ~= nil and existing ~= 0 and getSceneObject(existing) ~= nil) then
		CreatureObject(pPlayer):sendSystemMessage("Frostfang is already fighting beside you.")
		return 0
	end

	local x = SceneObject(pPlayer):getWorldPositionX() + 3
	local z = SceneObject(pPlayer):getWorldPositionZ()
	local y = SceneObject(pPlayer):getWorldPositionY() + 3
	local pAlly = spawnMobile(SceneObject(pPlayer):getZoneName(), "frostfang_ally", 0, x, z, y, 0, 0)

	if (pAlly == nil) then
		CreatureObject(pPlayer):sendSystemMessage("Nothing answers the horn. Try again in a moment.")
		return 0
	end

	writeScreenPlayData(pPlayer, "LifeDayFestival", "hornReady", tostring(now + self.hornCooldownSeconds))

	local allyId = SceneObject(pAlly):getObjectID()

	writeData("LifeDayFestival:ally:" .. playerId, allyId)
	AiAgent(pAlly):setFollowObject(pPlayer)
	CreatureObject(pPlayer):sendSystemMessage("The horn sounds, and Frostfang answers. He will fight beside you for " .. self.allySeconds .. " seconds.")

	createEvent(self.allyTickMs, "LifeDayFestival", "allyTick", nil, allyId .. ":" .. playerId .. ":" .. math.floor(self.allySeconds * 1000 / self.allyTickMs))

	return 0
end

-- Every few seconds: send Frostfang at whatever creature the owner is fighting, and send him home when time is up, the
-- owner is gone or down, or the festival has ended.
function LifeDayFestival:allyTick(pNil, arg)
	local allyId, playerId, ticks = string.match(arg or "", "^(%d+):(%d+):(%d+)$")

	if (allyId == nil) then
		return
	end

	allyId = tonumber(allyId)
	playerId = tonumber(playerId)
	ticks = tonumber(ticks)

	local pAlly = getSceneObject(allyId)

	if (pAlly == nil) then
		deleteData("LifeDayFestival:ally:" .. playerId)
		return
	end

	local pPlayer = getSceneObject(playerId)
	local done = ticks <= 0 or pPlayer == nil or not self:isRunning()

	if (not done) then
		done = CreatureObject(pPlayer):isDead() or SceneObject(pAlly):getZoneName() ~= SceneObject(pPlayer):getZoneName()
	end

	if (done) then
		if (pPlayer ~= nil) then
			CreatureObject(pPlayer):sendSystemMessage("Frostfang fades into the snow.")
		end

		deleteData("LifeDayFestival:ally:" .. playerId)
		SceneObject(pAlly):destroyObjectFromWorld()
		return
	end

	local pTarget = CreatureObject(pPlayer):getMainDefender()

	if (pTarget ~= nil and SceneObject(pTarget):isAiAgent() and not CreatureObject(pTarget):isDead()) then
		AiAgent(pAlly):setDefender(pTarget)
	end

	createEvent(self.allyTickMs, "LifeDayFestival", "allyTick", nil, allyId .. ":" .. playerId .. ":" .. (ticks - 1))
end
