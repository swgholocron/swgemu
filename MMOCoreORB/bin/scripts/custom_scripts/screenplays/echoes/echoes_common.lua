-- Shared state, helpers and the hook into the stock village Glowing screenplay.

local atan2 = math.atan2 or math.atan

Echoes = ScreenPlay:new {
	stateName = "EchoesProgress",

	-- Progress bits (shard bits 2..32 come from EchoesConfig.shards)
	STARTED = 1,
	HERMIT_MET = 64,
	TRIAL_RESTRAINT = 128,
	TRIAL_COMPASSION = 256,
	TRIAL_PERCEPTION = 512,
	COMPLETE = 1024,

	ALL_SHARDS = 2 + 4 + 8 + 16 + 32,
	ALL_TRIALS = 128 + 256 + 512,
	TOTAL_ECHOES = 7,

	coreTemplate = "object/tangible/jedi/echo_core.iff",
	restoredTemplate = "object/tangible/jedi/echo_restored.iff",
	foundEffect = "clienteffect/pl_force_absorb_self.cef",
}

registerScreenPlay("Echoes", true)

function Echoes:isEnabled()
	return JEDI_SYSTEM_CUSTOM ~= nil and jediUnlockSystem == JEDI_SYSTEM_CUSTOM
end

function Echoes:start()
	if (not self:isEnabled()) then
		return
	end

	self:spawnPois()

	local pArchivist = self:spawnStaticNpc(EchoesConfig.archivist, "echoes_archivist")
	self:spawnStaticNpc(EchoesConfig.hermit, "echoes_hermit")

	if (pArchivist ~= nil) then
		self:spawnArchivistCampfire(pArchivist)
	end
end

-- The planet map captures an object's name when it enters the world, so rename the marker and then
-- re-enter it with switchZone (height 0 also drops it onto the terrain).
function Echoes:spawnPois()
	for _, poi in ipairs(EchoesConfig.pois or {}) do
		if (isZoneEnabled(poi.planet)) then
			local pMarker = spawnSceneObject(poi.planet, "object/static/structure/dantooine/echo_ruins_marker.iff", poi.x, 0, poi.y, 0, 0)

			if (pMarker ~= nil) then
				SceneObject(pMarker):setCustomObjectName(poi.name)
				SceneObject(pMarker):switchZone(poi.planet, poi.x, 0, poi.y, 0)
			else
				printLuaError("Echoes: failed to spawn POI " .. poi.name)
			end
		end
	end
end

-- Same fire and spit layout as the village Sith camp, offsets relative to the fire.
Echoes.campfirePieces = {
	{ "object/static/structure/general/campfire_fresh.iff", 0, 0, 0 },
	{ "object/static/structure/general/camp_spit_s01.iff", -0.58, -0.09, 83.59 },
	{ "object/static/structure/general/camp_spit_s01.iff", 0.46, 0.20, 63.79 },
	{ "object/static/structure/general/camp_spit_s01.iff", 0.03, -0.71, -24.13 },
}

function Echoes:spawnArchivistCampfire(pArchivist)
	local loc = EchoesConfig.archivist
	local dist = EchoesConfig.archivistCampfireDistance or 0

	if (dist <= 0) then
		return
	end

	local facing = math.rad(loc.heading)
	local fireX = loc.x + dist * math.sin(facing)
	local fireY = loc.y + dist * math.cos(facing)

	for _, piece in ipairs(self.campfirePieces) do
		local x = fireX + piece[2]
		local y = fireY + piece[3]

		spawnSceneObject(loc.planet, piece[1], x, getTerrainHeight(pArchivist, x, y), y, 0, math.rad(piece[4]))
	end
end

-- spawnMobile does not snap to the ground, so spawn, read the terrain under the npc and move it there.
function Echoes:spawnStaticNpc(loc, template)
	if (not isZoneEnabled(loc.planet)) then
		return nil
	end

	local pNpc = spawnMobile(loc.planet, template, 0, loc.x, 0, loc.y, loc.heading, 0)

	if (pNpc == nil) then
		printLuaError("Echoes: failed to spawn " .. template)
		return nil
	end

	SceneObject(pNpc):teleport(loc.x, getTerrainHeight(pNpc, loc.x, loc.y), loc.y, 0)

	return pNpc
end

