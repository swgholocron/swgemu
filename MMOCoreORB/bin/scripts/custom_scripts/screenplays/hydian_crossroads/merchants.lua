-- Hydian Crossroads merchant registry, kept by the registrar in the hangar beside the Galactic Exchange terminals.
--
-- The station is a server building with no permission lists, so who may place vendors in it is decided here (the
-- server side of the rules is src/server/zone/objects/building/MarketStation.h, which reads the same quest statuses):
--  - Novice Jack of All Trades are merchants automatically; they join the list the first time they visit the registrar.
--  - Anyone else needs a merchant to sponsor them. The sponsorship is open to a vote of the listed merchants for 24
--    hours. It fails only if "block" votes reach half of the merchant list; a merchant who doesn't vote counts as
--    accepting. Staff can approve or reject any sponsorship at once.
--  - Staff (any admin level) are always allowed and have the registry's staff controls: add a merchant, ban a player
--    from vending (off the list, their station vendors pulled, can't be sponsored again until the ban is lifted; they
--    can still visit the station), lift a ban, and remove any vendor from the station.
-- A vendor removed from the station is packed with all its items and goes back to its owner: into their inventory if
-- they are online with room, otherwise the registrar holds it for them to collect. Either way they get a mail.
--
-- Everything is kept in persistent quest statuses, so lists and votes carry on across restarts.
HydianMerchants = ScreenPlay:new {
	numberOfActs = 1,

	registrarName = "Oddan Vesk",
	-- The hangar (cell 8), next in line with the two Galactic Exchange terminals and the bank, facing the same way.
	registrar = { cell = 8, x = 48.5, z = 0.8, y = -29.0, heading = 225 },

	joatSkill = "crafting_guild_joat_novice",
	voteSeconds = 24 * 60 * 60,
	-- A sponsorship fails when block votes reach this share of the merchant list.
	blockShare = 0.5,
	checkMilliseconds = 5 * 60 * 1000,

	keyPrefix = "HydianMerchants:",
}

registerScreenPlay("HydianMerchants", true)

-- Storage -----------------------------------------------------------------------------------------------------------
--
--   station              the station's object id (read by MarketStation.h)
--   merchants            "id,id,..." the merchant list; allow:<id> holds each one's name
--   banned               "id,id,..."; ban:<id> holds each one's name
--   sponsorships         "id,id,..." candidates with an open vote; sponsor:<id> = "name|sponsorId|sponsorName|closes"
--   votes:<id>           "voterId=y;voterId=n;" for an open sponsorship
--   held:<ownerId>       "vendorId,..." vendors removed from the station waiting for their owner

function HydianMerchants:key(name)
	return self.keyPrefix .. name
end

function HydianMerchants:get(name)
	local text = getQuestStatus(self:key(name))

	if (text == nil) then
		return ""
	end

	return text
end

function HydianMerchants:set(name, value)
	if (value == nil or value == "") then
		removeQuestStatus(self:key(name))
	else
		setQuestStatus(self:key(name), value)
	end
end

function HydianMerchants:getList(name)
	local out = {}

	for part in string.gmatch(self:get(name), "([^,]+)") do
		table.insert(out, part)
	end

	return out
end

function HydianMerchants:listContains(name, id)
	local list = self:getList(name)

	for i = 1, #list, 1 do
		if (list[i] == id) then
			return true
		end
	end

	return false
end

function HydianMerchants:listAdd(name, id)
	if (self:listContains(name, id)) then
		return
	end

	local list = self:getList(name)
	table.insert(list, id)
	self:set(name, table.concat(list, ","))
end

function HydianMerchants:listRemove(name, id)
	local list = self:getList(name)
	local kept = {}

	for i = 1, #list, 1 do
		if (list[i] ~= id) then
			table.insert(kept, list[i])
		end
	end

	self:set(name, table.concat(kept, ","))
end

function HydianMerchants:getSponsorship(candId)
	local text = self:get("sponsor:" .. candId)

	if (text == "") then
		return nil
	end

	local f = {}

	for part in string.gmatch(text .. "|", "([^|]*)|") do
		table.insert(f, part)
	end

	return { id = candId, name = f[1], sponsorId = f[2], sponsorName = f[3], closes = tonumber(f[4]) or 0 }
end

function HydianMerchants:getVotes(candId)
	local votes = {}

	for voter, vote in string.gmatch(self:get("votes:" .. candId), "([^=;]+)=([yn]);") do
		votes[voter] = vote
	end

	return votes
