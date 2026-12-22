-- Offline test for custom_scripts/screenplays/echoes_world.lua.  lua5.3 tools/lua_tests/echoes_world_test.lua
local root = arg[0]:gsub("tools/lua_tests/[^/]*$", "")
if root == "" then root = "./" end
local say = print
print = function() end
function printf() end

local objects, nextId, quest, shared, broadcasts, observers, spawnedObjs, loots, now = {}, 1, {}, {}, {}, {}, {}, {}, 8000000
local function obj(kind, name) local o = { id = nextId, kind = kind, name = name, x = 0, y = 0, cash = 0, msgs = {}, bits = {}, wounds = {}, ham = {}, flags = {} } objects[nextId] = o nextId = nextId + 1 return o end
local function player(name, bits, x, y)
	local p = obj("player", name); p.x, p.y = x or 0, y or 0; p.inventory = obj("container", "inv")
	p.bits = { [1] = true } -- STARTED
	for _, b in ipairs(bits or {}) do p.bits[b] = true end
	p.ham = { [0] = 100, [3] = 100, [6] = 100 }
	return p
end
function SceneObject(p) return {
	getObjectID = function() return p.id end, isPlayerCreature = function() return p.kind == "player" end,
	setCustomObjectName = function(_, n) p.custom = n end, getSlottedObject = function() return p.inventory end,
	isContainerFullRecursive = function() return false end,
	getPlayersInRange = function(_, r) local t = {} for _, o in pairs(objects) do if o.kind == "player" and math.sqrt((o.x - p.x) ^ 2 + (o.y - p.y) ^ 2) <= r then t[#t + 1] = o end end return t end,
} end
function CreatureObject(p) return {
	hasScreenPlayState = function(_, bit) return p.bits[bit] == true end,
	sendSystemMessage = function(_, m) p.msgs[#p.msgs + 1] = m end, getFirstName = function() return p.name end,
	addCashCredits = function(_, n) p.cash = p.cash + n end, playEffect = function() end, isInCombat = function() return p.combat end,
	getMaxHAM = function() return 1000 end, getHAM = function(_, pool) return p.ham[pool] or 1000 end,
	healDamage = function(_, amt, pool) p.healed = (p.healed or 0) + amt; p.ham[pool] = (p.ham[pool] or 0) + amt end,
	setWounds = function(_, pool, n) p.wounds[pool] = n end, setShockWounds = function(_, n) p.shock = n end,
	setOptionsBitmask = function() end, getPvpStatusBitmask = function() return 0 end, clearOptionBit = function() end,
} end
function AiAgent(p) return { addObjectFlag = function() end } end
function getQuestStatus(k) return quest[k] or "" end
function setQuestStatus(k, v) quest[k] = v end
function removeQuestStatus(k) quest[k] = nil end
function getTimestamp() return now end
function getRandomNumber(a, b) return math.random(a, b) end
function readData(k) return tonumber(shared[k]) or 0 end
function writeData(k, v) shared[k] = v end
function readStringData(k) return shared[k] end
function writeStringData(k, v) shared[k] = v end
local sp = {}
function readScreenPlayData(p, play, k) return (p.sp or {})[k] or "" end
function writeScreenPlayData(p, play, k, v) p.sp = p.sp or {}; p.sp[k] = v end
function isZoneEnabled() return true end
function getSpawnPoint(zone, x, y, mn, mx) return { x + mn, 0, y + mn } end
local spawned = {}
function spawnMobile(zone, template, r, x, z, y, h) local o = obj("mobile", template); o.template, o.zone = template, zone; spawned[#spawned + 1] = o return o end
function spawnSceneObject(zone, tpl, x, z, y) spawnedObjs[#spawnedObjs + 1] = tpl return obj("static", tpl) end
local events = {}
function createEvent(ms, play, fn, p) events[#events + 1] = { fn = fn, p = p } end
local function runEvents() local e = events events = {} for _, ev in ipairs(e) do EchoesWorld[ev.fn](EchoesWorld, ev.p, "") end end
function createObserver(ev, play, fn, p) observers[#observers + 1] = { fn = fn, p = p } end
function createLoot(inv, g, l) loots[#loots + 1] = g end
function broadcastToGalaxy(p, t) assert(p == nil); broadcasts[#broadcasts + 1] = t end
function registerScreenPlay() end
ScreenPlay = { new = function(_, t) return t end }
OBJECTRADIALUSED, AI_STATIC, AIENABLED = 1, 2, 3
local customOn, echoesOn = true, true
function isCustomContentEnabled(f) assert(f == "EchoesWorldChanges") return customOn end
-- the sui list box fake records what it was given
local lastSui
SuiListBox = { new = function(play, fn) local s = { rows = {}, play = play, fn = fn } s.setProperty = function() end s.setTitle = function(t) s.title = t end s.setPrompt = function(t) s.prompt = t end s.add = function(t) s.rows[#s.rows + 1] = t end s.sendTo = function(p) lastSui = s s.to = p end return s end }

-- the Echoes screenplay it hooks into
Echoes = { STARTED = 1, foundEffect = "x", stateName = "EchoesProgress",
	campfirePieces = { { "campfire", 0, 0, 0 }, { "spit", 1, 1, 0 } } }
EchoesConfig = { archivist = { planet = "dantooine", x = 4195, y = 5286, heading = 0 }, shards = {
	{ key = "memory", bit = 2, planet = "yavin4", x = -6464, y = 7355 }, { key = "shadow", bit = 4, planet = "yavin4", x = 5000, y = 5537 },
	{ key = "sands", bit = 8, planet = "tatooine", x = -6173, y = 5887 }, { key = "witch", bit = 16, planet = "dathomir", x = 5684, y = 1918 },
	{ key = "pod", bit = 32, planet = "lok", x = 6057, y = 5149 } } }
function Echoes:isEnabled() return echoesOn end
function Echoes:hasState(p, bit) return p.bits[bit] == true end
function Echoes:grantShard(p, shard, share) if not p.bits[shard.bit] then p.bits[shard.bit] = true end end
function Echoes:spawnStaticNpc(loc, template) return spawnMobile(loc.planet, template, 0, loc.x, 0, loc.y, loc.heading) end

dofile(root .. "MMOCoreORB/bin/scripts/custom_scripts/screenplays/echoes_world.lua")

local fails = 0
local function check(c, m) if c then say("PASS " .. m) else say("FAIL " .. m) fails = fails + 1 end end
local function count(t) local n = 0 for _, o in ipairs(spawned) do if o.template == t then n = n + 1 end end return n end
local memory = EchoesConfig.shards[1]

-- 1. a fresh world: no keepers, a Warden at the Archivist
EchoesWorld:start()
check(count("echoes_world_keeper") == 0 and count("echoes_world_convergence") == 1, "fresh start: Warden only")
check(spawned[1].zone == "dantooine", "Warden is on Dantooine")

-- 2. first finder brings a keeper
local a = player("Ana")
Echoes:grantShard(a, memory)
check(EchoesWorld:finders("memory") == 1 and count("echoes_world_keeper") == 1, "first finder: a Keeper arrives")
check(#broadcasts == 1 and broadcasts[1]:find("tend"), "and the galaxy is told: " .. (broadcasts[1] or ""))
check(spawned[#spawned].custom == "Keeper of the Memory Echo", "Keeper is named for the echo")

-- 3. the same player again counts once; others count
Echoes:grantShard(a, memory)
check(EchoesWorld:finders("memory") == 1, "re-granting doesn't double count")
for i = 2, 4 do Echoes:grantShard(player("P" .. i), memory) end
check(EchoesWorld:finders("memory") == 4 and #spawnedObjs == 0, "4 finders: still no camp")
Echoes:grantShard(player("P5"), memory)
check(#spawnedObjs == 2 and count("echoes_world_pilgrim") == 1 and broadcasts[#broadcasts]:find("camp fire"), "5 finders: camp fire and a Pilgrim")
for i = 6, 15 do Echoes:grantShard(player("P" .. i), memory) end
check(count("echoes_world_pilgrim") == 2 and broadcasts[#broadcasts]:find("shrine"), "15 finders: second Pilgrim, shrine")
Echoes:grantShard(player("P16"), memory)
check(count("echoes_world_pilgrim") == 2 and count("echoes_world_keeper") == 1, "nothing is made twice")

-- 4. restart rebuilds the site from the saved count
local keepersBefore = count("echoes_world_keeper")
shared = {}
EchoesWorld:start()
check(count("echoes_world_keeper") == keepersBefore + 1 and count("echoes_world_pilgrim") == 4, "restart: site rebuilt at its stage (saved counts)")

-- 5. keeper menu
local keeper
for _, o in ipairs(observers) do if o.fn == "keeperUsed" then keeper = o.p end end
local who = player("Rest", { 2 })
EchoesWorld:keeperUsed(keeper, who)
check(lastSui and lastSui.title == "Keeper of the Memory Echo" and #lastSui.rows == 2 and lastSui.prompt:find("have found this echo"), "keeper menu opens: " .. lastSui.prompt:sub(1, 60))
EchoesWorld:keeperChosen(who, nil, 0, "0")
check((who.healed or 0) > 0 and who.wounds[0] == 0 and who.wounds[8] == 0 and who.shock == 0, "rest heals and clears wounds")
who.healed = 0
EchoesWorld:keeperChosen(who, nil, 0, "0")
check(who.healed == 0 and who.msgs[#who.msgs]:find("minutes"), "rest has a 30 minute cooldown")
now = now + 31 * 60
who.ham = { [0] = 100, [3] = 100, [6] = 100 }
EchoesWorld:keeperChosen(who, nil, 0, "0")
check((who.healed or 0) > 0, "rest works again after the cooldown")
who.combat = true; now = now + 31 * 60; who.healed = 0; who.ham = { [0] = 100, [3] = 100, [6] = 100 }
EchoesWorld:keeperChosen(who, nil, 0, "0")
check(who.healed == 0, "no resting in combat")
EchoesWorld:keeperChosen(who, nil, 0, "1")
check(who.msgs[#who.msgs - 1]:find("Keeper:") and who.msgs[#who.msgs]:find("Keeper:"), "story told to a carrier of the echo")
local stranger = player("Stranger", {})
writeStringData(stranger.id .. ":echoesWorldSite", "memory")
EchoesWorld:keeperChosen(stranger, nil, 0, "1")
check(stranger.msgs[#stranger.msgs]:find("only tells"), "story refused to someone without the echo")
EchoesWorld:keeperChosen(who, nil, 1, "0")

-- 6. Convergence
local function gather(echoSets, x)
	local list = {}
	for i, bits in ipairs(echoSets) do list[i] = player("S" .. i, bits, x or 100, 100) end
	return list
end
local warden
for _, o in ipairs(observers) do if o.fn == "wardenUsed" then warden = o.p end end
local g = gather({ { 2 }, { 4 }, { 8 } })
EchoesWorld:join(g[1]); EchoesWorld:join(g[2])
runEvents()
check(g[2].msgs[#g[2].msgs]:find("Only 2 of 3"), "two seekers: not enough, the echoes fall quiet")
EchoesWorld:join(g[1]); EchoesWorld:join(g[2]); EchoesWorld:join(g[3])
check(g[1].cash == 0, "nothing is sung until the gathering time is up")
runEvents()
check(g[1].cash == 150000 and g[3].cash == 150000 and #loots == 3 and broadcasts[#broadcasts]:find("Convergence"), "three different echoes: Convergence sings, all rewarded")
check(EchoesWorld:getNumber("converged") == 1, "convergence is counted")
EchoesWorld:join(g[1])
check(g[1].msgs[#g[1].msgs]:find("recently"), "once a week")

-- same echo ×3 can't
local same = gather({ { 2 }, { 2 }, { 2 } }, 1000)
for _, p in ipairs(same) do EchoesWorld:join(p) end
runEvents()
check(same[1].cash == 0 and same[3].msgs[#same[3].msgs]:find("too alike"), "three seekers with the same echo: no")
-- overlapping but solvable: A{2} B{2,4} C{4,8}
local mix = gather({ { 2 }, { 2, 4 }, { 4, 8 } }, 2000)
for _, p in ipairs(mix) do EchoesWorld:join(p) end
runEvents()
check(mix[1].cash == 150000 and mix[2].cash == 150000 and mix[3].cash == 150000, "overlapping echoes are matched to different ones")
-- an odd one out is left behind: three distinct plus a duplicate
local odd = gather({ { 2 }, { 4 }, { 8 }, { 2 } }, 3000)
for _, p in ipairs(odd) do EchoesWorld:join(p) end
runEvents()
check(odd[1].cash + odd[4].cash == 150000 and odd[2].cash == 150000 and odd[3].cash == 150000, "a duplicate echo is left out, the rest sing")
-- too far apart / too slow
local far = { player("F1", { 2 }, 5000, 5000), player("F2", { 4 }, 5000, 5000), player("F3", { 8 }, 5000, 5000) }
EchoesWorld:join(far[1]); now = now + 200; EchoesWorld:join(far[2]); EchoesWorld:join(far[3]); runEvents()
check(far[1].cash == 0, "a seeker who waited over two minutes has timed out")
-- five seekers: two rolls
loots = {}
local five = gather({ { 2 }, { 4 }, { 8 }, { 16 }, { 32 } }, 4000)
for _, p in ipairs(five) do EchoesWorld:join(p) end
runEvents()
check(#loots == 10, "five seekers: two bonus rolls each (" .. #loots .. ")")
-- no echo at all
local none = player("None", {}, 100, 100)
none.bits = {}
EchoesWorld:join(none)
check(none.msgs[#none.msgs]:find("no echo"), "no echo, no Convergence")

-- 7. switches
customOn = false
local before = #spawned
shared = {}
EchoesWorld:start()
Echoes:grantShard(player("Late"), EchoesConfig.shards[2])
check(#spawned == before and EchoesWorld:finders("shadow") == 0, "switch off: nothing spawns, nothing counted")
customOn = true; echoesOn = false
EchoesWorld:start()
check(#spawned == before, "Echoes unlock off: nothing spawns")

say(fails == 0 and "\nALL PASSED" or ("\n" .. fails .. " FAILED"))
os.exit(fails == 0 and 0 or 1)
