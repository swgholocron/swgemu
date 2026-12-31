-- Hydian Crossroads rare-goods auction, run by a Devaronian fence in docking bay 2 of the station.
--
-- Up to ten lots run at once. The first opens at server start, then one more every four hours until all ten are up, so
-- the closing times are spread out; when a lot closes, the next four-hourly opening fills its slot. Each lot runs 48
-- hours, opens at 500,000 credits and is drawn from HydianAuctionPool (auction_pool.lua, built by
-- tools/hydian_auction_pool.py): a random group, then a random item not already up.
--
-- Bids come straight out of the bank. An outbid player's credits are kept for them and they get a mail; refunds and won
-- items are collected from the auctioneer. Credits paid for won lots leave the game. Lots, refunds and winnings are
-- kept in persistent quest statuses, so auctions carry on across restarts.
HydianAuction = ScreenPlay:new {
	numberOfActs = 1,

	auctioneerName = "Vorsk Talar",
	-- Docking bay 2 (cell 9) at world 6095, -2035: the station sits at 6000, -2000 with no rotation.
	auctioneer = { cell = 9, x = 95.0, z = 0.8, y = -35.0, heading = 25 },

	maxLots = 10,
	lotSeconds = 48 * 60 * 60,
	addEverySeconds = 4 * 60 * 60,
	-- What a lot opens at, by the pool category it comes from (the label in auction_pool.lua).
	startingBids = {
		["Legendary weapon"] = 250000,
		["Elite lightsaber schematic"] = 500000,
		["Walker deed"] = 100000,
		["Jedi robe"] = 100000,
		["Named crystal"] = 50000,
		["Resource deed"] = 1000000,
	},
	startingBid = 500000, -- for anything whose category is not listed above
	-- Bids go up in steps of this many credits: a bid is a whole number of steps and beats the high bid by at least one.
	bidStep = 10000,
	lootLevel = 300,
	checkMilliseconds = 5 * 1000, -- lots close within seconds of their end time

	keyPrefix = "HydianAuction:",
}

registerScreenPlay("HydianAuction", true)

-- Storage -----------------------------------------------------------------------------------------------------------

function HydianAuction:key(name)
	return self.keyPrefix .. name
end

function HydianAuction:split(text, sep)
	local out = {}

	for part in string.gmatch(text, "([^" .. sep .. "]*)" .. sep .. "?") do
		table.insert(out, part)
	end

	return out
end

-- A lot is stored as "lotId|template|name|start|end|bid|bidderId|bidderName|bids". An empty slot has no status.
function HydianAuction:getLot(slot)
	local text = getQuestStatus(self:key("lot:" .. slot))

	if (text == nil or text == "") then
		return nil
	end

	local f = self:split(text, "|")
	f[2] = self:currentTemplate(f[2])

	return { id = tonumber(f[1]), template = f[2], name = self:displayName(f[2], f[3]), start = tonumber(f[4]), finish = tonumber(f[5]),
		bid = tonumber(f[6]), bidderId = f[7], bidderName = f[8], bids = tonumber(f[9]) }
end

-- Umakk's and Adeen's lightsabers are now sold as schematics. Lots already running and prizes already won under the old
-- saber templates are turned into the schematics, so the winner gets a schematic, never a finished saber.
HydianAuction.replacedTemplates = { elite_ls_umakk = "elite_ls_schematic_umakk", elite_ls_adeen = "elite_ls_schematic_adeen" }

function HydianAuction:currentTemplate(template)
	return self.replacedTemplates[template] or template
end

-- The name shown for an item comes from the current pool, so regenerating the pool renames lots already running.
function HydianAuction:displayName(template, storedName)
	if (self.names == nil) then
		self.names = {}

		for g = 1, #HydianAuctionPool, 1 do
			local group = HydianAuctionPool[g]

			for i = 1, #group.items, 1 do
				self.names[group.items[i][1]] = group.label .. ": " .. group.items[i][2]
			end
		end
	end

	return self.names[template] or storedName
end