end

function HydianMerchants:setVote(candId, voterId, vote)
	local votes = self:getVotes(candId)
	votes[voterId] = vote

	local parts = {}

	for voter, v in pairs(votes) do
		table.insert(parts, voter .. "=" .. v .. ";")
	end

	self:set("votes:" .. candId, table.concat(parts))
end

-- Players -----------------------------------------------------------------------------------------------------------

function HydianMerchants:playerId(pPlayer)
	return tostring(SceneObject(pPlayer):getObjectID())
end

function HydianMerchants:isStaff(pPlayer)
	local pGhost = CreatureObject(pPlayer):getPlayerObject()

	return pGhost ~= nil and PlayerObject(pGhost):isPrivileged()
end

function HydianMerchants:isBanned(id)
	return self:get("ban:" .. id) ~= ""
end

function HydianMerchants:isListed(id)
	return self:get("allow:" .. id) ~= ""
end

-- Same rule as MarketStation::canVend.
function HydianMerchants:isMerchant(pPlayer)
	if (self:isStaff(pPlayer)) then
		return true
	end

	local id = self:playerId(pPlayer)

	if (self:isBanned(id)) then
		return false
	end

	return CreatureObject(pPlayer):hasSkill(self.joatSkill) or self:isListed(id)
end

function HydianMerchants:addMerchant(id, name)
	self:set("allow:" .. id, name)
	self:listAdd("merchants", id)
end

function HydianMerchants:removeMerchant(id)
	self:set("allow:" .. id, "")
	self:listRemove("merchants", id)
end

-- Jack of All Trades novices join the list (and so the vote) when they first come by.
function HydianMerchants:ensureListed(pPlayer)
	local id = self:playerId(pPlayer)

	if (self:isListed(id) or self:isBanned(id) or not CreatureObject(pPlayer):hasSkill(self.joatSkill)) then
		return
	end

	self:addMerchant(id, CreatureObject(pPlayer):getFirstName())
	CreatureObject(pPlayer):sendSystemMessage("As a Jack of All Trades you are on the " .. HydianCrossroads.stationName
		.. " merchant list: you may set up vendors anywhere on the station.")
end

function HydianMerchants:timeLeft(closes)
	local seconds = closes - getTimestamp()

	if (seconds <= 0) then
		return "closing"
	end

	return math.floor(seconds / 3600) .. "h " .. math.floor((seconds % 3600) / 60) .. "m left"
end

function HydianMerchants:mailMerchants(subject, body, exceptId)
	local list = self:getList("merchants")

	for i = 1, #list, 1 do
		local name = self:get("allow:" .. list[i])

		if (list[i] ~= exceptId and name ~= "") then
			sendMail(self.registrarName, subject, body, name)
		end
	end
end

-- Start and upkeep --------------------------------------------------------------------------------------------------

function HydianMerchants:start()
	if (not HYDIAN_CROSSROADS_ENABLED or not isZoneEnabled(HydianCrossroads.planet)) then
		return
	end

	self:spawnRegistrar()
	self:maintain()
end

function HydianMerchants:spawnRegistrar()
	local pStation = getSceneObject(HydianCrossroads.stationId)

	if (pStation == nil) then
		Logger:log("Hydian merchants: the station is not loaded, no registrar", LT_INFO)
		return
	end

	local r = self.registrar
	local pCell = BuildingObject(pStation):getCell(r.cell)

	if (pCell == nil) then
		Logger:log("Hydian merchants: station cell " .. r.cell .. " is missing, no registrar", LT_INFO)
		return
	end

	local cellID = SceneObject(pCell):getObjectID()
	local pNpc = spawnMobile(HydianCrossroads.planet, "hydian_registrar", 0, r.x, r.z, r.y, r.heading, cellID)

	if (pNpc == nil) then
		Logger:log("Hydian merchants: could not spawn the registrar", LT_INFO)
		return
	end

	HydianCrossroads:holdStill(pNpc)
	CreatureObject(pNpc):setOptionsBitmask(264)
	createObserver(OBJECTRADIALUSED, "HydianMerchants", "openRegistry", pNpc)
end

function HydianMerchants:maintain()
	self:closeDueVotes()
	createEvent(self.checkMilliseconds, "HydianMerchants", "maintain", nil, "")
end

