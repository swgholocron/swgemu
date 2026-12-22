-- Galactic Season.
--
-- The galaxy runs through themed seasons, one after another (never the same twice in a row). A season starts with a
-- galaxy-wide announcement, players are reminded of it when they log in, and while it runs it changes how the other
-- custom features behave. The effects are looked up with seasonEffect("name", default) from those features; with the
-- season system off (or no season running) every lookup returns its default, so nothing else needs to know.
--
-- Effects:
--   claimSlots       extra Dark Jedi claims standing at once (Dark Jedi Territory Claims)
--   claimDelay       multiplier on the wait before the next claim goes up
--   claimPay         multiplier on the credits a cleared claim pays
--   invasionDelay    multiplier on the wait between Dark Jedi invasions
--   invasionPay      multiplier on the credits a held town pays
--   claimHardWeight  percent of new claims that are the hardest difficulty (default 20)
--   huntRespawn      multiplier on the wait before an Ambush Hunt beast comes back
--   huntBonusRolls   extra bonus loot rolls for ambushers
--   bountyRepost     multiplier on the wait before a Bounty Board target is replaced
--   bountyPay        multiplier on Bounty Board credits
--   bossSecondChance percent chance a world boss rolls a second modifier (default 35)
--
-- The running season is kept in persistent quest statuses, so it carries on across restarts. Config (Custom Content in
-- conf/config.lua): CustomGalacticSeason (switch), CustomSeasonDays (length), CustomSeasonForce (hold one season).

GalacticSeason = ScreenPlay:new {
	numberOfActs = 1,
	screenplayName = "GalacticSeason",

	keyPrefix = "GalacticSeason:",
	checkMilliseconds = 60 * 1000,
	defaultDays = 14,
	secondsPerDay = 24 * 60 * 60,

	-- length is a share of CustomSeasonDays
	seasons = {
		[1] = { name = "Dark Side Surge", length = 1.0,
			description = "The dark side is rising. More Dark Jedi claims appear, they come back faster, invasions come twice as often, and clearing or holding one pays half as much again.",
			effects = { claimSlots = 1, claimDelay = 0.5, claimPay = 1.5, claimHardWeight = 35, invasionDelay = 0.5, invasionPay = 1.5 } },
		[2] = { name = "Hunting Season", length = 1.0,
			description = "Game is plentiful. Bounty and ambush targets come back twice as fast, bounties pay a quarter more, and ambushers get an extra loot roll.",
			effects = { bountyRepost = 0.5, bountyPay = 1.25, huntRespawn = 0.5, huntBonusRolls = 1 } },
		[3] = { name = "Blood Moon", length = 1.0,
			description = "A red moon hangs over the galaxy. World bosses are far more likely to carry two modifiers, and bounties pay half as much again.",
			effects = { bossSecondChance = 75, bountyPay = 1.5, claimHardWeight = 30 } },
		[4] = { name = "The Long Calm", length = 0.5,
			description = "A quiet spell. Nothing special this week.",
			effects = {} },
	},
}

registerScreenPlay("GalacticSeason", true)

-----------------------------------------------------------------------------------------------
-- storage (persistent quest statuses)
-----------------------------------------------------------------------------------------------
function GalacticSeason:key(name)
	return self.keyPrefix .. name
end

function GalacticSeason:getNumber(name)
	return tonumber(getQuestStatus(self:key(name))) or 0
end

function GalacticSeason:setNumber(name, value)
	if (value == nil or value == 0) then
		removeQuestStatus(self:key(name))
	else
		setQuestStatus(self:key(name), tostring(value))
	end
end

function GalacticSeason:isEnabled()
	return isCustomContentEnabled("GalacticSeason")
end

function GalacticSeason:days()
	local days = getCustomConfigNumber("CustomSeasonDays", self.defaultDays)

	if (days < 1) then
		days = self.defaultDays
	end

	return days
end