function HydianAuction:saveLot(slot, lot)
	setQuestStatus(self:key("lot:" .. slot), table.concat({ lot.id, lot.template, lot.name, lot.start, lot.finish, lot.bid,
		lot.bidderId, lot.bidderName, lot.bids }, "|"))
end

function HydianAuction:clearLot(slot)
	removeQuestStatus(self:key("lot:" .. slot))
end

function HydianAuction:getNumber(name)
	local value = tonumber(getQuestStatus(self:key(name)))

	if (value == nil) then
		return 0
	end

	return value
end

function HydianAuction:setNumber(name, value)
	if (value == nil or value == 0) then
		removeQuestStatus(self:key(name))
	else
		setQuestStatus(self:key(name), tostring(value))
	end
end

-- Won items are kept as "template|name;template|name;" per player.
function HydianAuction:getWinnings(playerId)
	local text = getQuestStatus(self:key("wins:" .. playerId))
	local wins = {}

	if (text == nil or text == "") then
		return wins
	end

	for entry in string.gmatch(text, "([^;]+)") do
		local f = self:split(entry, "|")
		local name = f[2]

		if (self.replacedTemplates[f[1]] ~= nil) then
			name = "Elite lightsaber schematic: " .. (f[1] == "elite_ls_umakk" and "Umakk" or "Adeen") .. "'s lightsaber schematic"
		end

		table.insert(wins, { template = self:currentTemplate(f[1]), name = name })
	end

	return wins
end