---------------------------------------------------------------------------
-- Progress state
---------------------------------------------------------------------------
function Echoes:hasState(pPlayer, bit)
	return CreatureObject(pPlayer):hasScreenPlayState(bit, self.stateName)
end

function Echoes:setState(pPlayer, bit)
	CreatureObject(pPlayer):setScreenPlayState(bit, self.stateName)
	self:refreshCoreName(pPlayer)
end

-- The holocron's name shows progress in the inventory, on hover and when examined.
function Echoes:getCoreName(pPlayer)
	if (self:hasAllShards(pPlayer) and self:hasState(pPlayer, self.HERMIT_MET)) then
		return "Shattered Holocron (Trials " .. self:getTrialsPassed(pPlayer) .. " of 3)"
	end

	return "Shattered Holocron (" .. self:getEchoCount(pPlayer) .. " of " .. self.TOTAL_ECHOES .. " echoes)"
end

function Echoes:refreshCoreName(pPlayer)
	local pInventory = self:getInventory(pPlayer)

	if (pInventory == nil or not self:hasState(pPlayer, self.STARTED)) then
		return
	end

	local pCore = getContainerObjectByTemplate(pInventory, self.coreTemplate, true)

	if (pCore ~= nil) then
		SceneObject(pCore):setCustomObjectName(self:getCoreName(pPlayer))
	end
end

function Echoes:hasAllShards(pPlayer)
	for i = 1, #EchoesConfig.shards, 1 do
		if (not self:hasState(pPlayer, EchoesConfig.shards[i].bit)) then
			return false
		end
	end

	return true
end

function Echoes:getShardCount(pPlayer)
	local count = 0

	for i = 1, #EchoesConfig.shards, 1 do
		if (self:hasState(pPlayer, EchoesConfig.shards[i].bit)) then
			count = count + 1
		end
	end

	return count
end

-- Echoes felt: the core itself + shards found + Oren's shard once complete.
function Echoes:getEchoCount(pPlayer)
	if (not self:hasState(pPlayer, self.STARTED)) then
		return 0
	end

	local count = 1 + self:getShardCount(pPlayer)

	if (self:hasState(pPlayer, self.COMPLETE)) then
		count = count + 1
	end

	return count
end

function Echoes:getTrialsPassed(pPlayer)
	local count = 0

	for _, bit in ipairs({ self.TRIAL_RESTRAINT, self.TRIAL_COMPASSION, self.TRIAL_PERCEPTION }) do
		if (self:hasState(pPlayer, bit)) then
			count = count + 1
		end
	end

	return count
end

---------------------------------------------------------------------------
-- Eligibility
---------------------------------------------------------------------------
function Echoes:getMasterCount(pPlayer)
	local pGhost = CreatureObject(pPlayer):getPlayerObject()

	if (pGhost == nil) then
		return 0
	end

	local badges = getBadgeListByType("master")
	local count = 0

	for i = 1, #badges, 1 do
		if (PlayerObject(pGhost):hasBadge(badges[i])) then
			count = count + 1
		end
	end

	return count
end

function Echoes:isGlowing(pPlayer)
	return VillageJediManagerCommon.hasJediProgressionScreenPlayState(pPlayer, VILLAGE_JEDI_PROGRESSION_GLOWING)
end

function Echoes:isEligible(pPlayer)
	if (not self:isEnabled()) then
		return false
	end

	-- Set from the GM tools (/gmFsVillage) for testing.
	if (readScreenPlayData(pPlayer, "Echoes", "gmBypass") == "1") then
		return true
	end

	if (self:isGlowing(pPlayer) and not EchoesConfig.cosmeticForGlowing) then
		return false
	end

	return self:getMasterCount(pPlayer) >= EchoesConfig.minMasterProfessions
end

---------------------------------------------------------------------------
-- Account-wide completion (alts skip straight to the Hermit)
---------------------------------------------------------------------------
function Echoes:getAccountKey(pPlayer)
	local pGhost = CreatureObject(pPlayer):getPlayerObject()

	if (pGhost == nil) then
		return nil
	end

	return "EchoesAccount:" .. PlayerObject(pGhost):getAccountID()
end

function Echoes:hasAccountCompletion(pPlayer)
	local key = self:getAccountKey(pPlayer)

	if (key == nil) then
		return false
	end

	local status = getQuestStatus(key)

	return status ~= nil and status ~= ""
end

