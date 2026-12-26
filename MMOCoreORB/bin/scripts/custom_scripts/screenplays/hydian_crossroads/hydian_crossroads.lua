-- Hydian Crossroads: a trade station where the Hydian Way meets the Corellian Run, built as the galaxy's market hub
-- (Crafting Guild branch, bazaar and bank terminals, a cantina, crafting stations, a cloning lab, and player vendors run
-- through the merchant registry in merchants.lua). Inside, players get every service a player city can offer: cantina
-- and hospital buffing and healing and all the city specialization bonuses (src/server/zone/objects/building/MarketStation.h).
--
-- The station is one of the twelve Chapter 8 "Nova Orion" stations in the dungeon2 world snapshot (building 14200869
-- at x 6000, y -2000). Server and client must load the same snapshot: the client reads dungeon2.ws from
-- mtg_patch_023.tre (it outranks mtg_planets.tre), so the server's copy in TRE_src/holocron/snapshot is that file. A building spawned from a script instead
-- could not take players in (the zone switch into its cells failed). It has 31 cells and three floors joined by
-- elevators in cell 27 (cell 1 cantina, cell 8 hangarbay2, cell 27 elevator: the room names come from
-- appearance/thm_spc_nebula_orion_station.pob). Positions are open floor next to the furniture listed for each room in
-- interiorlayout/chapter_8_space_station.ilf (mtg_patch_017.tre). Everything inside is in the
-- tables below: move or add entries and restart.
--
-- A shuttle pilot inside every starport (beside its ticket terminals) flies players up; the pilot in the arrival hall
-- flies them to any starport. The starports are in starports.lua, built by tools/hydian_starports.py.
-- Flip this to false to turn the whole station off.
HYDIAN_CROSSROADS_ENABLED = true