function HydianMerchants:closeDueVotes()
	local open = self:getList("sponsorships")
	local now = getTimestamp()

	for i = 1, #open, 1 do
		local s = self:getSponsorship(open[i])

		if (s == nil) then
			self:listRemove("sponsorships", open[i])
		elseif (now >= s.closes) then
			self:countVotes(s)
		end
	end
end

-- Block votes are counted against everyone on the merchant list; a merchant who didn't vote counts as accepting.
function HydianMerchants:countVotes(s)
	local votes = self:getVotes(s.id)
	local merchants = self:getList("merchants")
	local counted = 0
	local blocks = 0

	for i = 1, #merchants, 1 do
		if (merchants[i] ~= s.id) then
			counted = counted + 1

			if (votes[merchants[i]] == "n") then
				blocks = blocks + 1
			end
		end
	end

	local tally = blocks .. " of " .. counted .. " merchants voted to block"

	if (counted > 0 and blocks / counted >= self.blockShare) then
		self:rejectSponsorship(s, "The vote is in: " .. tally .. ".")
	else
		self:approveSponsorship(s, "The vote is in: " .. tally .. ", not enough to stop it.")
	end
end

function HydianMerchants:closeSponsorship(candId)
	self:set("sponsor:" .. candId, "")
	self:set("votes:" .. candId, "")
	self:listRemove("sponsorships", candId)
end

function HydianMerchants:approveSponsorship(s, how)
	self:closeSponsorship(s.id)

	if (self:isBanned(s.id)) then
		return
	end

	self:addMerchant(s.id, s.name)

	Logger:log("Hydian merchants: " .. s.name .. " approved as a merchant (" .. how .. ")", LT_INFO)

	sendMail(self.registrarName, "You are a registered merchant", how .. " " .. s.name .. " is now a registered merchant of "
		.. HydianCrossroads.stationName .. ", sponsored by " .. s.sponsorName .. ". You may set up vendors anywhere on the station.", s.name)

	if (s.sponsorName ~= "") then
		sendMail(self.registrarName, "Sponsorship approved: " .. s.name, how .. " " .. s.name .. " is now a registered merchant.", s.sponsorName)
	end
end

function HydianMerchants:rejectSponsorship(s, how)
	self:closeSponsorship(s.id)

	Logger:log("Hydian merchants: sponsorship of " .. s.name .. " rejected (" .. how .. ")", LT_INFO)

	sendMail(self.registrarName, "Merchant sponsorship declined", how .. " The sponsorship of " .. s.name .. " to trade on "
		.. HydianCrossroads.stationName .. " did not go through.", s.name)

	if (s.sponsorName ~= "") then
		sendMail(self.registrarName, "Sponsorship declined: " .. s.name, how .. " " .. s.name .. " was not added to the merchant list.", s.sponsorName)
	end
end

-- Vendors -----------------------------------------------------------------------------------------------------------

-- Packs a station vendor and sends it to its owner. Returns 1 (in their inventory), 2 (held here) or 0 (failed).
function HydianMerchants:removeVendor(vendorId, vendorName, ownerId, ownerName, reason)
	local result = packVendorForOwner(vendorId)

	if (result == 0) then
		return 0
	end

	local where

	if (result == 1) then
		where = "It has been packed up with all of its items and placed in your inventory."
	else
		self:listAdd("held:" .. ownerId, tostring(vendorId))
		where = "It has been packed up with all of its items and is waiting for you with me at the hangar registry desk on "
			.. HydianCrossroads.stationName .. ". Talk to me to collect it."
	end

	if (ownerName ~= "") then
		sendMail(self.registrarName, "Your vendor was removed", "Your vendor \"" .. vendorName .. "\" was removed from "
			.. HydianCrossroads.stationName .. " by station staff. " .. reason .. " " .. where, ownerName)
	end

	Logger:log("Hydian merchants: vendor " .. vendorId .. " (" .. vendorName .. ") of " .. ownerName .. " removed from the station, "
		.. (result == 1 and "sent to the owner's inventory" or "held for the owner"), LT_INFO)

	return result
end

function HydianMerchants:pullVendorsOf(ownerId, reason)
	local vendors = getBuildingVendors(HydianCrossroads.stationId)
	local pulled = 0

	for i = 1, #vendors, 1 do
		local v = vendors[i]

		if (tostring(v[2]) == ownerId and self:removeVendor(v[1], v[3], ownerId, v[4], reason) ~= 0) then
			pulled = pulled + 1
		end
	end

	return pulled