function Echoes:setAccountCompletion(pPlayer)
	local key = self:getAccountKey(pPlayer)

	if (key ~= nil) then
		setQuestStatus(key, "1")
	end
end

---------------------------------------------------------------------------
-- Items
---------------------------------------------------------------------------
function Echoes:getInventory(pPlayer)
	return SceneObject(pPlayer):getSlottedObject("inventory")
end

-- Inventory (and anything inside it) or the bank.
function Echoes:hasCore(pPlayer)
	for _, slot in ipairs({ "inventory", "bank" }) do
		local pContainer = SceneObject(pPlayer):getSlottedObject(slot)

		if (pContainer ~= nil and getContainerObjectByTemplate(pContainer, self.coreTemplate, true) ~= nil) then
			return true
		end
	end

	return false
end

-- Fail safe: a player still on the quest who has lost the holocron gets it back.
-- Never creates a second one, and does nothing before the Archivist hands it over or after completion.
function Echoes:restoreLostCore(pPlayer)
	if (pPlayer == nil or not self:isEnabled()) then
		return
	end

	if (not self:hasState(pPlayer, self.STARTED) or self:hasState(pPlayer, self.COMPLETE)) then
		return
	end

	if (self:hasCore(pPlayer)) then
		return
	end

	if (self:giveCore(pPlayer, true)) then
		self:echoMessage(pPlayer, "Something tugs at your pack. The holocron has found its way back to you.")
	end
end

-- The restored holocron the character owns, or nil. Finds it by its recorded object ID wherever it is (a house, a
-- bag, the bank), then falls back to searching the inventory and bank for older characters with no record.
function Echoes:findRestored(pPlayer)
	local recorded = tonumber(readScreenPlayData(pPlayer, "Echoes", "restoredID"))

	if (recorded ~= nil and recorded ~= 0) then
		local pRecorded = getSceneObject(recorded)

		-- A deleted item can linger in memory for a moment, but it no longer sits in any container.
		if (pRecorded ~= nil and SceneObject(pRecorded):getParent() ~= nil and SceneObject(pRecorded):getTemplateObjectPath() == self.restoredTemplate) then
			return pRecorded
		end
	end

	for _, slot in ipairs({ "inventory", "bank" }) do
		local pContainer = SceneObject(pPlayer):getSlottedObject(slot)
		local pFound = pContainer ~= nil and getContainerObjectByTemplate(pContainer, self.restoredTemplate, true) or nil

		if (pFound ~= nil) then
			writeScreenPlayData(pPlayer, "Echoes", "restoredID", tostring(SceneObject(pFound):getObjectID()))
			return pFound
		end
	end

	return nil
end

-- Gives Ilyra's Restored Holocron unless the character already owns one. Returns true when a new one was created.
function Echoes:giveRestored(pPlayer)
	if (self:findRestored(pPlayer) ~= nil) then
		return false
	end

	local pInventory = self:getInventory(pPlayer)

	if (pInventory == nil) then
		return false
	end

	local pRestored = giveItem(pInventory, self.restoredTemplate, -1, true)

	if (pRestored == nil) then
		return false
	end

	SceneObject(pRestored):setCustomObjectName("Ilyra's Restored Holocron")
	writeScreenPlayData(pPlayer, "Echoes", "restoredID", tostring(SceneObject(pRestored):getObjectID()))

	return true
end

-- Fail safe: a character that finished the unlock and has lost or deleted the restored holocron gets it back.
function Echoes:restoreLostRestored(pPlayer)
	if (pPlayer == nil or not self:hasState(pPlayer, self.COMPLETE)) then
		return
	end

	if (self:giveRestored(pPlayer)) then
		self:echoMessage(pPlayer, "A familiar weight settles into your pack. Ilyra's holocron has returned to you.")
	end
end

function Echoes:checkCoreOnLogin(pPlayer)
	if (pPlayer == nil) then
		return
	end

	self:restoreLostCore(pPlayer)
	self:restoreLostRestored(pPlayer)
	self:awardMissedBadges(pPlayer)
	self:refreshMysteryWaypoints(pPlayer, true)
end

function Echoes:isInventoryFull(pPlayer)
	local pInventory = self:getInventory(pPlayer)

	return pInventory == nil or SceneObject(pInventory):isContainerFullRecursive()
end