HydianCrossroads = ScreenPlay:new {
	numberOfActs = 1,

	stationName = "Hydian Crossroads",
	planet = "dungeon2",
	stationId = 14200869, -- snapshot building at x 6000, y -2000

	-- The station is neutral ground: a no-combat area this wide around it stops every attack inside (no PvP, no duels,
	-- creatures don't fight) and keeps dynamic spawns out. The rooms reach about 90 m from the centre.
	safeZoneRadius = 150,

	-- Where shuttle passengers arrive: { cell, x, z, y }
	arrival = { 8, 44.0, 0.8, -37.0 },

	-- The pilot inside who flies players to the starports, right beside the arrival point: { cell, x, z, y, heading }
	stationShuttle = { 8, 46.0, 0.8, -39.0, 225 },
	stationPilotName = "Space Station Shuttle Pilot",

	-- Elevator terminals in the lift shaft (cell 27), one per floor, each offering Up and Down (the combined terminal finds
	-- the floors itself), turned to face out from the wall. Each sits 0.8 m below its floor's wall panel (the building's
	-- elevator_panel props are at z 30.5, 0.4 and -29.5), so all three are in the same place on their floor:
	-- { template, x, z, y, heading }
	elevators = {
		{ "object/tangible/terminal/terminal_elevator.iff", 40.7, 29.7, 0.7, 270 },
		{ "object/tangible/terminal/terminal_elevator.iff", 40.7, -0.4, 0.7, 270 },
		{ "object/tangible/terminal/terminal_elevator.iff", 40.7, -30.3, 0.7, 270 },
	},

	-- Terminals: { template, name, cell, x, z, y, heading }
	terminals = {
		{ "object/tangible/terminal/terminal_bazaar.iff", "Galactic Exchange", 8, 50.0, 0.8, -31.0, 225 },
		{ "object/tangible/terminal/terminal_bazaar.iff", "Galactic Exchange", 8, 51.5, 0.8, -33.0, 225 },
		{ "object/tangible/terminal/terminal_bank.iff", "Crossroads Bank", 8, 53.0, 0.8, -35.0, 225 },
		{ "object/tangible/terminal/terminal_bank.iff", "Crossroads Bank", 1, 5.0, -0.8, 2.0, 250 },
		-- The cloning bay (cell 14, middle deck): the station is a cloning facility (its building template), and a clone
		-- stored here can be used from any ground planet. The room's own three cloning consoles are client-only
		-- decoration the server can't use; they stand 4.3 m from the middle of the ring of tubes, 90 degrees apart and
		-- facing the middle, and this one fills the empty fourth place in that pattern.
		{ "object/tangible/terminal/terminal_cloning.iff", "", 14, -14.06, 0.8, -43.27, 198 },
	},

	-- Crafting stations in the droid workshop (cell 15, bottom deck), one of each kind, 10 degrees apart on the
	-- workbench ledge (which runs from about 18 to 72 degrees round the room) and facing the middle of the room:
	-- { template, x, z, y, heading }. The weapon and clothing station models face 90 degrees off the other three, so
	-- they are turned to match. They are full player stations (complexity 100, so any schematic can be experimented on)
	-- set to the best station modifier a crafter can reach.
	craftingStations = {
		{ "object/tangible/crafting/station/weapon_station.iff", 18.58, -30.0, 8.66, 335 },
		{ "object/tangible/crafting/station/clothing_station.iff", 16.79, -30.0, 11.76, 325 },
		{ "object/tangible/crafting/station/food_station.iff", 14.50, -30.0, 14.50, 225 },
		{ "object/tangible/crafting/station/structure_station.iff", 11.76, -30.0, 16.79, 215 },
		{ "object/tangible/crafting/station/space_station.iff", 8.66, -30.0, 18.58, 205 },
	},
	craftingStationCell = 15,
	-- The top of a crafted station's "usemodifier" range (object/tangible/crafting/station/*_station.lua)
	craftingStationModifier = 15,

	-- People: { template, name ("" keeps the template's), cell, x, z, y, heading, mood }
	npcs = {
		-- The Crafting Guild lives here (it left the Aurilia village). Their dialogue in custom_scripts/screenplays/crafters_guild
		-- and mobile/crafters_guild/conversations.lua names these places, so move a trainer and its directions together.
		-- Ossa Tarlen: the cantina, seated on the couch by the south coffee table (world 5994, -2021), facing the table
		{ "crafting_guild_recruiter", "", 1, -5.44, 0, -21.56, 330, "npc_sitting_chair" },
		-- Tradesmaster: the hangar, by the supply crates where the shuttles land
		{ "trainer_craftingguild_tradesmaster", "", 8, 45.0, 0.8, -26.0, 185, "" },
		-- Quartermaster: the armory, among the weapon racks
		{ "trainer_craftingguild_quartermaster", "", 11, -47.6, 0.8, 24.9, 59, "" },
		-- Elder: the greenhouse on the top deck, by the garden benches
		{ "trainer_craftingguild_elder", "", 28, -7.9, 29.5, -4.8, 300, "" },

		-- The Crossroads Cantina
		-- The bartender takes a random name each time it spawns (the stock bartender template does that)
		-- behind the round centre bar, between its bottle display and the customers' tables, facing out
		{ "bartender", "", 1, -2.3, -0.5, 2.3, 315, "" },

		-- Every profession trainer and every kind of junk dealer, each in the room that suits them. Spots are open floor at
		-- least 2.3 m from the room's furniture (interiorlayout/chapter_8_space_station.ilf) and 2.5 m inside its walls,
		-- facing the middle of the room; floors are those of the furniture in each room.
		-- The armory: the weapon trainers, among the racks beside the Quartermaster
		{ "trainer_1hsword", "", 11, -39.3, 0.8, 30.0, 306, "" },
		{ "trainer_2hsword", "", 11, -38.3, 0.8, 27.5, 325, "" },
		{ "trainer_polearm", "", 11, -41.8, 0.8, 31.0, 88, "" },
		{ "trainer_unarmed", "", 11, -39.8, 0.8, 33.0, 206, "" },
		{ "trainer_brawler", "", 11, -36.8, 0.8, 31.5, 263, "" },
		{ "trainer_pistol", "", 11, -41.3, 0.8, 28.0, 10, "" },
		{ "trainer_carbine", "", 11, -35.8, 0.8, 26.5, 313, "" },
		{ "trainer_rifleman", "", 11, -40.3, 0.8, 25.5, 355, "" },
		{ "trainer_marksman", "", 11, -44.8, 0.8, 31.0, 89, "" },
		{ "trainer_commando", "", 11, -42.8, 0.8, 33.5, 140, "" },
		-- The medical bay: the healing trainers
		{ "trainer_medic", "", 12, -57.1, -1.0, 0.0, 271, "" },
		{ "trainer_doctor", "", 12, -54.1, -1.0, 0.0, 270, "" },
		{ "trainer_combatmedic", "", 12, -60.1, -1.0, 0.5, 111, "" },
		{ "trainer_bioengineer", "", 12, -46.6, -1.0, 10.5, 229, "" },
		-- The droid workshop: the trades that build things
		{ "trainer_droidengineer", "", 15, -0.5, -30.0, -15.4, 11, "" },
		{ "trainer_weaponsmith", "", 15, 15.5, -30.0, 0.6, 285, "" },
		{ "trainer_armorsmith", "", 15, -14.0, -30.0, 5.1, 94, "" },
		{ "trainer_architect", "", 15, -15.5, -30.0, 0.6, 80, "" },
		-- The offices (Inaldra): the business and clothing trainers
		{ "trainer_merchant", "", 10, -22.2, 0.8, 48.5, 104, "" },
		{ "trainer_politician", "", 10, -21.7, 0.8, 45.5, 78, "" },
		{ "trainer_tailor", "", 10, -14.2, 0.8, 41.5, 345, "" },
		{ "trainer_artisan", "", 10, -13.7, 0.8, 44.5, 321, "" },
		-- The cantina: the entertainers and the image designer
		{ "trainer_dancer", "", 1, -13.2, 0.0, -4.5, 77, "" },
		{ "trainer_musician", "", 1, -1.7, 0.0, -14.0, 359, "" },
		{ "trainer_entertainer", "", 1, -14.2, 0.0, -1.0, 94, "" },
		{ "trainer_imagedesigner", "", 1, -8.7, 0.0, -10.0, 40, "" },
		-- The greenhouse: the outdoor and cooking trainers
		{ "trainer_ranger", "", 28, 19.4, 29.5, 0.0, 269, "" },
		{ "trainer_scout", "", 28, -11.6, 29.5, 21.5, 202, "" },
		{ "trainer_creaturehandler", "", 28, 16.4, 29.5, 0.5, 268, "" },
		{ "trainer_chef", "", 28, 13.4, 29.5, 0.5, 268, "" },
		-- Hangar bay 1: the ship and frontier trainers
		{ "trainer_shipwright", "", 6, 68.0, 0.8, 36.7, 280, "" },
		{ "trainer_smuggler", "", 6, 65.0, 0.8, 33.2, 295, "" },
		{ "trainer_bountyhunter", "", 6, 63.0, 0.8, 31.2, 305, "" },
		{ "trainer_squadleader", "", 6, 70.0, 0.8, 38.7, 274, "" },
		-- The quiet side room off the lower hall: the Grey Jedi trainers
		{ "trainer_combatjedigray", "", 25, -35.8, -29.2, -26.3, 234, "" },
		{ "trainer_combatjedigrayelder", "", 25, -43.8, -29.2, -30.8, 120, "" },
		{ "trainer_combatjedigrayelderrank", "", 25, -37.3, -29.2, -31.3, 269, "" },
		{ "trainer_combatjedigrayelderrankcouncil", "", 25, -41.3, -29.2, -32.3, 302, "" },
		-- Cargo bay 1: junk dealers who buy general goods
		{ "junk_dealer", "", 20, 50.4, -29.2, -35.2, 139, "" },
		{ "junk_nado", "", 20, 53.4, -29.2, -37.2, 163, "" },
		{ "junk_jawa", "", 20, 55.9, -29.2, -38.2, 236, "" },
		{ "junk_nathan", "", 20, 47.9, -29.2, -34.2, 130, "" },
		{ "junk_dender", "", 20, 58.9, -29.2, -37.7, 250, "" },
		-- Cargo bay 2: junk dealers for finery, Corsec and Jedi relics
		{ "junk_sheani", "", 21, 53.3, -29.2, 37.9, 289, "" },
		{ "junk_malik", "", 21, 49.8, -29.2, 35.4, 316, "" },
		{ "junk_quich", "", 21, 47.8, -29.2, 32.4, 339, "" },
		-- The lower storeroom, out of the way: the weapon fences (arms)
		{ "junk_lila", "", 24, -16.7, -29.2, 51.8, 161, "" },
		{ "junk_ollobo", "", 24, -13.2, -29.2, 41.8, 340, "" },
		{ "junk_reggi", "", 24, -17.7, -29.2, 49.3, 139, "" },
		{ "junk_sneg", "", 24, -14.2, -29.2, 49.8, 186, "" },
	},
}

registerScreenPlay("HydianCrossroads", true)

function HydianCrossroads:start()
	if (not HYDIAN_CROSSROADS_ENABLED) then
		return
	end

	for i = 1, #HydianStarports, 1 do
		self:spawnGroundShuttle(HydianStarports[i])
	end

	if (isZoneEnabled(self.planet)) then
		self:spawnStation()
	end
end

function HydianCrossroads:spawnStation()
	local pStation = getSceneObject(self.stationId)

	if (pStation == nil or not SceneObject(pStation):isBuildingObject()) then
		Logger:log("Hydian Crossroads: snapshot station " .. self.stationId .. " is not loaded (is the server's dungeon2.ws the client's copy?)", LT_INFO)
		return
	end

	writeData("HydianCrossroads:station", SceneObject(pStation):getObjectID())
	-- Vendor rights, the city bonuses and station cloning in the server (MarketStation.h) look the station up by this.
	setQuestStatus("HydianMerchants:station", tostring(SceneObject(pStation):getObjectID()))

	local stationX = SceneObject(pStation):getWorldPositionX()
	local stationZ = SceneObject(pStation):getWorldPositionZ()
	local stationY = SceneObject(pStation):getWorldPositionY()
	local pSafeZone = spawnActiveArea(self.planet, "object/active_area.iff", stationX, stationZ, stationY, self.safeZoneRadius, 0)

	if (pSafeZone ~= nil) then
		ActiveArea(pSafeZone):setNoCombatArea(true)
		ActiveArea(pSafeZone):setNoSpawnArea(true)
	else
		Logger:log("Hydian Crossroads: could not create the no-combat area around the station", LT_INFO)
	end

	local placed = 0

	for i = 1, #self.elevators, 1 do
		local e = self.elevators[i]

		if (self:spawnInCell(pStation, e[1], 27, e[2], e[3], e[4], e[5], "") ~= nil) then
			placed = placed + 1
		end
	end

	for i = 1, #self.terminals, 1 do
		local t = self.terminals[i]

		if (self:spawnInCell(pStation, t[1], t[3], t[4], t[5], t[6], t[7], t[2]) ~= nil) then
			placed = placed + 1
		end
	end

	for i = 1, #self.craftingStations, 1 do
		local c = self.craftingStations[i]
		local pCraftingStation = self:spawnInCell(pStation, c[1], self.craftingStationCell, c[2], c[3], c[4], c[5], "")

		if (pCraftingStation ~= nil) then
			setCraftingStationEffectiveness(pCraftingStation, self.craftingStationModifier)
			placed = placed + 1
		end
	end

	for i = 1, #self.npcs, 1 do
		local n = self.npcs[i]
		local pCell = BuildingObject(pStation):getCell(n[3])

		if (pCell ~= nil) then
			local pNpc = spawnMobile(self.planet, n[1], 0, n[4], n[5], n[6], n[7], SceneObject(pCell):getObjectID())

			if (pNpc ~= nil) then
				placed = placed + 1
				self:holdStill(pNpc)

				if (n[2] ~= "") then
					SceneObject(pNpc):setCustomObjectName(n[2])
				end

				if (n[8] ~= "") then
					self:setMoodString(pNpc, n[8])
				end
			end
		end
	end

	local s = self.stationShuttle
	local pCell = BuildingObject(pStation):getCell(s[1])

	if (pCell ~= nil) then
		local pPilot = spawnMobile(self.planet, "commoner_technician", 0, s[2], s[3], s[4], s[5], SceneObject(pCell):getObjectID())

		if (pPilot ~= nil) then
			placed = placed + 1
			self:holdStill(pPilot)
			self:makePilot(pPilot, self.stationPilotName, "flyHome")
		end
	end

	Logger:log("Hydian Crossroads: station spawned with " .. placed .. " objects and people inside", LT_INFO)
end

-- Station NPCs stand where they're put: some templates (the stock bartender) would otherwise wander the room on a city
-- patrol and catch on the furniture. Same as the stock city screenplays do for their fixed NPCs.
function HydianCrossroads:holdStill(pNpc)
	AiAgent(pNpc):addObjectFlag(AI_STATIC)

	if (CreatureObject(pNpc):getPvpStatusBitmask() == 0) then
		CreatureObject(pNpc):clearOptionBit(AIENABLED)
	end
end

function HydianCrossroads:spawnInCell(pStation, template, cellNumber, x, z, y, heading, name)
	local pCell = BuildingObject(pStation):getCell(cellNumber)

	if (pCell == nil) then
		return nil
	end

	local pObject = spawnSceneObject(self.planet, template, x, z, y, SceneObject(pCell):getObjectID(), math.rad(heading))

	if (pObject ~= nil and name ~= "") then
		SceneObject(pObject):setCustomObjectName(name)
	end

	return pObject
end

-- s is a HydianStarports entry: the pilot stands in the starport, beside its ticket terminals.
function HydianCrossroads:spawnGroundShuttle(s)
	if (not isZoneEnabled(s[2]) or not isZoneEnabled(self.planet)) then
		return
	end

	if (s[7] ~= 0 and getSceneObject(s[7]) == nil) then
		Logger:log("Hydian Crossroads: no shuttle pilot at " .. s[3] .. ", its starport cell " .. s[7] .. " is not loaded", LT_INFO)
		return
	end

	local pPilot = spawnMobile(s[2], "commoner_technician", 0, s[8], s[9], s[10], s[11], s[7])

	if (pPilot ~= nil) then
		self:holdStill(pPilot)
		self:makePilot(pPilot, "Shuttle to " .. self.stationName, "flyToStation")
	end
end

-- Any radial choice on a pilot (Talk included) starts the flight.
function HydianCrossroads:makePilot(pPilot, name, handler)
	CreatureObject(pPilot):setOptionsBitmask(264)
	SceneObject(pPilot):setCustomObjectName(name)
	createObserver(OBJECTRADIALUSED, "HydianCrossroads", handler, pPilot)
end

function HydianCrossroads:flyToStation(pPilot, pPlayer)
	if (pPlayer == nil or not SceneObject(pPlayer):isPlayerCreature()) then
		return 0
	end

	if (CreatureObject(pPlayer):isInCombat()) then
		CreatureObject(pPlayer):sendSystemMessage("You can't board the shuttle while in combat.")
		return 0
	end

	if (getSceneObject(readData("HydianCrossroads:station")) == nil) then
		CreatureObject(pPlayer):sendSystemMessage("The shuttle to " .. self.stationName .. " isn't flying right now.")
		return 0
	end

	CreatureObject(pPlayer):sendSystemMessage("Welcome aboard. Next stop: " .. self.stationName .. ".")

	-- The move happens a moment later, outside the radial menu's locks, as the Corellian Corvette does it; a zone
	-- switch made from inside the radial handler never happens.
	createEvent(1000, "HydianCrossroads", "transportToStation", pPlayer, "")

	return 0
end

function HydianCrossroads:transportToStation(pPlayer)

	if (pPlayer == nil) then
		return
	end

	local pStation = getSceneObject(readData("HydianCrossroads:station"))

	if (pStation == nil) then
		return
	end

	local a = self.arrival
	local pCell = BuildingObject(pStation):getCell(a[1])

	if (pCell == nil) then
		return
	end

	if (CreatureObject(pPlayer):isRidingMount()) then
		CreatureObject(pPlayer):dismount()
	end

	-- SceneObject() reuses one shared wrapper, so the cell id has to be read before the wrapper is pointed at the
	-- player; read inline it re-points the wrapper at the cell and the cell gets moved instead of the player.
	local cellID = SceneObject(pCell):getObjectID()

	SceneObject(pPlayer):switchZone(self.planet, a[2], a[3], a[4], cellID)
end

-- The flight home is picked in two steps: a planet, then one of its starports.
function HydianCrossroads:flyHome(pPilot, pPlayer)

	if (pPlayer == nil or not SceneObject(pPlayer):isPlayerCreature()) then
		return 0
	end

	local planets = {}
	local seen = {}

	for i = 1, #HydianStarports, 1 do
		local s = HydianStarports[i]

		if (not seen[s[2]] and isZoneEnabled(s[2])) then
			seen[s[2]] = true
			table.insert(planets, s[2])
		end
	end

	local sui = SuiListBox.new("HydianCrossroads", "choosePlanet")
	sui.setTitle(self.stationPilotName)
	sui.setPrompt("Which planet are you headed for?")

	for i = 1, #planets, 1 do
		sui.add(self:planetLabel(planets[i]), "")
	end

	writeStringData(SceneObject(pPlayer):getObjectID() .. ":hydianPlanets", table.concat(planets, ","))
	sui.sendTo(pPlayer)

	return 0
end

function HydianCrossroads:planetLabel(planet)
	for i = 1, #HydianStarports, 1 do
		if (HydianStarports[i][2] == planet) then
			return HydianStarports[i][1]
		end
	end

	return planet
end

function HydianCrossroads:choosePlanet(pPlayer, pSui, eventIndex, rowIndex)
	if (pPlayer == nil or eventIndex == 1) then
		return
	end

	local playerId = SceneObject(pPlayer):getObjectID()
	local planets = {}

	for planet in string.gmatch(readStringData(playerId .. ":hydianPlanets") or "", "([^,]+)") do
		table.insert(planets, planet)
	end

	local planet = planets[tonumber(rowIndex) + 1]

	if (planet == nil) then
		return
	end

	local rows = {}
	local sui = SuiListBox.new("HydianCrossroads", "chooseDestination")
	sui.setTitle(self.stationPilotName)
	sui.setPrompt("Which starport on " .. self:planetLabel(planet) .. "?")

	for i = 1, #HydianStarports, 1 do
		if (HydianStarports[i][2] == planet) then
			sui.add(HydianStarports[i][3], "")
			table.insert(rows, i)
		end
	end

	writeStringData(playerId .. ":hydianStarports", table.concat(rows, ","))
	sui.sendTo(pPlayer)
end

function HydianCrossroads:chooseDestination(pPlayer, pSui, eventIndex, rowIndex)
	if (pPlayer == nil or eventIndex == 1) then
		return
	end

	local rows = {}

	for index in string.gmatch(readStringData(SceneObject(pPlayer):getObjectID() .. ":hydianStarports") or "", "([^,]+)") do
		table.insert(rows, index)
	end

	local index = rows[tonumber(rowIndex) + 1]
	local d = index and HydianStarports[tonumber(index)]

	if (d == nil) then
		return
	end

	if (not isZoneEnabled(d[2])) then
		CreatureObject(pPlayer):sendSystemMessage("That shuttle isn't flying right now.")
		return
	end

	CreatureObject(pPlayer):sendSystemMessage("Next stop: " .. d[3] .. ", " .. d[1] .. ".")
	createEvent(1000, "HydianCrossroads", "transportHome", pPlayer, index)
end

function HydianCrossroads:transportHome(pPlayer, indexString)
	local d = HydianStarports[tonumber(indexString)]

	if (pPlayer == nil or d == nil) then
		return
	end

	SceneObject(pPlayer):switchZone(d[2], d[4], d[5], d[6], 0)
end