function HydianAuction:saveWinnings(playerId, wins)
	if (#wins == 0) then
		removeQuestStatus(self:key("wins:" .. playerId))
		return
	end

	local parts = {}

	for i = 1, #wins, 1 do
		table.insert(parts, wins[i].template .. "|" .. wins[i].name)
	end

	setQuestStatus(self:key("wins:" .. playerId), table.concat(parts, ";") .. ";")
end

-- Start and upkeep --------------------------------------------------------------------------------------------------

function HydianAuction:start()
	if (not HYDIAN_CROSSROADS_ENABLED or not isZoneEnabled(HydianCrossroads.planet)) then
		return
	end

	self:spawnAuctioneer()

	if (self:getNumber("nextAdd") == 0) then
		self:setNumber("nextAdd", getTimestamp())
	end

	self:maintain()
end

function HydianAuction:spawnAuctioneer()
	local pStation = getSceneObject(HydianCrossroads.stationId)

	if (pStation == nil) then
		Logger:log("Hydian auction: the station is not loaded, no auctioneer", LT_INFO)
		return
	end

	local a = self.auctioneer
	local pCell = BuildingObject(pStation):getCell(a.cell)

	if (pCell == nil) then
		Logger:log("Hydian auction: station cell " .. a.cell .. " is missing, no auctioneer", LT_INFO)
		return
	end

	local cellID = SceneObject(pCell):getObjectID()
	local pNpc = spawnMobile(HydianCrossroads.planet, "hydian_auctioneer", 0, a.x, a.z, a.y, a.heading, cellID)

	if (pNpc == nil) then
		Logger:log("Hydian auction: could not spawn the auctioneer", LT_INFO)
		return
	end

	HydianCrossroads:holdStill(pNpc)
	CreatureObject(pNpc):setOptionsBitmask(264)
	createObserver(OBJECTRADIALUSED, "HydianAuction", "openAuction", pNpc)
end

-- Runs every few seconds: closes finished lots and opens a new one when one is due and a slot is free.
function HydianAuction:maintain()
	local now = getTimestamp()
	local active = 0

	for slot = 1, self.maxLots, 1 do
		local lot = self:getLot(slot)

		if (lot ~= nil) then
			if (now >= lot.finish) then
				self:closeLot(slot, lot)
			else
				active = active + 1
			end
		end
	end

	if (now >= self:getNumber("nextAdd") and active < self.maxLots) then
		if (self:openLot(now)) then
			self:setNumber("nextAdd", now + self.addEverySeconds)
		end
	end

	createEvent(self.checkMilliseconds, "HydianAuction", "maintain", nil, "")
end

function HydianAuction:openLot(now)
	local free = nil
	local inUse = {}

	for slot = 1, self.maxLots, 1 do
		local lot = self:getLot(slot)

		if (lot == nil) then
			if (free == nil) then
				free = slot
			end
		else
			inUse[lot.template] = true
		end
	end

	if (free == nil) then
		return false
	end

	local choices = {}
	local group = HydianAuctionPool[getRandomNumber(1, #HydianAuctionPool)]

	for i = 1, #group.items, 1 do
		if (not inUse[group.items[i][1]]) then
			table.insert(choices, group.items[i])
		end
	end

	if (#choices == 0) then
		return false
	end

	local item = choices[getRandomNumber(1, #choices)]
	local id = self:getNumber("lastLotId") + 1

	self:setNumber("lastLotId", id)
	self:saveLot(free, { id = id, template = item[1], name = group.label .. ": " .. item[2], start = now,
		finish = now + self.lotSeconds, bid = 0, bidderId = "0", bidderName = "", bids = 0 })

	Logger:log("Hydian auction: lot " .. id .. " opened in slot " .. free .. ": " .. group.label .. ": " .. item[2], LT_INFO)

	return true
end

function HydianAuction:closeLot(slot, lot)
	self:clearLot(slot)

	Logger:log("Hydian auction: lot " .. lot.id .. " closed: " .. lot.name .. " (" .. lot.bids .. " bids, high " .. lot.bid
		.. (lot.bidderName ~= "" and " by " .. lot.bidderName or "") .. ")", LT_INFO)

	if (lot.bidderId == "0" or lot.bidderId == "") then
		return
	end

	local wins = self:getWinnings(lot.bidderId)
	table.insert(wins, { template = lot.template, name = lot.name })
	self:saveWinnings(lot.bidderId, wins)

	sendMail(self.auctioneerName, "You won: " .. lot.name, "Your bid of " .. self:credits(lot.bid) .. " won the auction for "
		.. lot.name .. ". Come see me at the Hydian Crossroads, docking bay two, to collect it.", lot.bidderName)
end

-- Player side -------------------------------------------------------------------------------------------------------

function HydianAuction:credits(value)
	local text = tostring(math.floor(value))
	local out = text:reverse():gsub("(%d%d%d)", "%1,"):reverse()

	if (out:sub(1, 1) == ",") then
		out = out:sub(2)
	end

	return out .. " cr"
end

function HydianAuction:timeLeft(lot)
	local seconds = lot.finish - getTimestamp()

	if (seconds <= 0) then
		return "closing"
	end

	if (seconds < 60) then
		return seconds .. "s left"
	end

	local hours = math.floor(seconds / 3600)
	local minutes = math.floor((seconds % 3600) / 60)

	return hours .. "h " .. minutes .. "m left"
end

-- The opening bid for a lot comes from the category of its item in the pool.
function HydianAuction:openingBid(lot)
	if (self.categories == nil) then
		self.categories = {}

		for g = 1, #HydianAuctionPool, 1 do
			local group = HydianAuctionPool[g]

			for i = 1, #group.items, 1 do
				self.categories[group.items[i][1]] = group.label
			end
		end
	end

	return self.startingBids[self.categories[lot.template] or ""] or self.startingBid
end

function HydianAuction:minimumBid(lot)
	if (lot.bids == 0) then
		return self:openingBid(lot)
	end

	return lot.bid + self.bidStep
end

function HydianAuction:openAuction(pNpc, pPlayer)
	if (pPlayer == nil or not SceneObject(pPlayer):isPlayerCreature()) then
		return 0
	end

	local playerId = tostring(SceneObject(pPlayer):getObjectID())
	local lines = {}
	local rows = {}

	local refund = self:getNumber("refund:" .. playerId)
	local wins = self:getWinnings(playerId)

	if (refund > 0 or #wins > 0) then
		local parts = {}

		if (#wins > 0) then
			table.insert(parts, #wins .. " won item(s)")
		end

		if (refund > 0) then
			table.insert(parts, self:credits(refund) .. " refunded")
		end

		table.insert(lines, "[Collect] " .. table.concat(parts, ", "))
		table.insert(rows, "collect")
	end

	for slot = 1, self.maxLots, 1 do
		local lot = self:getLot(slot)

		if (lot ~= nil and getTimestamp() < lot.finish) then
			local status

			if (lot.bids == 0) then
				status = "no bids, opens at " .. self:credits(self:openingBid(lot))
			else
				status = "high bid " .. self:credits(lot.bid) .. " (" .. lot.bids .. " bids)"

				if (lot.bidderId == playerId) then
					status = status .. ", yours"
				end
			end

			table.insert(lines, lot.name .. " - " .. status .. " - " .. self:timeLeft(lot))
			table.insert(rows, slot .. ":" .. lot.id)
		end
	end

	if (#rows == 0) then
		CreatureObject(pPlayer):sendSystemMessage(self.auctioneerName .. " shrugs. \"Nothing on the block right now. Come back later.\"")
		return 0
	end

	local longest = 0

	for i = 1, #lines, 1 do
		longest = math.max(longest, #lines[i])
	end

	local sui = SuiListBox.new("HydianAuction", "auctionChosen")

	-- Wide enough for the longest line (about 8 pixels a character plus the window's margins) and tall enough for the
	-- rows. The size only takes effect when it is set before the rows are added.
	local width = math.min(1200, math.max(600, longest * 8 + 60))
	local height = math.min(700, math.max(300, #rows * 18 + 230))
	sui.setProperty("", "Size", width .. "," .. height)

	sui.setTitle(self.auctioneerName .. "'s Black Market")
	sui.setPrompt("Each lot has its own opening bid, shown on the lot, and runs 48 hours. Bids come out of your bank. "
		.. "If you're outbid I keep your credits safe until you collect them here.")

	for i = 1, #lines, 1 do
		sui.add(lines[i], "")
	end

	writeStringData(playerId .. ":hydianAuctionRows", table.concat(rows, ","))
	sui.sendTo(pPlayer)

	return 0
end

function HydianAuction:auctionChosen(pPlayer, pSui, eventIndex, args)
	if (pPlayer == nil or eventIndex == 1) then
		return
	end

	local playerId = tostring(SceneObject(pPlayer):getObjectID())
	local rows = self:split(readStringData(playerId .. ":hydianAuctionRows") or "", ",")
	local row = rows[tonumber(args) + 1]

	if (row == nil or row == "") then
		return
	end

	if (row == "collect") then
		self:collect(pPlayer, playerId)
		return
	end

	local f = self:split(row, ":")
	local slot = tonumber(f[1])
	local lot = self:getLot(slot)

	if (lot == nil or lot.id ~= tonumber(f[2]) or getTimestamp() >= lot.finish) then
		CreatureObject(pPlayer):sendSystemMessage("That lot has closed.")
		return
	end

	writeStringData(playerId .. ":hydianAuctionLot", row)
	self:examineLot(pPlayer, lot)
end

-- What the pool and the stories file know about an item: { group label, pool entry }.
function HydianAuction:getDetails(template)
	if (self.details == nil) then
		self.details = {}

		for g = 1, #HydianAuctionPool, 1 do
			local group = HydianAuctionPool[g]

			for i = 1, #group.items, 1 do
				self.details[group.items[i][1]] = { label = group.label, item = group.items[i] }
			end
		end
	end

	return self.details[template]
end

-- The same story every time for the same item.
function HydianAuction:storyFor(template, label, name)
	local stories = HydianAuctionStories[label]

	if (stories == nil or #stories.stories == 0) then
		return nil
	end

	local sum = 0

	for i = 1, #template, 1 do
		sum = sum + string.byte(template, i)
	end

	-- The walker stories say "deed" themselves.
	name = name:gsub(" deed$", "")

	return string.format(stories.stories[(sum % #stories.stories) + 1], name)
end

-- Splits text into lines of at most width characters, breaking at spaces.
function HydianAuction:wrap(text, width)
	local lines = {}
	local line = ""

	for word in string.gmatch(text, "%S+") do
		if (line ~= "" and #line + 1 + #word > width) then
			table.insert(lines, line)
			line = word
		elseif (line == "") then
			line = word
		else
			line = line .. " " .. word
		end
	end

	if (line ~= "") then
		table.insert(lines, line)
	end

	return lines
end

-- The examine window: description, how Vorsk came by the item, and its stats. Bid opens the bid window, Close just closes.
-- The window is sized to its text: the width is fixed and the height follows the number of wrapped lines.
function HydianAuction:examineLot(pPlayer, lot)
	local details = self:getDetails(lot.template)
	local width = 640
	local wrapAt = 66
	local lines = {}
	local count = 0

	local function add(text, plain)
		table.insert(lines, text)
		count = count + math.max(1, #self:wrap(plain or text, wrapAt))
	end

	local function heading(text)
		add(" ", " ")
		add("\\#ffd700" .. text .. "\\#.", text)
	end

	add("\\#ffd700" .. lot.name .. "\\#.", lot.name)
	add((lot.bids == 0 and ("No bids, opens at " .. self:credits(self:openingBid(lot))) or ("High bid " .. self:credits(lot.bid)
		.. " (" .. lot.bids .. " bids)")) .. " - " .. self:timeLeft(lot))

	if (details ~= nil) then
		local item = details.item
		local info = HydianAuctionStories[details.label]
		local desc = item.desc

		if ((desc == nil or desc == "") and info ~= nil) then
			desc = info.desc
		end

		if (desc ~= nil and desc ~= "") then
			heading("Description")
			add(desc)
		end

		local story = self:storyFor(lot.template, details.label, item[2])

		if (story ~= nil) then
			heading("How " .. self.auctioneerName .. " came by it")
			add(story)
		end

		if (item.stats ~= nil and #item.stats > 0) then
			heading("Stats")

			for i = 1, #item.stats, 1 do
				add(" " .. item.stats[i])
			end

			add(" ", " ")
			add("\\#999999" .. HydianAuctionStoryNote .. "\\#.", HydianAuctionStoryNote)
		end
	end

	-- About 17 pixels a line, plus the title bar, the margins and the buttons.
	local height = math.min(900, math.max(300, count * 17 + 120))
	local size = width .. "," .. height

	local sui = SuiMessageBox.new("HydianAuction", "lotExamined")
	sui.setProperty("", "Size", size)
	sui.setProperty("", "ScrollExtent", size)
	sui.setProperty("", "MinimumSize", size)
	sui.setTitle(lot.name)
	sui.setPrompt(table.concat(lines, "\n"))
	sui.setOkButtonText("Bid")
	sui.setCancelButtonText("Close")
	sui.sendTo(pPlayer)
end

-- Bid opens the bid window for the lot that was examined; Close does nothing.
function HydianAuction:lotExamined(pPlayer, pSui, eventIndex, args)
	if (pPlayer == nil or eventIndex == 1) then
		return
	end

	local playerId = tostring(SceneObject(pPlayer):getObjectID())
	local f = self:split(readStringData(playerId .. ":hydianAuctionLot") or "", ":")
	local lot = self:getLot(tonumber(f[1]))

	if (lot == nil or lot.id ~= tonumber(f[2]) or getTimestamp() >= lot.finish) then
		CreatureObject(pPlayer):sendSystemMessage("That lot has closed.")
		return
	end

	local minimum = self:minimumBid(lot)

	local sui = SuiInputBox.new("HydianAuction", "bidEntered")
	sui.setTitle(lot.name)
	sui.setPrompt("Current: " .. (lot.bids == 0 and "no bids" or self:credits(lot.bid)) .. "\nTime: " .. self:timeLeft(lot)
		.. "\nYour bank: " .. self:credits(CreatureObject(pPlayer):getBankCredits())
		.. "\n\nEnter your bid (at least " .. self:credits(minimum) .. ", in steps of " .. self:credits(self.bidStep) .. "):")
	sui.sendTo(pPlayer)
end

function HydianAuction:bidEntered(pPlayer, pSui, eventIndex, args)
	if (pPlayer == nil or eventIndex == 1) then
		return
	end

	local player = CreatureObject(pPlayer)
	local playerId = tostring(SceneObject(pPlayer):getObjectID())
	local f = self:split(readStringData(playerId .. ":hydianAuctionLot") or "", ":")
	local slot = tonumber(f[1])
	local lot = self:getLot(slot)

	if (lot == nil or lot.id ~= tonumber(f[2]) or getTimestamp() >= lot.finish) then
		player:sendSystemMessage("That lot has closed.")
		return
	end

	local amount = tonumber((tostring(args):gsub("[^%d]", "")))
	local minimum = self:minimumBid(lot)

	if (amount == nil or amount < minimum) then
		player:sendSystemMessage("Your bid must be at least " .. self:credits(minimum) .. ".")
		return
	end

	if (amount % self.bidStep ~= 0) then
		player:sendSystemMessage("Bids go up in steps of " .. self:credits(self.bidStep) .. ": try " .. self:credits(amount - amount % self.bidStep)
			.. " or " .. self:credits(amount - amount % self.bidStep + self.bidStep) .. ".")
		return
	end

	if (player:getBankCredits() < amount) then
		player:sendSystemMessage("You don't have " .. self:credits(amount) .. " in the bank.")
		return
	end

	player:subtractBankCredits(amount)

	-- The previous high bid (the bidder's own, if they are raising it) is kept for them to collect.
	if (lot.bidderId ~= "0" and lot.bidderId ~= "") then
		self:setNumber("refund:" .. lot.bidderId, self:getNumber("refund:" .. lot.bidderId) + lot.bid)

		if (lot.bidderId ~= playerId) then
			sendMail(self.auctioneerName, "Outbid: " .. lot.name, "Someone bid " .. self:credits(amount) .. " on " .. lot.name
				.. ". Your " .. self:credits(lot.bid) .. " is waiting for you at the Hydian Crossroads, docking bay two. "
				.. "Talk to me to collect it, or to bid again.", lot.bidderName)
		end
	end

	lot.bid = amount
	lot.bidderId = playerId
	lot.bidderName = player:getFirstName()
	lot.bids = lot.bids + 1
	self:saveLot(slot, lot)

	player:sendSystemMessage("You are the high bidder on " .. lot.name .. " at " .. self:credits(amount) .. " (" .. self:timeLeft(lot) .. ").")
end

-- Lightsabers won here are bound to the winner's account: every character on the account can use one (Jedi and Grey Jedi only),
-- nobody on another account can. The C++ side (AccountBinding.h) reads this tag.
HydianAuction.boundTemplates = { elite_ls_adeen = true, elite_ls_umakk = true }

function HydianAuction:bindToAccount(pPlayer, lootID, template)
	if (not self.boundTemplates[template]) then
		return
	end

	local pItem = getSceneObject(lootID)
	local pGhost = CreatureObject(pPlayer):getPlayerObject()

	if (pItem ~= nil and pGhost ~= nil) then
		TangibleObject(pItem):setLuaStringData("accountBound", tostring(PlayerObject(pGhost):getAccountID()))
	end
end

function HydianAuction:collect(pPlayer, playerId)
	local player = CreatureObject(pPlayer)
	local refund = self:getNumber("refund:" .. playerId)

	if (refund > 0) then
		self:setNumber("refund:" .. playerId, 0)
		player:addBankCredits(refund, true)
		player:sendSystemMessage(self:credits(refund) .. " has been returned to your bank.")
	end

	local wins = self:getWinnings(playerId)

	if (#wins == 0) then
		return
	end

	local pInventory = player:getSlottedObject("inventory")

	if (pInventory == nil) then
		return
	end

	local kept = {}

	for i = 1, #wins, 1 do
		if (SceneObject(pInventory):isContainerFullRecursive()) then
			table.insert(kept, wins[i])
		else
			local lootID = createLoot(pInventory, wins[i].template, self.lootLevel, true)

			if (lootID ~= nil and lootID ~= 0) then
				self:bindToAccount(pPlayer, lootID, wins[i].template)
				player:sendSystemMessage("You collect " .. wins[i].name .. ".")
			else
				table.insert(kept, wins[i])
			end
		end
	end

	self:saveWinnings(playerId, kept)

	if (#kept > 0) then
		player:sendSystemMessage("Your inventory is full. Make room and talk to me again for the rest (" .. #kept .. " left).")
	end
end
