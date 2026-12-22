-- Offline test for custom_scripts/screenplays/bounty_board.lua with a fake engine.
--   lua5.3 tools/lua_tests/bounty_board_test.lua
local root = arg[0]:gsub("tools/lua_tests/[^/]*$", "")
if root == "" then root = "./" end

----------------------------------------------------------------------------------- fake engine
local objects, nextId, memory, events, observers, broadcasts, loots, now = {}, 1, {}, {}, {}, {}, {}, 1000000
local say = print
print = function() end
function printf() end -- silence the module's log lines

local function newObject(kind, name)
	local o = { id = nextId, kind = kind, name = name, cash = 0, combat = false, gone = false, data = {}, messages = {}, waypoints = {},
		inventoryFull = false, zone = "tatooine" }
	objects[nextId] = o
	nextId = nextId + 1
	return o
end

function SceneObject(p)
	return {
		getObjectID = function() return p.id end,
		isPlayerCreature = function() return p.kind == "player" end,
		setCustomObjectName = function(_, n) p.name = n end,
		destroyObjectFromWorld = function() p.gone = true; objects[p.id] = nil end,
		getSlottedObject = function() return p.inventory end,
		isContainerFullRecursive = function() return p.inventoryFull end,
	}
end

function CreatureObject(p)
	return {
		isInCombat = function() return p.combat end,
		getDamageDealerList = function() return p.dealers end,
		addCashCredits = function(_, n) p.cash = p.cash + n end,
		sendSystemMessage = function(_, m) p.messages[#p.messages + 1] = m end,
		getFirstName = function() return p.name end,
		getPlayerObject = function() return p end,
	}
end

function PlayerObject(p)
	return {
		getWaypointAt = function(_, x, y, zone)
			for _, w in ipairs(p.waypoints) do if w.x == x and w.y == y and w.zone == zone then return w end end
		end,
		addWaypoint = function(_, zone, name, desc, x, z, y) p.waypoints[#p.waypoints + 1] = { zone = zone, name = name, x = x, y = y } end,
	}
end

WAYPOINT_ORANGE = 5
local spawnFails = false
local spawned = {}
function spawnMobile(zone, template, respawn, x, z, y, heading, cell)
	local o = newObject("mobile", template)
	o.zone, o.template, o.x, o.y = zone, template, x, y
	spawned[#spawned + 1] = o
	return o
end
function getSpawnPoint(zone, x, y, min, max)
	if spawnFails then return nil end
	return { x + 10, 0, y + 10 }
end

local zonesOff = {}
function isZoneEnabled(z) return not zonesOff[z] end
function getSceneObject(id) return objects[id] end
function getRandomNumber(a, b) return math.random(a, b) end
function getTimestamp() return now end
function writeSharedMemory(k, v) memory[k] = v end
function readSharedMemory(k) return memory[k] or 0 end
function writeStringSharedMemory(k, v) memory[k] = v end
function readStringSharedMemory(k) return memory[k] or "" end
function writeData(k, d) writeSharedMemory(string.format(k), d) end
function readData(k) return readSharedMemory(string.format(k)) end
function writeStringData(k, d) writeStringSharedMemory(string.format(k), string.format(d)) end
function readStringData(k) return readStringSharedMemory(string.format(k)) end
function readScreenPlayData(p, play, var) return p.data[play .. ":" .. var] or "" end
function writeScreenPlayData(p, play, var, v) p.data[play .. ":" .. var] = v end
function createEvent(ms, play, fn, p, arg) events[#events + 1] = { play = play, fn = fn, p = p, arg = arg } end
function createObserver(ev, play, fn, p) observers[#observers + 1] = { ev = ev, play = play, fn = fn, p = p } end
function createLoot(inv, group, level, max) loots[#loots + 1] = { inv = inv, group = group, level = level } return 1 end
function broadcastToGalaxy(p, text) broadcasts[#broadcasts + 1] = text end
function registerScreenPlay() end
ScreenPlay = { new = function(_, t) return t end }
customOn = true
function isCustomContentEnabled(f) assert(f == "BountyBoard"); return customOn end
OBJECTDESTRUCTION, OBJECTRADIALUSED = 7, 8

local suiShown
SuiListBox = { new = function(play, fn)
	local s = { rows = {}, play = play, fn = fn }
	s.setProperty = function() end
	s.setTitle = function(t) s.title = t end
	s.setPrompt = function(t) s.prompt = t end
	s.add = function(t) s.rows[#s.rows + 1] = t end
	s.sendTo = function(p) suiShown = s end
	return s
end }

seasonOverrides = {}
function seasonEffect(n, d) if seasonOverrides[n] ~= nil then return seasonOverrides[n] end return d end

dofile(root .. "MMOCoreORB/bin/scripts/custom_scripts/screenplays/bounty_board.lua")

local function runEvents()
	local due = events
	events = {}
	for _, e in ipairs(due) do
		if e.fn ~= "maintain" then _G[e.play][e.fn](_G[e.play], e.p, e.arg) end
	end
end

local fails = 0
local function check(cond, msg)
	if cond then say("PASS " .. msg) else say("FAIL " .. msg) fails = fails + 1 end
end

local function newPlayer(name)
	local p = newObject("player", name or "Tester")
	p.inventory = newObject("container", "inventory")
	return p
end

-- A fresh board: start, then let the staggered posts run.
local function freshBoard()
	memory, events, observers, spawned, loots, broadcasts = {}, {}, {}, {}, {}, {}
	BountyBoard:start()
	-- the first bounties are spaced out; let the checks run until all five are due
	for _ = 1, 6 do
		now = now + 20
		BountyBoard:maintain()
	end
end

local function target(tier) return objects[BountyBoard:getNumber(tier, "targetId")] end

local function kill(tier, dealers)
	local t = target(tier)
	t.dealers = dealers
	BountyBoard:targetKilled(t, dealers[1])
end

----------------------------------------------------------------------------------- tests
math.randomseed(11)

-- 1. a board posts five bounties
freshBoard()
local all = true
for tier = 1, 5 do all = all and target(tier) ~= nil and target(tier).template == "bounty_target_" .. tier end
check(all, "one bounty per tier, each from its own template")
check(#observers == 5 and observers[1].fn == "targetKilled", "every target gets a kill observer")
check(target(3).name:find("Bounty T3") and target(3).name:find("%[") ~= nil, "target is named with its tier: " .. target(3).name)

-- 2. no two bounties in one area, and areas respect the tier
local seen, dup, badPlace = {}, false, false
for i = 1, 40 do
	freshBoard()
	seen = {}
	for tier = 1, 5 do
		local area = BountyBoard:getText(tier, "label") .. BountyBoard:getText(tier, "zone")
		if seen[area] then dup = true end
		seen[area] = true
		for _, pl in ipairs(BountyBoard.places) do
			if pl.label == BountyBoard:getText(tier, "label") and pl.zone == BountyBoard:getText(tier, "zone") and pl.minTier > tier then badPlace = true end
		end
	end
end
check(not dup, "no two bounties share an area (40 boards)")
check(not badPlace, "tier never gets an area above its minimum tier (40 boards)")

-- 3. no spawn point anywhere: nothing posts, retry is scheduled
memory, events, spawned = {}, {}, {}
spawnFails = true
BountyBoard:start()
now = now + 100
BountyBoard:maintain()
check(#spawned == 0 and BountyBoard:getNumber(1, "targetId") == 0, "no spawn point: nothing posted, no crash")
check(BountyBoard:getNumber(1, "nextPost") == now + 60, "retry after a minute")
spawnFails = false
now = now + 61
BountyBoard:maintain()
check(target(1) ~= nil, "maintain posts it once spawning works")

-- 4. zones that are off are skipped
zonesOff = { tatooine = true, naboo = true, corellia = true, rori = true, talus = true, dantooine = true, dathomir = true }
freshBoard()
check(target(1) == nil and target(4) ~= nil and target(4).zone == "endor", "only enabled zones are used")
zonesOff = {}

-- 5. a tier 1 kill
freshBoard()
local p = newPlayer("Alice")
kill(1, { p })
check(p.cash == 15000, "tier 1 at streak 0 pays 15000 (" .. p.cash .. ")")
check(#loots == 1 and loots[1].group == "tierone" and loots[1].inv == p.inventory, "one bonus loot roll into the inventory")
check(BountyBoard:getStreak(p) == 1, "streak goes to 1")
check(BountyBoard:getNumber(1, "targetId") == 0 and BountyBoard:getNumber(1, "nextPost") == now + 300, "slot cleared and reposts in 5 minutes")
check(p.messages[#p.messages]:find("streak is now 1"), "player is told: " .. p.messages[#p.messages])
now = now + 300
BountyBoard:maintain()
check(target(1) ~= nil, "a new tier 1 bounty goes up after the delay")

-- 6. streak maths
check(BountyBoard:payout(1, 0) == 15000 and BountyBoard:payout(1, 3) == 19500 and BountyBoard:payout(1, 10) == 30000 and BountyBoard:payout(1, 50) == 30000, "pay +10% per point, capped at double")
check(BountyBoard:extraRolls(0) == 1 and BountyBoard:extraRolls(3) == 1 and BountyBoard:extraRolls(4) == 2 and BountyBoard:extraRolls(8) == 3 and BountyBoard:extraRolls(40) == 3, "bonus rolls: 1, 2 at four, 3 at eight, never more")
check(BountyBoard:unlockedTier(0) == 1 and BountyBoard:unlockedTier(2) == 2 and BountyBoard:unlockedTier(5) == 3 and BountyBoard:unlockedTier(7) == 4 and BountyBoard:unlockedTier(8) == 5, "tiers unlock at streaks 0, 2, 4, 6, 8")

-- 7. a locked tier pays nothing
freshBoard()
local rookie = newPlayer("Rookie")
kill(2, { rookie })
check(rookie.cash == 0 and BountyBoard:getStreak(rookie) == 0 and #loots == 0, "locked tier: no pay, no streak, no bonus loot")
check(rookie.messages[1]:find("isn't high enough"), "locked tier: player is told why")
check(BountyBoard:getNumber(2, "targetId") == 0, "locked tier: the bounty is still used up")

-- 8. unlocked tier pays with the streak bonus
freshBoard()
local vet = newPlayer("Vet")
writeScreenPlayData(vet, "BountyBoard", "streak", "4")
writeScreenPlayData(vet, "BountyBoard", "lastKill", tostring(now - 100))
kill(3, { vet })
check(vet.cash == 140000 and #loots == 2 and loots[1].group == "tierthree", "streak 4 on tier 3: 100000 +40%, two loot rolls (" .. vet.cash .. ", " .. #loots .. ")")
check(BountyBoard:getStreak(vet) == 5, "streak goes to 5")

-- 9. a streak left for a day is lost
local stale = newPlayer("Stale")
writeScreenPlayData(stale, "BountyBoard", "streak", "7")
writeScreenPlayData(stale, "BountyBoard", "lastKill", tostring(now - 25 * 3600))
check(BountyBoard:getStreak(stale) == 0, "a streak with no kill for 25 hours is reset")
writeScreenPlayData(stale, "BountyBoard", "streak", "7")
writeScreenPlayData(stale, "BountyBoard", "lastKill", tostring(now - 23 * 3600))
check(BountyBoard:getStreak(stale) == 7, "a streak with a kill 23 hours ago is kept")

-- 10. several dealers, and non players
freshBoard()
local a, b = newPlayer("A"), newPlayer("B")
local pet = newObject("mobile", "pet")
kill(1, { a, pet, b })
check(a.cash == 15000 and b.cash == 15000 and pet.cash == 0, "everyone who hurt it is paid, pets are not")
check(#loots == 2, "each paid player gets their own bonus roll")

-- 11. full inventory still pays
freshBoard()
local full = newPlayer("Full")
full.inventory.inventoryFull = true
kill(1, { full })
check(full.cash == 15000 and #loots == 0, "full inventory: credits paid, no loot lost into nowhere")

-- 12. tier 4+ kills are announced
freshBoard()
local hero = newPlayer("Hero")
writeScreenPlayData(hero, "BountyBoard", "streak", "9")
writeScreenPlayData(hero, "BountyBoard", "lastKill", tostring(now))
kill(5, { hero })
check(#broadcasts == 1 and broadcasts[1]:find("Hero") and broadcasts[1]:find("tier 5"), "tier 5 kill is broadcast")
freshBoard()
kill(1, { newPlayer("X") })
check(#broadcasts == 0, "low tier kills are not broadcast")

-- 13. expiry
freshBoard()
local t2 = target(2)
now = now + 3 * 3600
t2.combat = true
BountyBoard:maintain()
check(target(2) == t2 and not t2.gone, "a bounty in a fight doesn't expire under the players")
t2.combat = false
BountyBoard:maintain()
check(t2.gone and BountyBoard:getNumber(2, "targetId") == 0, "an expired bounty is removed")
now = now + 1000
BountyBoard:maintain()
check(target(2) ~= nil and target(2) ~= t2, "and replaced after the repost delay")

-- 14. a target that vanished without a kill
freshBoard()
local gone = target(1)
objects[gone.id] = nil
BountyBoard:maintain()
check(BountyBoard:getNumber(1, "targetId") == 0, "a vanished target frees its slot")

-- 15. a kill observer firing for something that is not a target is ignored
local stray = newObject("mobile", "stray")
check(BountyBoard:targetKilled(stray, nil) == 1, "unknown mobile: ignored")
check(BountyBoard:targetKilled(nil, nil) == 1, "nil target: ignored")

-- 16. the board window and waypoints
freshBoard()
local v = newPlayer("Viewer")
writeScreenPlayData(v, "BountyBoard", "streak", "2")
writeScreenPlayData(v, "BountyBoard", "lastKill", tostring(now))
BountyBoard:openBoard(nil, v)
check(suiShown ~= nil and #suiShown.rows == 5, "board lists five tiers")
check(suiShown.rows[1]:find("pays") and suiShown.rows[2]:find("pays") and suiShown.rows[3]:find("LOCKED"), "tiers 1-2 pay, tier 3 is locked at streak 2")
check(suiShown.prompt:find("streak: 2") and suiShown.prompt:find("%+20%%"), "prompt shows the streak and pay bonus")
BountyBoard:boardChosen(v, nil, 0, "1")
check(#v.waypoints == 1 and v.waypoints[1].name:find("Bounty:"), "picking a row marks the area")
BountyBoard:boardChosen(v, nil, 0, "1")
check(#v.waypoints == 1, "picking it again doesn't duplicate the waypoint")
BountyBoard:boardChosen(v, nil, 1, "2")
check(#v.waypoints == 1, "cancel does nothing")
BountyBoard:boardChosen(v, nil, 0, "9")
check(#v.waypoints == 1, "a bad row does nothing")
kill(1, { newPlayer("K") })
BountyBoard:openBoard(nil, v)
check(suiShown.rows[1]:find("no bounty posted"), "an empty slot shows as empty")

-- 16b. start only schedules the check loop (posting from two events at once would double-post a tier)
memory, events, spawned = {}, {}, {}
BountyBoard:start()
check(#events == 1 and events[1].fn == "maintain" and #spawned == 0, "start schedules one maintain check and posts nothing itself")
check(BountyBoard:getNumber(3, "nextPost") == now + 40, "first bounties are spaced 20 seconds apart")

-- 17. config switch
customOn = false
memory, events, spawned = {}, {}, {}
BountyBoard:start()
check(#events == 0 and #spawned == 0, "switch off: nothing starts")
customOn = true

seasonOverrides = { bountyPay = 1.5 }
check(BountyBoard:payout(1, 0) == math.floor(BountyBoard.tiers[1].credits * 1.5), "season bountyPay multiplies the payout")
seasonOverrides = {}
check(BountyBoard:payout(1, 0) == BountyBoard.tiers[1].credits, "and is back to normal after")

say(fails == 0 and "\nALL PASSED" or ("\n" .. fails .. " FAILED"))
os.exit(fails == 0 and 0 or 1)
