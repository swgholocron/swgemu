-- Offline test for custom_scripts/screenplays/dark_jedi_claims.lua with a fake engine.
--   lua5.3 tools/lua_tests/dark_jedi_claims_test.lua
local root = arg[0]:gsub("tools/lua_tests/[^/]*$", "")
if root == "" then root = "./" end

local objects, nextId, memory, events, observers, loots, broadcasts, now = {}, 1, {}, {}, {}, {}, {}, 9000000
local say = print
print = function() end
function printf() end

local function newObject(kind, name, x, y)
	local o = { id = nextId, kind = kind, name = name, x = x or 0, y = y or 0, gone = false, dead = false, cash = 0, messages = {}, dealers = {}, zone = "tatooine" }
	objects[nextId] = o
	nextId = nextId + 1
	return o
end

local function newPlayer(name, x, y)
	local p = newObject("player", name, x, y)
	p.inventory = newObject("container", "inventory")
	return p
end

function SceneObject(p)
	return {
		getObjectID = function() return p.id end,
		isPlayerCreature = function() return p.kind == "player" end,
		destroyObjectFromWorld = function() p.gone = true; objects[p.id] = nil end,
		getSlottedObject = function() return p.inventory end,
		isContainerFullRecursive = function() return p.full end,
		getPlayersInRange = function(_, range)
			local t = {}
			for _, o in pairs(objects) do
				if o.kind == "player" and math.sqrt((p.x - o.x) ^ 2 + (p.y - o.y) ^ 2) <= range then t[#t + 1] = o end
			end
			return t
		end,
	}
end

function CreatureObject(p)
	return {
		isDead = function() return p.dead end,
		getDamageDealerList = function() return p.dealers end,
		addCashCredits = function(_, n) p.cash = p.cash + n end,
		sendSystemMessage = function(_, m) p.messages[#p.messages + 1] = m end,
		getFirstName = function() return p.name end,
	}
end

local spawned, spawnFails = {}, false
function spawnMobile(zone, template, respawn, x, z, y, heading, cell)
	local o = newObject("mobile", template, x, y)
	o.zone, o.template = zone, template
	spawned[#spawned + 1] = o
	return o
end
function getSpawnPoint(zone, x, y, min, max) if spawnFails then return nil end return { x + min, 0, y + min } end
local zonesOff = {}
function isZoneEnabled(z) return not zonesOff[z] end
function getSceneObject(id) return objects[id] end
function getRandomNumber(a, b) return math.random(a, b) end
function getTimestamp() return now end
local data, strings = {}, {}
function writeSharedMemory(k, v) memory[k] = v end
function readSharedMemory(k) return memory[k] or 0 end
function writeStringSharedMemory(k, v) memory[k] = v end
function readStringSharedMemory(k) return memory[k] or "" end
function deleteSharedMemory(k) memory[k] = nil end
function deleteStringSharedMemory(k) memory[k] = nil end
function writeData(k, d) writeSharedMemory(string.format(k), d) end
function readData(k) return readSharedMemory(string.format(k)) end
function deleteData(k) deleteSharedMemory(string.format(k)) end
function writeStringData(k, d) writeStringSharedMemory(string.format(k), string.format(d)) end
function readStringData(k) return readStringSharedMemory(string.format(k)) end
function deleteStringData(k) deleteStringSharedMemory(string.format(k)) end
function createEvent(ms, play, fn, p, arg) events[#events + 1] = { play = play, fn = fn } end
function createObserver(ev, play, fn, p) observers[#observers + 1] = { ev = ev, play = play, fn = fn, p = p } end
function createLoot(inv, group, level) loots[#loots + 1] = { inv = inv, group = group, level = level } return 1 end
function broadcastToGalaxy(p, text) assert(p == nil); broadcasts[#broadcasts + 1] = text end
function registerScreenPlay() end
ScreenPlay = { new = function(_, t) return t end }
customOn = true
function isCustomContentEnabled(f) assert(f == "DarkJediClaims"); return customOn end
OBJECTDESTRUCTION = 2

seasonOverrides = {}
function seasonEffect(n, d) if seasonOverrides[n] ~= nil then return seasonOverrides[n] end return d end

dofile(root .. "MMOCoreORB/bin/scripts/custom_scripts/screenplays/dark_jedi_claims.lua")

local fails = 0
local function check(cond, msg)
	if cond then say("PASS " .. msg) else say("FAIL " .. msg) fails = fails + 1 end
end

local function fresh()
	objects, memory, events, observers, spawned, loots, broadcasts = {}, {}, {}, {}, {}, {}, {}
	nextId = 1
	DarkJediClaims:start()
	for _ = 1, 8 do
		now = now + 30
		DarkJediClaims:maintain()
	end
end

-- Kill a Dark Jedi the way the engine does: mark it dead, then run the observer with its damage dealers.
local function kill(m, dealers)
	m.dead = true
	m.dealers = dealers
	DarkJediClaims:memberKilled(m, dealers[1])
end

local function members(slot)
	local list = {}
	for id in string.gmatch(DarkJediClaims:getText(slot, "members"), "[^,]+") do list[#list + 1] = objects[tonumber(id)] end
	return list
end

math.randomseed(3)

-- 1. a claim goes up
fresh()
check(DarkJediClaims:getNumber(1, "active") == 1 and DarkJediClaims:getNumber(2, "active") == 1, "two claims go up")
check(#members(1) == 4 and DarkJediClaims:getNumber(1, "stage") == 1, "each starts at stage 1 with its camp")
check(#broadcasts == 2 and broadcasts[1]:find("claimed territory"), "each is announced: " .. broadcasts[1])
check(#observers == #spawned and observers[1].fn == "memberKilled", "every Dark Jedi has a kill observer")

-- 2. places respect difficulty and don't overlap
local dup, bad = false, false
for _ = 1, 60 do
	fresh()
	local a, b = DarkJediClaims:getText(1, "label") .. DarkJediClaims:getText(1, "zone"), DarkJediClaims:getText(2, "label") .. DarkJediClaims:getText(2, "zone")
	if a == b then dup = true end
	for slot = 1, 2 do
		local tier = DarkJediClaims:getNumber(slot, "tier")
		for _, pl in ipairs(DarkJediClaims.places) do
			if pl.label == DarkJediClaims:getText(slot, "label") and pl.zone == DarkJediClaims:getText(slot, "zone") and (tier < pl.minTier or tier > pl.maxTier) then bad = true end
		end
	end
end
check(not dup and not bad, "no shared areas, difficulty fits the planet (60 runs)")

-- 3. every template the claims use exists in the game's lists
local known = {}
local function templateExists(name)
	local found = false
	for _, dir in ipairs({ "MMOCoreORB/bin/scripts/mobile", "MMOCoreORB/bin/scripts/custom_scripts/mobile" }) do
		local p = io.popen('grep -rl "CreatureTemplates:addCreatureTemplate(' .. name .. ', \\"' .. name .. '\\")" ' .. root .. dir .. ' 2>/dev/null | head -1')
		local out = p:read("*l")
		p:close()
		if out and out ~= "" then found = true end
	end
	return found
end
local missing = {}
for tier, def in ipairs(DarkJediClaims.tiers) do
	local names = { def.leader }
	for _, stage in ipairs(def.stages) do for _, e in ipairs(stage) do names[#names + 1] = e[1] end end
	for _, n in ipairs(names) do if not known[n] then known[n] = true if not templateExists(n) then missing[#missing + 1] = n end end end
end
check(#missing == 0, "every Dark Jedi template exists" .. (#missing > 0 and (": missing " .. table.concat(missing, ", ")) or ""))

-- 4. growth: uncontested claims dig in every 20 minutes, the third brings the leader
fresh()
local before = #members(1)
now = now + 20 * 60 + 1
DarkJediClaims:maintain()
check(DarkJediClaims:getNumber(1, "stage") == 2 and #members(1) > before, "stage 2 after 20 minutes alone")
check(broadcasts[#broadcasts]:find("dug in deeper"), "growth is announced")
now = now + 20 * 60 + 1
DarkJediClaims:maintain()
check(DarkJediClaims:getNumber(1, "stage") == 3, "stage 3 after another 20")
local tier = DarkJediClaims:getNumber(1, "tier")
local leaderCount = 0
for _, m in ipairs(members(1)) do if m.template == DarkJediClaims.tiers[tier].leader then leaderCount = leaderCount + 1 end end
check(leaderCount >= 1 and broadcasts[#broadcasts]:find("leader"), "stage 3 brings its leader")
now = now + 20 * 60 + 1
local count3 = #members(1)
DarkJediClaims:maintain()
check(#members(1) == count3, "no stage 4")

-- 5. a fight pauses growth
fresh()
local fighter = newPlayer("Fighter", members(1)[1].x + 10, members(1)[1].y)
now = now + 20 * 60 + 1
DarkJediClaims:maintain()
check(DarkJediClaims:getNumber(1, "stage") == 1, "a player nearby: no growth")
objects[fighter.id] = nil
now = now + 61
DarkJediClaims:maintain()
check(DarkJediClaims:getNumber(1, "stage") == 2, "growth resumes a minute after they leave")

-- 6. abandoned after three hours
fresh()
local camp = members(1)
now = now + 3 * 3600 + 1
DarkJediClaims:maintain()
local allGone = true
for _, m in ipairs(camp) do if not m.gone then allGone = false end end
check(allGone and DarkJediClaims:getNumber(1, "active") == 0, "an ignored claim leaves after three hours")
check(broadcasts[#broadcasts]:find("Nobody stopped them"), "and says so")
check(DarkJediClaims:getNumber(1, "nextPost") >= now + 30 * 60 and DarkJediClaims:getNumber(1, "nextPost") <= now + 60 * 60, "next claim in 30 to 60 minutes")

-- 7. clearing pays the pool
fresh()
local alice, bob, carol = newPlayer("Alice"), newPlayer("Bob"), newPlayer("Carol")
local camp1 = members(1)
tier = DarkJediClaims:getNumber(1, "tier")
-- Alice and Bob each hurt every member; Carol only touches one (1 point)
for i, m in ipairs(camp1) do kill(m, i == 1 and { alice, bob, carol } or { alice, bob }) end
DarkJediClaims:maintain()
check(DarkJediClaims:getNumber(1, "active") == 0, "all dead: the claim is cleared")
local credits = DarkJediClaims.tiers[tier].creditsPerStage * 1
check(alice.cash == credits and bob.cash == credits, "Alice and Bob are paid for stage 1 (" .. alice.cash .. ")")
check(carol.cash == 0, "Carol had one point, no pay")
check(#loots >= 2, "bonus loot was created")
check(alice.messages[#alice.messages]:find("Your share"), "players are told")
check(broadcasts[#broadcasts]:find("cleared by") and broadcasts[#broadcasts]:find("Alice"), "the clear is announced with names")
check(DarkJediClaims:getNumber(1, "nextPost") > now, "slot waits before the next claim")

-- 8. the leader is worth three points: a stage 3 claim
fresh()
now = now + 20 * 60 + 1; DarkJediClaims:maintain()
now = now + 20 * 60 + 1; DarkJediClaims:maintain()
tier = DarkJediClaims:getNumber(1, "tier")
local all = members(1)
local leader
for _, m in ipairs(all) do if m.template == DarkJediClaims.tiers[tier].leader then leader = m end end
local solo = newPlayer("Solo")
for _, m in ipairs(all) do if m ~= leader then kill(m, {}) end end
kill(leader, { solo })
loots = {}
DarkJediClaims:maintain()
check(solo.cash == DarkJediClaims.tiers[tier].creditsPerStage * 3, "killing only the leader (3 points) pays stage 3 money (" .. solo.cash .. ")")
check(DarkJediClaims:rollsFor(2) == 1 and DarkJediClaims:rollsFor(6) == 2 and DarkJediClaims:rollsFor(12) == 3 and DarkJediClaims:rollsFor(99) == 3, "bonus rolls: 1, then +1 per 6 points, max 3")

-- 9. tier 3 gets the extra named weapon chance, a full inventory stops the loot
local def3 = DarkJediClaims.tiers[3]
local rich, packed = newPlayer("Rich"), newPlayer("Packed")
packed.inventory.full = true
loots = {}
math.randomseed(1)
DarkJediClaims:pay(packed, 3, 1, 2)
check(#loots == 0 and packed.cash == def3.creditsPerStage, "full inventory: credits paid, no loot")
local named = 0
for i = 1, 200 do DarkJediClaims:pay(rich, 3, 1, 2) end
for _, l in ipairs(loots) do if l.group == "eliteWeaponsNamed" then named = named + 1 end end
check(named > 60 and named < 140, "tier 3 adds a named weapon about half the time (" .. named .. "/200)")

-- 10. a Dark Jedi that vanished counts as dead; offline players are skipped
fresh()
camp1 = members(1)
local online, offline = newPlayer("Online"), newPlayer("Offline")
for i, m in ipairs(camp1) do
	if i == 1 then objects[m.id] = nil else kill(m, { online, offline }) end
end
objects[offline.id] = nil
DarkJediClaims:maintain()
check(DarkJediClaims:getNumber(1, "active") == 0 and online.cash > 0, "a vanished member doesn't block the clear, online player is paid")

-- 11. memory is cleaned up
local leftover = 0
for k in pairs(memory) do if k:find("DarkJediClaims:member:") and k:find(":weight") then
	-- only members of claims still active may remain
	local id = tonumber(k:match("member:(%d+):"))
	local active = false
	for slot = 1, 2 do for mid in string.gmatch(DarkJediClaims:getText(slot, "members"), "[^,]+") do if tonumber(mid) == id then active = true end end end
	if not active then leftover = leftover + 1 end
end end
check(leftover == 0, "per-member keys of finished claims are deleted")

-- 12. spawning problems and the switch
objects, memory, events, spawned = {}, {}, {}, {}
spawnFails = true
DarkJediClaims:start()
now = now + 100
DarkJediClaims:maintain()
check(#spawned == 0 and DarkJediClaims:getNumber(1, "active") == 0 and DarkJediClaims:getNumber(1, "nextPost") == now + 60, "no spawn point: nothing up, retry in a minute")
spawnFails = false
customOn = false
events = {}
DarkJediClaims:start()
check(#events == 0, "switch off: nothing starts")
customOn = true
zonesOff = { tatooine = true, naboo = true, corellia = true, rori = true, talus = true, dantooine = true, dathomir = true, lok = true }
fresh()
check(DarkJediClaims:getNumber(1, "active") == 1 and (DarkJediClaims:getText(1, "zone") == "endor" or DarkJediClaims:getText(1, "zone") == "yavin4") and DarkJediClaims:getNumber(1, "tier") == 3, "with only the harsh planets enabled only a tier 3 claim can go up")
zonesOff = {}

-- 13. season effects
seasonOverrides = { claimSlots = 1 }
fresh()
check(DarkJediClaims:getNumber(3, "active") == 1, "Dark Side Surge: a third claim goes up")
seasonOverrides = { claimPay = 1.5 }
local payer = newPlayer("Payer")
DarkJediClaims:pay(payer, 1, 1, 2)
check(payer.cash == math.floor(DarkJediClaims.tiers[1].creditsPerStage * 1.5), "claimPay multiplies credits")
seasonOverrides = { claimHardWeight = 100 }
local allHard = true
for _ = 1, 50 do if DarkJediClaims:rollTier() ~= 3 then allHard = false end end
seasonOverrides = {}
check(allHard, "claimHardWeight 100 always rolls the hardest")
local hard = 0
for _ = 1, 2000 do if DarkJediClaims:rollTier() == 3 then hard = hard + 1 end end
check(hard > 300 and hard < 500, "normal hardest share is about 20% (" .. hard .. "/2000)")

say(fails == 0 and "\nALL PASSED" or ("\n" .. fails .. " FAILED"))
os.exit(fails == 0 and 0 or 1)