-- The season that is running now, or nil: the held one if CustomSeasonForce is set, else the stored one.
function GalacticSeason:currentId()
	local forced = getCustomConfigNumber("CustomSeasonForce", 0)

	if (forced >= 1 and self.seasons[forced] ~= nil) then
		return forced
	end

	local id = self:getNumber("current")

	if (self.seasons[id] ~= nil) then
		return id
	end

	return nil
end

function GalacticSeason:current()
	local id = self:currentId()

	if (id == nil) then
		return nil
	end

	return self.seasons[id], id
end

-- Looked up by the other features. Returns the default whenever there is no season to ask.
function GalacticSeason:effect(name, default)
	if (not self:isEnabled()) then
		return default
	end

	local season = self:current()

	if (season == nil or season.effects[name] == nil) then
		return default
	end

	return season.effects[name]
end

function seasonEffect(name, default)
	return GalacticSeason:effect(name, default)
end

function GalacticSeason:daysLeft()
	local left = self:getNumber("ends") - getTimestamp()

	if (left <= 0) then
		return 0
	end

	return math.ceil(left / self.secondsPerDay)
end

-- "Hunting Season, 6 days left" for notices; nil when no season is running.
function GalacticSeason:summary()
	if (not self:isEnabled()) then
		return nil
	end

	local season = self:current()

	if (season == nil) then
		return nil
	end

	if (getCustomConfigNumber("CustomSeasonForce", 0) >= 1) then
		return season.name
	end

	local left = self:daysLeft()

	return season.name .. ", " .. left .. " day" .. (left == 1 and "" or "s") .. " left"
end

-----------------------------------------------------------------------------------------------
-- rotation
-----------------------------------------------------------------------------------------------
function GalacticSeason:start()
	if (not self:isEnabled()) then
		return
	end

	self:refresh()
	createEvent(self.checkMilliseconds, "GalacticSeason", "maintain", nil, "")
end

function GalacticSeason:maintain()
	self:refresh()
	createEvent(self.checkMilliseconds, "GalacticSeason", "maintain", nil, "")
end

-- Starts a season when none is running or the running one is over, and follows CustomSeasonForce.
function GalacticSeason:refresh()
	local now = getTimestamp()
	local forced = getCustomConfigNumber("CustomSeasonForce", 0)
	local stored = self:getNumber("current")

	if (forced >= 1 and self.seasons[forced] ~= nil) then
		if (stored ~= forced) then
			self:begin(forced, now)
		end

		return
	end

	if (self.seasons[stored] == nil or now >= self:getNumber("ends")) then
		self:begin(self:pickNext(stored), now)
	end
end

-- Any season but the one that just ended.
function GalacticSeason:pickNext(previous)
	local options = {}

	for id = 1, #self.seasons do
		if (id ~= previous) then
			options[#options + 1] = id
		end
	end

	return options[getRandomNumber(1, #options)]
end

function GalacticSeason:begin(id, now)
	local season = self.seasons[id]
	local seconds = math.floor(self:days() * season.length * self.secondsPerDay)

	self:setNumber("current", id)
	self:setNumber("ends", now + seconds)

	local days = math.max(1, math.floor(seconds / self.secondsPerDay))

	broadcastToGalaxy(nil, "\\#ffcc33 A new Galactic Season begins: " .. season.name .. ". " .. season.description
		.. " It runs for " .. days .. " day" .. (days == 1 and "" or "s") .. ".")
	printf("GalacticSeason: %s begins (%d seconds)\n", season.name, seconds)
end

-----------------------------------------------------------------------------------------------
-- login reminder (called from PlayerTriggers:playerLoggedIn)
-----------------------------------------------------------------------------------------------
function GalacticSeason:playerLoggedIn(pPlayer)
	if (pPlayer == nil or not self:isEnabled()) then
		return
	end

	local season = self:current()

	if (season == nil) then
		return
	end

	CreatureObject(pPlayer):sendSystemMessage("Galactic Season: " .. self:summary() .. ". " .. season.description)
end
