-- Offline test for custom_scripts/screenplays/ambush_hunts.lua with a fake engine.
--   lua5.3 tools/lua_tests/ambush_hunts_test.lua
local root = arg[0]:gsub("tools/lua_tests/[^/]*$", "")
if root == "" then root = "./" end

local objects, nextId, memory, events, observers, loots, now = {}, 1, {}, {}, {}, {}, 5000000
local say = print
print = function() end
function printf() end

PRONE, UPRIGHT, HEALTH = 3, 0, 0

local function newObject(kind, name, x, y)
	local o = { id = nextId, kind = kind, name = name, x = x or 0, y = y or 0, gone = false, dead = false, combat = false, messages = {},
		skills = {}, posture = UPRIGHT, maskscent = false, ham = 100000, max = 100000, damageTaken = {}, zone = "tatooine" }
	objects[nextId] = o
	nextId = nextId + 1
	return o
end

local function newPlayer(name, x, y, opts)
	local p = newObject("player", name, x, y)
	p.inventory = newObject("container", "inventory")
	opts = opts or {}
	if opts.scout ~= false then p.skills["outdoors_scout_novice"] = true end
	if opts.hidden then p.posture, p.maskscent = PRONE, true end
	return p
end

function SceneObject(p)
	return {
		getObjectID = function() return p.id end,
		isPlayerCreature = function() return p.kind == "player" end,
		getDisplayedName = function() return p.name end,
		setCustomObjectName = function(_, n) p.name = n end,
		destroyObjectFromWorld = function() p.gone = true; objects[p.id] = nil end,
		getWorldPositionX = function() return p.x end,
		getWorldPositionY = function() return p.y end,
		getSlottedObject = function() return p.inventory end,
		isContainerFullRecursive = function() return p.full end,
		getDistanceTo = function(_, o) return math.sqrt((p.x - o.x) ^ 2 + (p.y - o.y) ^ 2) end,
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
		hasSkill = function(_, s) return p.skills[s] == true end,
		getPosture = function() return p.posture end,
		hasState = function(_, st) assert(st == 4194304, "mask scent state"); return p.maskscent and 1 or 0 end,
		isDead = function() return p.dead end,
		isInCombat = function() return p.combat end,
		getMaxHAM = function() return p.max end,
		inflictDamage = function(_, attacker, pool, dmg, destroy)
			assert(destroy == 0)
			p.ham = p.ham - dmg
			p.damageTaken[#p.damageTaken + 1] = dmg
		end,
		sendSystemMessage = function(_, m) p.messages[#p.messages + 1] = m end,
	}
end

local spawned, spawnFails = {}, false
function spawnMobile(zone, template, respawn, x, z, y, heading, cell)
	local o = newObject("mobile", "Beast", x, y)
	o.zone, o.template = zone, template
	spawned[#spawned + 1] = o
	return o
end
function getSpawnPoint(zone, x, y) if spawnFails then return nil end return { x + 600, 0, y + 600 } end
function isZoneEnabled() return true end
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
function createEvent(ms, play, fn, p, arg) events[#events + 1] = { play = play, fn = fn } end
function createObserver(ev, play, fn, p) observers[#observers + 1] = { ev = ev, play = play, fn = fn, p = p } end
function createLoot(inv, group, level) loots[#loots + 1] = { inv = inv, group = group, level = level } return 1 end
function registerScreenPlay() end
ScreenPlay = { new = function(_, t) return t end }
customOn = true
function isCustomContentEnabled(f) assert(f == "AmbushHunts"); return customOn end
DAMAGERECEIVED, OBJECTDESTRUCTION = 1, 2

seasonOverrides = {}
function seasonEffect(n, d) if seasonOverrides[n] ~= nil then return seasonOverrides[n] end return d end

dofile(root .. "MMOCoreORB/bin/scripts/custom_scripts/screenplays/ambush_hunts.lua")

local fails = 0
local function check(cond, msg)
	if cond then say("PASS " .. msg) else say("FAIL " .. msg) fails = fails + 1 end
end

local function freshHunt()
	objects, memory, events, observers, spawned, loots = {}, {}, {}, {}, {}, {}
	nextId = 1
	AmbushHunts:start()
	for _ = 1, 6 do
		now = now + 15
		AmbushHunts:maintain()
	end
end

local function quarry(slot) return objects[AmbushHunts:getNumber(slot, "id")] end

math.randomseed(5)

-- 1. posting
freshHunt()
check(quarry(1) and quarry(2) and quarry(3) and quarry(4), "four quarry go up")
check(quarry(1).template == "ambush_quarry_1" and quarry(2).template == "ambush_quarry_1" and quarry(3).template == "ambush_quarry_2" and quarry(4).template == "ambush_quarry_3", "two lesser, one greater, one rare")
check(quarry(4).name:find("Ambush Hunt"), "named as a hunt: " .. quarry(4).name)
local seen, dup, badPlace = {}, false, false
for _ = 1, 40 do
	freshHunt()
	seen = {}
	for slot = 1, 4 do
		local area = AmbushHunts:getText(slot, "label") .. AmbushHunts:getText(slot, "zone")
		if seen[area] then dup = true end
		seen[area] = true
		for _, pl in ipairs(AmbushHunts.places) do
			if pl.label == AmbushHunts:getText(slot, "label") and pl.zone == AmbushHunts:getText(slot, "zone") and pl.minTier > AmbushHunts.slots[slot] then badPlace = true end
		end
	end
end
check(not dup and not badPlace, "no shared areas, tiers respect minimum tier (40 runs)")

-- 2. start only schedules loops
objects, memory, events, spawned = {}, {}, {}, {}
AmbushHunts:start()
check(#events == 2 and #spawned == 0, "start schedules maintain and watch, posts nothing itself")
customOn = false
events = {}
AmbushHunts:start()
check(#events == 0, "switch off: nothing starts")
customOn = true

-- 3. hidden or not
local function at(q, dx, opts) local p = newPlayer("P", q.x + dx, q.y, opts) return p end
freshHunt()
local q = quarry(1)
check(AmbushHunts:isHidden(newPlayer("a", 0, 0, { hidden = true })), "prone, Mask Scent, scout: hidden")
local standing = newPlayer("b", 0, 0, { hidden = true }); standing.posture = UPRIGHT
check(not AmbushHunts:isHidden(standing), "standing: not hidden")
local noScent = newPlayer("c", 0, 0, { hidden = true }); noScent.maskscent = false
check(not AmbushHunts:isHidden(noScent), "no Mask Scent: not hidden")
local notScout = newPlayer("d", 0, 0, { hidden = true, scout = false })
check(not AmbushHunts:isHidden(notScout), "not a scout: not hidden")

-- 4. spooking
freshHunt()
q = quarry(1)
local hiddenHunter = at(q, 10, { hidden = true })
AmbushHunts:watch()
check(quarry(1) == q and not q.gone, "a hidden hunter 10 m away doesn't spook it")
local loud = at(q, 20)
AmbushHunts:watch()
check(q.gone and AmbushHunts:getNumber(1, "id") == 0, "an unhidden player 20 m away spooks it")
check(loud.messages[#loud.messages]:find("bolts"), "players nearby are told")
check(AmbushHunts:getNumber(1, "nextPost") == now + 600, "replaced after ten minutes")
freshHunt()
q = quarry(1)
local far = at(q, 100, { scout = false })
AmbushHunts:watch()
check(not q.gone, "an unhidden player 100 m away doesn't spook it")

-- 5. tracks
freshHunt()
q = quarry(1)
local scout = at(q, 200)
AmbushHunts:watch()
check(scout.messages[1] and scout.messages[1]:find("tracks") and scout.messages[1]:find("west"), "a scout 200 m away is told which way it lies: " .. tostring(scout.messages[1]))
AmbushHunts:watch()
check(#scout.messages == 1, "tracks aren't repeated straight away")
now = now + 11 * 60
AmbushHunts:watch()
check(#scout.messages == 2, "they come again after ten minutes")
local plain = at(q, 200, { scout = false })
AmbushHunts:watch()
check(#plain.messages == 0, "non scouts get no tracks")
check(AmbushHunts:direction(0, 0, 0, 100) == "north" and AmbushHunts:direction(0, 0, 100, 0) == "east" and AmbushHunts:direction(0, 0, -100, -100) == "south-west", "compass directions")

-- 6. the ambush
freshHunt()
q = quarry(2)
local hunter = at(q, 12, { hidden = true })
local before = #loots
AmbushHunts:onStruck(q, hunter, 500)
check(AmbushHunts:getNumber(2, "engaged") == 1, "a hidden first strike engages it")
check(q.damageTaken[1] == 4000, "bonus strike is 4% of its health (" .. tostring(q.damageTaken[1]) .. ")")
check(hunter.messages[#hunter.messages]:find("Ambush"), "hunter is told")
AmbushHunts:onStruck(q, hunter, 500)
check(#q.damageTaken == 1, "no second bonus strike")
q.combat = true
local latecomer = at(q, 5)
AmbushHunts:watch()
check(not q.gone, "an engaged quarry isn't spooked by company")
AmbushHunts:onStruck(q, latecomer, 500)
check(not q.gone and AmbushHunts:getText(2, "ambushers") == tostring(hunter.id), "an unhidden hit while engaged doesn't spook it or earn the bonus")

-- 7. a hit from someone it can see
freshHunt()
q = quarry(2)
local lout = at(q, 3)
AmbushHunts:onStruck(q, lout, 500)
check(q.gone and #q.damageTaken == 0, "an unhidden first hit sends it running, no bonus")
local pet = newObject("mobile", "pet")
freshHunt()
q = quarry(2)
check(AmbushHunts:onStruck(q, pet, 5) == 0 and AmbushHunts:getNumber(2, "engaged") == 0 and not q.gone, "a pet or other mobile hitting it is ignored")

-- 8. the kill pays ambushers
freshHunt()
q = quarry(3)
local a1, a2 = at(q, 10, { hidden = true }), at(q, 12, { hidden = true })
AmbushHunts:onStruck(q, a1, 500)
AmbushHunts:onStruck(q, a2, 500)
local helper = at(q, 8)
AmbushHunts:onStruck(q, helper, 500)
loots = {}
AmbushHunts:onKilled(q, a1)
local got1, got2, gotHelper = 0, 0, 0
for _, l in ipairs(loots) do
	if l.inv == a1.inventory then got1 = got1 + 1 end
	if l.inv == a2.inventory then got2 = got2 + 1 end
	if l.inv == helper.inventory then gotHelper = gotHelper + 1 end
end
check(got1 >= 2 and got2 >= 2 and gotHelper == 0, "both ambushers get bonus loot (" .. got1 .. ", " .. got2 .. "), the helper doesn't")
check(loots[1].group == "tierthree", "tier 2 bonus starts with tierthree")
check(AmbushHunts:getNumber(3, "id") == 0 and AmbushHunts:getNumber(3, "nextPost") == now + 3600, "slot cleared, back in an hour")
check(a1.messages[#a1.messages]:find("paid off"), "ambusher is told")

-- 9. a quarry killed without an ambush pays nothing extra
freshHunt()
q = quarry(1)
loots = {}
AmbushHunts:onKilled(q, nil)
check(#loots == 0 and AmbushHunts:getNumber(1, "id") == 0, "no ambush: no bonus")

-- 10. full inventory stops the loot
freshHunt()
q = quarry(2)
local packed = at(q, 10, { hidden = true })
packed.inventory.full = true
AmbushHunts:onStruck(q, packed, 5)
loots = {}
AmbushHunts:onKilled(q, packed)
check(#loots == 0, "full inventory: nothing created")

-- 11. moving on, vanishing, and unknown objects
freshHunt()
q = quarry(3)
now = now + 3 * 3600 + 10
AmbushHunts:maintain()
AmbushHunts:maintain()
check(q.gone and quarry(3) ~= nil and quarry(3) ~= q, "an untouched quarry moves on and a new one goes up")
freshHunt()
q = quarry(3)
AmbushHunts:onStruck(q, newPlayer("x", q.x + 5, q.y, { hidden = true }), 5)
now = now + 3 * 3600 + 10
AmbushHunts:maintain()
check(not q.gone, "an engaged quarry isn't moved on")
freshHunt()
q = quarry(4)
objects[q.id] = nil
AmbushHunts:maintain()
check(AmbushHunts:getNumber(4, "id") == 0, "a vanished quarry frees its slot")
local stray = newObject("mobile", "stray")
check(AmbushHunts:onStruck(stray, newPlayer("y", 0, 0), 1) == 1 and AmbushHunts:onKilled(stray, nil) == 1 and AmbushHunts:onKilled(nil, nil) == 1, "unknown objects are ignored")

-- 12. no spawn points
objects, memory, events, spawned = {}, {}, {}, {}
spawnFails = true
AmbushHunts:start()
now = now + 100
AmbushHunts:maintain()
check(#spawned == 0 and AmbushHunts:getNumber(1, "nextPost") == now + 60, "no spawn point: nothing posted, retry in a minute")
spawnFails = false

say(fails == 0 and "\nALL PASSED" or ("\n" .. fails .. " FAILED"))
os.exit(fails == 0 and 0 or 1)