-- overload: place it even if the inventory is full (used by the fail safe).
function Echoes:giveCore(pPlayer, overload)
	local pInventory = self:getInventory(pPlayer)

	if (pInventory == nil) then
		return false
	end

	local pCore = giveItem(pInventory, self.coreTemplate, -1, overload == true)

	if (pCore == nil) then
		return false
	end

	SceneObject(pCore):setCustomObjectName("Shattered Holocron")
	self:refreshCoreName(pPlayer)
	CreatureObject(pPlayer):sendSystemMessage("You receive a Shattered Holocron. Use it to attune to the echoes it is searching for.")

	return true
end

---------------------------------------------------------------------------
-- Direction and distance
---------------------------------------------------------------------------
local COMPASS = { "north", "northeast", "east", "southeast", "south", "southwest", "west", "northwest" }

function Echoes:getDistance(pPlayer, x, y)
	local dx = x - SceneObject(pPlayer):getWorldPositionX()
	local dy = y - SceneObject(pPlayer):getWorldPositionY()

	return math.sqrt(dx * dx + dy * dy)
end

function Echoes:getDirection(pPlayer, x, y)
	local dx = x - SceneObject(pPlayer):getWorldPositionX()
	local dy = y - SceneObject(pPlayer):getWorldPositionY()
	local degrees = math.deg(atan2(dx, dy))

	if (degrees < 0) then
		degrees = degrees + 360
	end

	return COMPASS[math.floor((degrees + 22.5) / 45) % 8 + 1]
end

-- Spawns a mobile on the ground a random distance away from the player.
function Echoes:spawnNear(pPlayer, template, minDist, maxDist)
	local angle = math.rad(getRandomNumber(0, 359))
	local dist = getRandomNumber(minDist, maxDist)
	local x = SceneObject(pPlayer):getWorldPositionX() + dist * math.sin(angle)
	local y = SceneObject(pPlayer):getWorldPositionY() + dist * math.cos(angle)
	local z = getTerrainHeight(pPlayer, x, y)

	return spawnMobile(SceneObject(pPlayer):getZoneName(), template, 0, x, z, y, getRandomNumber(0, 359), 0)
end

function Echoes:despawn(objectID)
	local pObj = getSceneObject(objectID)

	if (pObj == nil) then
		return
	end

	if (SceneObject(pObj):isCreatureObject() and CreatureObject(pObj):isDead()) then
		return
	end

	SceneObject(pObj):destroyObjectFromWorld()
end

function Echoes:echoMessage(pPlayer, text)
	CreatureObject(pPlayer):sendSystemMessage("[Holocron] " .. text)
end

---------------------------------------------------------------------------
-- Village hook: in CUSTOM mode badges no longer make players glow
---------------------------------------------------------------------------
local stockGlowingLogin = Glowing.onPlayerLoggedIn
local stockGlowingBadge = Glowing.badgeAwardedEventHandler
local stockGlowingStatus = Glowing.checkForceStatusCommand

function Glowing:onPlayerLoggedIn(pPlayer)
	if (not Echoes:isEnabled()) then
		return stockGlowingLogin(self, pPlayer)
	end

	dropObserver(BADGEAWARDED, "Glowing", "badgeAwardedEventHandler", pPlayer)

	-- Give the inventory a moment to load before checking for a lost holocron.
	createEvent(10 * 1000, "Echoes", "checkCoreOnLogin", pPlayer, "")
end

function Glowing:badgeAwardedEventHandler(pPlayer, pPlayer2, badgeNumber)
	if (pPlayer == nil) then
		return 0
	end

	-- Stops the intro from being started twice if the player already glows.
	if (Echoes:isEnabled() or self:isGlowing(pPlayer)) then
		return 1
	end

	return stockGlowingBadge(self, pPlayer, pPlayer2, badgeNumber)
end

function Glowing:checkForceStatusCommand(pPlayer)
	if (not Echoes:isEnabled()) then
		return stockGlowingStatus(self, pPlayer)
	end

	Echoes:sendForceStatus(pPlayer)
end