end

-- The registry window -----------------------------------------------------------------------------------------------

function HydianMerchants:sendList(pPlayer, callback, title, prompt, lines)
	local longest = 0

	for i = 1, #lines, 1 do
		longest = math.max(longest, #lines[i])
	end

	local sui = SuiListBox.new("HydianMerchants", callback)

	-- The size only takes effect when it is set before the rows are added.
	local width = math.min(1100, math.max(500, longest * 8 + 60))
	local height = math.min(700, math.max(300, #lines * 18 + 250))
	sui.setProperty("", "Size", width .. "," .. height)

	sui.setTitle(title)
	sui.setPrompt(prompt)

	for i = 1, #lines, 1 do
		sui.add(lines[i], "")
	end

	sui.sendTo(pPlayer)
end

function HydianMerchants:sendInput(pPlayer, callback, title, prompt)
	local sui = SuiInputBox.new("HydianMerchants", callback)
	sui.setTitle(title)
	sui.setPrompt(prompt)
	sui.sendTo(pPlayer)
end

-- The row picked in a list window, from the row codes saved when it was sent.
function HydianMerchants:pickedRow(pPlayer, name, args)
	local rows = {}

	for part in string.gmatch(readStringData(self:playerId(pPlayer) .. ":hydianMerchant" .. name) or "", "([^,]+)") do
		table.insert(rows, part)
	end

	return rows[(tonumber(args) or -1) + 1]
end

function HydianMerchants:saveRows(pPlayer, name, rows)
	writeStringData(self:playerId(pPlayer) .. ":hydianMerchant" .. name, table.concat(rows, ","))
end

function HydianMerchants:openRegistry(pNpc, pPlayer)
	if (pPlayer == nil or not SceneObject(pPlayer):isPlayerCreature()) then
		return 0
	end

	self:closeDueVotes()
	self:ensureListed(pPlayer)

	local id = self:playerId(pPlayer)
	local staff = self:isStaff(pPlayer)
	local merchant = self:isMerchant(pPlayer)
	local status

	if (staff) then
		status = "station staff (all controls)"
	elseif (self:isBanned(id)) then
		status = "banned from vending here"
	elseif (merchant) then
		status = "registered merchant"
	elseif (self:getSponsorship(id) ~= nil) then
		status = "sponsored, vote " .. self:timeLeft(self:getSponsorship(id).closes)
	else
		status = "not a merchant"
	end

	local lines = {}
	local rows = {}
	local held = #self:getList("held:" .. id)

	if (held > 0) then
		table.insert(lines, "[Collect] " .. held .. " packed vendor(s) waiting for you")
		table.insert(rows, "collect")
	end

	table.insert(lines, "Merchant list (" .. #self:getList("merchants") .. ")")
	table.insert(rows, "merchants")

	if (merchant) then
		table.insert(lines, "Sponsor a new merchant")
		table.insert(rows, "sponsor")
		table.insert(lines, "Open sponsorships (" .. #self:getList("sponsorships") .. ")")
		table.insert(rows, "votes")
	end

	if (staff) then
		table.insert(lines, "[Staff] Add a merchant by name")
		table.insert(rows, "add")
		table.insert(lines, "[Staff] Remove a vendor from the station")
		table.insert(rows, "vendors")
		table.insert(lines, "[Staff] Ban a player from vending")
		table.insert(rows, "ban")
		table.insert(lines, "[Staff] Lift a ban (" .. #self:getList("banned") .. ")")
		table.insert(rows, "unban")
	end

	local prompt = "Your standing: " .. status .. ".\n\n"
		.. "Registered merchants may set up vendors anywhere on " .. HydianCrossroads.stationName .. ". Every Jack of All Trades "
		.. "is one. Anyone else needs a merchant's sponsorship: the merchants then have 24 hours to vote, and only a block "
		.. "by half of them stops it. Merchants who don't vote count as accepting."

	self:saveRows(pPlayer, "Rows", rows)
	self:sendList(pPlayer, "registryChosen", self.registrarName .. ", Merchant Registrar", prompt, lines)

	return 0
end

function HydianMerchants:registryChosen(pPlayer, pSui, eventIndex, args)
	if (pPlayer == nil or eventIndex == 1) then
		return
	end

	local row = self:pickedRow(pPlayer, "Rows", args)
	local staff = self:isStaff(pPlayer)

	if (row == "collect") then
		self:collect(pPlayer)
	elseif (row == "merchants") then
		self:showMerchants(pPlayer)
	elseif (row == "sponsor" and self:isMerchant(pPlayer)) then
		self:sendInput(pPlayer, "sponsorEntered", "Sponsor a Merchant", "Enter the first name of the player you are sponsoring. "
			.. "The merchants get 24 hours to vote on it.")
	elseif (row == "votes" and self:isMerchant(pPlayer)) then
		self:showSponsorships(pPlayer)
	elseif (row == "add" and staff) then
		self:sendInput(pPlayer, "addEntered", "Add a Merchant", "Enter the first name of the player to add to the merchant list.")
	elseif (row == "vendors" and staff) then
		self:showVendors(pPlayer)
	elseif (row == "ban" and staff) then
		self:sendInput(pPlayer, "banEntered", "Ban from Vending", "Enter the first name of the player to ban. They come off the "
			.. "merchant list, their vendors here are packed and sent back to them, and they can't be sponsored again until "
			.. "the ban is lifted. They can still visit the station.")
	elseif (row == "unban" and staff) then
		self:showBans(pPlayer)
	end
end

function HydianMerchants:closed(pPlayer, pSui, eventIndex, args)
end

function HydianMerchants:showMerchants(pPlayer)
	local list = self:getList("merchants")
	local names = {}

	for i = 1, #list, 1 do
		table.insert(names, self:get("allow:" .. list[i]))
	end

	table.sort(names)

	if (#names == 0) then
		CreatureObject(pPlayer):sendSystemMessage("The merchant list is empty.")
		return
	end

	self:sendList(pPlayer, "closed", "Merchants of " .. HydianCrossroads.stationName, #names .. " registered merchants. "
		.. "A Jack of All Trades who has not visited the registry yet may also trade here.", names)
end

-- Finds a player by first name; sends the player a message and returns nil if there is none.
function HydianMerchants:findPlayer(pPlayer, args)
	local name = tostring(args or ""):match("^%s*(%S+)")

	if (name == nil) then
		return nil
	end

	local pTarget = getPlayerByName(name)

	if (pTarget == nil) then
		CreatureObject(pPlayer):sendSystemMessage("There is no player named " .. name .. ".")
		return nil
	end

	return pTarget
end

function HydianMerchants:sponsorEntered(pPlayer, pSui, eventIndex, args)
	if (pPlayer == nil or eventIndex == 1 or not self:isMerchant(pPlayer)) then
		return
	end

	local pCand = self:findPlayer(pPlayer, args)

	if (pCand == nil) then
		return
	end

	local candId = self:playerId(pCand)
	local candName = CreatureObject(pCand):getFirstName()
	local candJoat = CreatureObject(pCand):hasSkill(self.joatSkill)
	local sponsorId = self:playerId(pPlayer)
	local sponsorName = CreatureObject(pPlayer):getFirstName()
	local player = CreatureObject(pPlayer)

	if (candId == sponsorId) then
		player:sendSystemMessage("You can't sponsor yourself.")
	elseif (self:isBanned(candId)) then
		player:sendSystemMessage(candName .. " is banned from vending here. Only station staff can lift that.")
	elseif (self:isListed(candId) or candJoat) then
		player:sendSystemMessage(candName .. " is already a merchant here.")
	elseif (self:getSponsorship(candId) ~= nil) then
		player:sendSystemMessage(candName .. " is already up for a vote.")
	else
		local closes = getTimestamp() + self.voteSeconds

		self:set("sponsor:" .. candId, table.concat({ candName, sponsorId, sponsorName, closes }, "|"))
		self:set("votes:" .. candId, sponsorId .. "=y;")
		self:listAdd("sponsorships", candId)

		Logger:log("Hydian merchants: " .. sponsorName .. " sponsored " .. candName, LT_INFO)

		self:mailMerchants("Merchant vote: " .. candName, sponsorName .. " has sponsored " .. candName .. " to trade on "
			.. HydianCrossroads.stationName .. ". You have 24 hours to vote at the registry desk in the hangar. The sponsorship "
			.. "goes through unless half of the merchants vote to block it; not voting counts as accepting.", sponsorId)
		sendMail(self.registrarName, "You have been sponsored", sponsorName .. " has sponsored you to trade on "
			.. HydianCrossroads.stationName .. ". The merchants have 24 hours to vote; I'll write when it's decided.", candName)

		player:sendSystemMessage("You have sponsored " .. candName .. ". The merchants have 24 hours to vote.")
	end
end

function HydianMerchants:showSponsorships(pPlayer)
	local open = self:getList("sponsorships")
	local id = self:playerId(pPlayer)
	local lines = {}
	local rows = {}

	for i = 1, #open, 1 do
		local s = self:getSponsorship(open[i])

		if (s ~= nil) then
			local vote = self:getVotes(s.id)[id]
			local yours = (vote == "y" and "accept") or (vote == "n" and "block") or "not voted"

			table.insert(lines, s.name .. " - sponsored by " .. s.sponsorName .. " - " .. self:timeLeft(s.closes) .. " - your vote: " .. yours)
			table.insert(rows, s.id)
		end
	end

	if (#rows == 0) then
		CreatureObject(pPlayer):sendSystemMessage("There are no sponsorships open right now.")
		return
	end

	self:saveRows(pPlayer, "Votes", rows)
	self:sendList(pPlayer, "sponsorshipChosen", "Open Sponsorships", "Pick a sponsorship to vote on it. You can change your vote "
		.. "until it closes.", lines)
end

function HydianMerchants:sponsorshipChosen(pPlayer, pSui, eventIndex, args)
	if (pPlayer == nil or eventIndex == 1) then
		return
	end

	local candId = self:pickedRow(pPlayer, "Votes", args)
	local s = candId and self:getSponsorship(candId)

	if (s == nil) then
		CreatureObject(pPlayer):sendSystemMessage("That vote has closed.")
		return
	end

	local lines = {}
	local rows = {}

	if (self:isListed(self:playerId(pPlayer)) and not self:isBanned(self:playerId(pPlayer))) then
		table.insert(lines, "Vote to accept " .. s.name)
		table.insert(rows, "y")
		table.insert(lines, "Vote to block " .. s.name)
		table.insert(rows, "n")
	end

	if (self:isStaff(pPlayer)) then
		table.insert(lines, "[Staff] Approve " .. s.name .. " now")
		table.insert(rows, "approve")
		table.insert(lines, "[Staff] Reject " .. s.name .. " now")
		table.insert(rows, "reject")
	end

	if (#rows == 0) then
		CreatureObject(pPlayer):sendSystemMessage("Only merchants on the list can vote.")
		return
	end

	writeStringData(self:playerId(pPlayer) .. ":hydianMerchantCand", s.id)
	self:saveRows(pPlayer, "VoteRows", rows)
	self:sendList(pPlayer, "voteChosen", "Sponsorship: " .. s.name, s.name .. " was sponsored by " .. s.sponsorName .. ". "
		.. self:timeLeft(s.closes) .. ".", lines)
end

function HydianMerchants:voteChosen(pPlayer, pSui, eventIndex, args)
	if (pPlayer == nil or eventIndex == 1) then
		return
	end

	local choice = self:pickedRow(pPlayer, "VoteRows", args)
	local id = self:playerId(pPlayer)
	local s = self:getSponsorship(readStringData(id .. ":hydianMerchantCand") or "")
	local player = CreatureObject(pPlayer)

	if (s == nil) then
		player:sendSystemMessage("That vote has closed.")
		return
	end

	local staffName = player:getFirstName()

	if ((choice == "y" or choice == "n") and self:isListed(id) and not self:isBanned(id)) then
		self:setVote(s.id, id, choice)
		player:sendSystemMessage("Your vote to " .. (choice == "y" and "accept " or "block ") .. s.name .. " is recorded.")
	elseif (choice == "approve" and self:isStaff(pPlayer)) then
		self:approveSponsorship(s, "Station staff (" .. staffName .. ") approved it.")
		player:sendSystemMessage(s.name .. " is now a registered merchant.")
	elseif (choice == "reject" and self:isStaff(pPlayer)) then
		self:rejectSponsorship(s, "Station staff (" .. staffName .. ") rejected it.")
		player:sendSystemMessage("The sponsorship of " .. s.name .. " is rejected.")
	end
end

-- Staff -------------------------------------------------------------------------------------------------------------

function HydianMerchants:addEntered(pPlayer, pSui, eventIndex, args)
	if (pPlayer == nil or eventIndex == 1 or not self:isStaff(pPlayer)) then
		return
	end

	local pTarget = self:findPlayer(pPlayer, args)

	if (pTarget == nil) then
		return
	end

	local targetId = self:playerId(pTarget)
	local targetName = CreatureObject(pTarget):getFirstName()
	local staffName = CreatureObject(pPlayer):getFirstName()
	local player = CreatureObject(pPlayer)

	if (self:isBanned(targetId)) then
		player:sendSystemMessage(targetName .. " is banned. Lift the ban first.")
		return
	end

	local s = self:getSponsorship(targetId)

	if (s ~= nil) then
		self:approveSponsorship(s, "Station staff (" .. staffName .. ") approved it.")
	else
		self:addMerchant(targetId, targetName)
		sendMail(self.registrarName, "You are a registered merchant", "Station staff have added you to the merchant list of "
			.. HydianCrossroads.stationName .. ". You may set up vendors anywhere on the station.", targetName)
		Logger:log("Hydian merchants: " .. staffName .. " added " .. targetName .. " as a merchant", LT_INFO)
	end

	player:sendSystemMessage(targetName .. " is now a registered merchant.")
end

function HydianMerchants:banEntered(pPlayer, pSui, eventIndex, args)
	if (pPlayer == nil or eventIndex == 1 or not self:isStaff(pPlayer)) then
		return
	end

	local pTarget = self:findPlayer(pPlayer, args)

	if (pTarget == nil) then
		return
	end

	local targetId = self:playerId(pTarget)
	local targetName = CreatureObject(pTarget):getFirstName()
	local targetStaff = self:isStaff(pTarget)
	local staffName = CreatureObject(pPlayer):getFirstName()
	local player = CreatureObject(pPlayer)

	if (targetStaff) then
		player:sendSystemMessage(targetName .. " is station staff and can't be banned here.")
		return
	end

	if (self:isBanned(targetId)) then
		player:sendSystemMessage(targetName .. " is already banned.")
		return
	end

	self:set("ban:" .. targetId, targetName)
	self:listAdd("banned", targetId)
	self:removeMerchant(targetId)

	if (self:getSponsorship(targetId) ~= nil) then
		self:closeSponsorship(targetId)
	end

	local pulled = self:pullVendorsOf(targetId, "Your vending rights on the station have been revoked.")

	sendMail(self.registrarName, "Vending rights revoked", "Station staff have banned you from vending on "
		.. HydianCrossroads.stationName .. ". You are welcome to visit, but you can't set up vendors there or be sponsored "
		.. "again unless the ban is lifted." .. (pulled > 0 and " Your vendors there have been packed up and sent back to you." or ""), targetName)

	Logger:log("Hydian merchants: " .. staffName .. " banned " .. targetName .. " from vending (" .. pulled .. " vendors pulled)", LT_INFO)

	player:sendSystemMessage(targetName .. " is banned from vending here. " .. pulled .. " vendor(s) pulled and returned.")
end

function HydianMerchants:showBans(pPlayer)
	local list = self:getList("banned")
	local lines = {}
	local rows = {}

	for i = 1, #list, 1 do
		table.insert(lines, self:get("ban:" .. list[i]))
		table.insert(rows, list[i])
	end

	if (#rows == 0) then
		CreatureObject(pPlayer):sendSystemMessage("Nobody is banned.")
		return
	end

	self:saveRows(pPlayer, "Bans", rows)
	self:sendList(pPlayer, "unbanChosen", "Lift a Ban", "Pick a player to lift their ban. They don't go back on the merchant "
		.. "list: they need a new sponsorship, unless they are a Jack of All Trades.", lines)
end

function HydianMerchants:unbanChosen(pPlayer, pSui, eventIndex, args)
	if (pPlayer == nil or eventIndex == 1 or not self:isStaff(pPlayer)) then
		return
	end

	local targetId = self:pickedRow(pPlayer, "Bans", args)

	if (targetId == nil or not self:isBanned(targetId)) then
		return
	end

	local targetName = self:get("ban:" .. targetId)

	self:set("ban:" .. targetId, "")
	self:listRemove("banned", targetId)

	sendMail(self.registrarName, "Vending ban lifted", "Station staff have lifted your vending ban on "
		.. HydianCrossroads.stationName .. ".", targetName)
	Logger:log("Hydian merchants: " .. CreatureObject(pPlayer):getFirstName() .. " lifted the vending ban on " .. targetName, LT_INFO)

	CreatureObject(pPlayer):sendSystemMessage("The ban on " .. targetName .. " is lifted.")
end

function HydianMerchants:showVendors(pPlayer)
	local vendors = getBuildingVendors(HydianCrossroads.stationId)
	local lines = {}
	local rows = {}

	for i = 1, #vendors, 1 do
		local v = vendors[i]

		table.insert(lines, v[3] .. " - owner " .. (v[4] ~= "" and v[4] or "unknown") .. (v[5] and "" or " (not set up)"))
		table.insert(rows, tostring(v[1]))
	end

	if (#rows == 0) then
		CreatureObject(pPlayer):sendSystemMessage("There are no vendors on the station.")
		return
	end

	self:saveRows(pPlayer, "Vendors", rows)
	self:sendList(pPlayer, "vendorChosen", "Station Vendors", "Pick a vendor to remove. It is packed up with all of its items "
		.. "and sent back to its owner, who gets a mail.", lines)
end

function HydianMerchants:vendorChosen(pPlayer, pSui, eventIndex, args)
	if (pPlayer == nil or eventIndex == 1 or not self:isStaff(pPlayer)) then
		return
	end

	local vendorId = self:pickedRow(pPlayer, "Vendors", args)

	if (vendorId == nil) then
		return
	end

	local vendors = getBuildingVendors(HydianCrossroads.stationId)

	for i = 1, #vendors, 1 do
		local v = vendors[i]

		if (tostring(v[1]) == vendorId) then
			writeStringData(self:playerId(pPlayer) .. ":hydianMerchantVendor", vendorId)
			self:saveRows(pPlayer, "Confirm", { "remove", "cancel" })
			self:sendList(pPlayer, "removeConfirmed", "Remove Vendor", "Remove \"" .. v[3] .. "\" from the station and send it back to "
				.. (v[4] ~= "" and v[4] or "its owner") .. "?", { "Remove it and return it to its owner", "Cancel" })
			return
		end
	end

	CreatureObject(pPlayer):sendSystemMessage("That vendor is no longer on the station.")
end

function HydianMerchants:removeConfirmed(pPlayer, pSui, eventIndex, args)
	if (pPlayer == nil or eventIndex == 1 or not self:isStaff(pPlayer) or self:pickedRow(pPlayer, "Confirm", args) ~= "remove") then
		return
	end

	local vendorId = readStringData(self:playerId(pPlayer) .. ":hydianMerchantVendor") or ""
	local vendors = getBuildingVendors(HydianCrossroads.stationId)
	local staffName = CreatureObject(pPlayer):getFirstName()

	for i = 1, #vendors, 1 do
		local v = vendors[i]

		if (tostring(v[1]) == vendorId) then
			local result = self:removeVendor(v[1], v[3], tostring(v[2]), v[4], "")

			if (result == 0) then
				CreatureObject(pPlayer):sendSystemMessage("That vendor could not be packed up.")
			else
				Logger:log("Hydian merchants: " .. staffName .. " removed vendor " .. vendorId, LT_INFO)
				CreatureObject(pPlayer):sendSystemMessage("\"" .. v[3] .. "\" is removed and on its way back to "
					.. (v[4] ~= "" and v[4] or "its owner") .. (result == 1 and " (in their inventory)." or " (held here until they collect it)."))
			end

			return
		end
	end

	CreatureObject(pPlayer):sendSystemMessage("That vendor is no longer on the station.")
end

-- Owners ------------------------------------------------------------------------------------------------------------

function HydianMerchants:collect(pPlayer)
	local id = self:playerId(pPlayer)
	local held = self:getList("held:" .. id)
	local kept = {}
	local given = 0

	for i = 1, #held, 1 do
		if (deliverHeldVendor(pPlayer, tonumber(held[i]))) then
			given = given + 1
		else
			table.insert(kept, held[i])
		end
	end

	self:set("held:" .. id, table.concat(kept, ","))

	if (given > 0) then
		CreatureObject(pPlayer):sendSystemMessage("You collect " .. given .. " packed vendor(s). Drop one in a building and "
			.. "initialize it to open for business again.")
	end

	if (#kept > 0) then
		CreatureObject(pPlayer):sendSystemMessage("Your inventory is full. Make room and talk to me again for the rest (" .. #kept .. " left).")
	end
end