function Echoes:sendForceStatus(pPlayer)
	local player = CreatureObject(pPlayer)
	local msg

	-- An alt inherits glowing from another character on the account a few seconds after login
	-- (village_account_access.lua); read the account flags too so /check is right before that lands.
	local glowing = self:isGlowing(pPlayer) or self:hasAccountCompletion(pPlayer)

	if (not glowing and VillageAccountAccess ~= nil) then
		local key = VillageAccountAccess:getGlowingKey(pPlayer)
		glowing = key ~= nil and getQuestStatus(key) == "1"
	end

	if (self:hasState(pPlayer, self.COMPLETE) or (glowing and not self:hasState(pPlayer, self.STARTED))) then
		msg = "The Force flows through you. You are no longer only listening; it is listening back."
	elseif (self:hasState(pPlayer, self.STARTED) and self:hasAllShards(pPlayer)) then
		local passed = self:getTrialsPassed(pPlayer)

		if (self:hasState(pPlayer, self.HERMIT_MET)) then
			msg = "The hermit watches you. " .. passed .. " of 3 trials passed."
		else
			msg = "Six echoes sing together. One voice is missing."
		end
	elseif (self:hasState(pPlayer, self.STARTED)) then
		msg = "The holocron hums. You sense " .. self:getEchoCount(pPlayer) .. " of " .. self.TOTAL_ECHOES .. " echoes."
	elseif (self:getMasterCount(pPlayer) >= EchoesConfig.minMasterProfessions) then
		msg = "Something stirs at the edge of your senses. On a quiet world of tall grass, an old temple remembers those who listen."
	else
		msg = "The Force is quiet around you."
	end

	player:sendSystemMessage(msg)
end

---------------------------------------------------------------------------
-- Oren Kaal waypoint (added once the player has found him)
---------------------------------------------------------------------------
function Echoes:addOrenWaypoint(pPlayer)
	-- He's found: the vague waypoint gives way to the real one.
	self:removeMysteryWaypoint(pPlayer, "hermit")

	if (not EchoesConfig.orenWaypoint or readScreenPlayData(pPlayer, "Echoes", "orenWaypoint") ~= "") then
		return
	end

	local pGhost = CreatureObject(pPlayer):getPlayerObject()

	if (pGhost == nil) then
		return
	end

	local loc = EchoesConfig.hermit
	local waypointID = PlayerObject(pGhost):addWaypoint(loc.planet, "Oren Kaal", "The hermit who holds the last shard.", loc.x, 0, loc.y, WAYPOINT_PURPLE, true, true, 0)

	writeScreenPlayData(pPlayer, "Echoes", "orenWaypoint", tostring(waypointID or 0))
	CreatureObject(pPlayer):sendSystemMessage("A waypoint to Oren Kaal has been added to your datapad.")
end

function Echoes:removeOrenWaypoint(pPlayer)
	local waypointID = tonumber(readScreenPlayData(pPlayer, "Echoes", "orenWaypoint"))
	local pGhost = CreatureObject(pPlayer):getPlayerObject()

	if (pGhost ~= nil and waypointID ~= nil and waypointID ~= 0) then
		PlayerObject(pGhost):removeWaypoint(waypointID, true)
	end

	deleteScreenPlayData(pPlayer, "Echoes", "orenWaypoint")
end

-- Final step: hand the player to the stock village intro.
function Echoes:completeUnlock(pPlayer)
	self:setState(pPlayer, self.COMPLETE)
	self:setAccountCompletion(pPlayer)
	self:removeOrenWaypoint(pPlayer)
	self:removeAllMysteryWaypoints(pPlayer)
	self:awardStepBadge(pPlayer, "restored")

	local pInventory = self:getInventory(pPlayer)

	if (pInventory ~= nil) then
		local pCore = getContainerObjectByTemplate(pInventory, self.coreTemplate, true)

		if (pCore ~= nil) then
			SceneObject(pCore):destroyObjectFromWorld()
			SceneObject(pCore):destroyObjectFromDatabase()
		end
	end

	self:giveRestored(pPlayer)

	if (self:isGlowing(pPlayer)) then
		self:echoMessage(pPlayer, "The holocron is whole. Ilyra's voice falls quiet, at peace.")
		return
	end

	dropObserver(BADGEAWARDED, "Glowing", "badgeAwardedEventHandler", pPlayer)
	VillageJediManagerCommon.setJediProgressionScreenPlayState(pPlayer, VILLAGE_JEDI_PROGRESSION_GLOWING)
	FsIntro:startPlayerOnIntro(pPlayer)

	CreatureObject(pPlayer):playEffect(self.foundEffect, "")
	self:echoMessage(pPlayer, "You feel the Force awaken within you. Something, somewhere, has noticed.")
end
