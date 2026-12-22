-- Offline test for custom_scripts/screenplays/dark_jedi_invasions.lua.  lua5.3 tools/lua_tests/dark_jedi_invasions_test.lua
local root = arg[0]:gsub("tools/lua_tests/[^/]*$", "")
if root == "" then root = "./" end
local say = print
print = function() end
function printf() end
local objects, nextId, memory, observers, loots, broadcasts, now, events = {}, 1, {}, {}, {}, {}, 9000000, {}
local function newObject(kind, name) local o = { id = nextId, kind = kind, name = name, dead = false, cash = 0, msgs = {}, dealers = {} } objects[nextId] = o nextId = nextId + 1 return o end
local function newPlayer(name) local p = newObject("player", name) p.inventory = newObject("container", "inv") return p end
function SceneObject(p) return { getObjectID = function() return p.id end, isPlayerCreature = function() return p.kind == "player" end,
	destroyObjectFromWorld = function() p.gone = true objects[p.id] = nil end, getSlottedObject = function() return p.inventory end,
	isContainerFullRecursive = function() return p.full end } end
function CreatureObject(p) return { isDead = function() return p.dead end, getDamageDealerList = function() return p.dealers end,
	addCashCredits = function(_, n) p.cash = p.cash + n end, sendSystemMessage = function(_, m) p.msgs[#p.msgs + 1] = m end, getFirstName = function() return p.name end } end
local spawned, noSpawn, zonesOff = {}, false, {}
function spawnMobile(zone, template) local o = newObject("mobile", template) o.template, o.zone = template, zone spawned[#spawned + 1] = o return o end
function getSpawnPoint(zone, x, y, mn, mx) if noSpawn then return nil end return { x + mn, 0, y + mn } end
function isZoneEnabled(z) return not zonesOff[z] end
function getSceneObject(id) return objects[id] end
function getRandomNumber(a, b) return math.random(a, b) end
function getTimestamp() return now end
function readData(k) return tonumber(memory[k]) or 0 end
function writeData(k, v) memory[k] = v end
function readStringData(k) return memory[k] end
function writeStringData(k, v) memory[k] = v end
function deleteData(k) memory[k] = nil end
function deleteStringData(k) memory[k] = nil end
function createEvent() end
function createObserver(ev, play, fn, p) observers[#observers + 1] = { fn = fn, p = p } end
function createLoot(inv, g, l) loots[#loots + 1] = g end
function broadcastToGalaxy(p, t) assert(p == nil) broadcasts[#broadcasts + 1] = t end
function registerScreenPlay() end
ScreenPlay = { new = function(_, t) return t end }
OBJECTDESTRUCTION = 2
seasonOverrides = {}
function seasonEffect(n, d) if seasonOverrides[n] ~= nil then return seasonOverrides[n] end return d end
local on = true
function isCustomContentEnabled(f) assert(f == "DarkJediInvasions") return on end
dofile(root .. "MMOCoreORB/bin/scripts/custom_scripts/screenplays/dark_jedi_invasions.lua")
local I = DarkJediInvasions
local fails = 0
local function check(c, m) if c then say("PASS " .. m) else say("FAIL " .. m) fails = fails + 1 end end
local function members() local l = {} for id in string.gmatch(I:getText("members"), "[^,]+") do l[#l + 1] = objects[tonumber(id)] end return l end
local function kill(m, dealers) m.dead = true m.dealers = dealers I:memberKilled(m, dealers[1]) end
local function killAll(dealers) for _, m in ipairs(members()) do if not m.dead then kill(m, dealers) end end end
math.randomseed(5)
math.randomseed(5)

-- 1. nothing for 20 minutes, then a warning
I:start()
check(I:getNumber("phase") == 0 and #broadcasts == 0, "start: idle")
now = now + 19 * 60; I:maintain()
check(I:getNumber("phase") == 0, "nothing before the first invasion time")
now = now + 2 * 60; I:maintain()
check(I:getNumber("phase") == 1 and broadcasts[1]:find("WARNING") and broadcasts[1]:find("2 minutes"), "warning two minutes ahead: " .. (broadcasts[1] or ""))
check(#spawned == 0, "no attackers during the warning")

-- 2. the attack starts, wave 1
now = now + 2 * 60 + 1; I:maintain()
check(I:getNumber("phase") == 2 and I:getNumber("wave") == 1 and #members() >= 4, "attack: wave 1 spawned (" .. #members() .. ")")
check(broadcasts[#broadcasts]:find("Wave 1"), "attack announced")
check(#observers == #spawned, "every attacker has a kill observer")

-- 3. a wiped wave brings the next one at once; a living one waits four minutes
local p1, p2 = newPlayer("Ann"), newPlayer("Bo")
killAll({ p1, p2 })
now = now + 10; I:maintain()
check(I:getNumber("wave") == 2, "wave wiped: wave 2 comes immediately")
now = now + 3 * 60; I:maintain()
check(I:getNumber("wave") == 2, "living wave: next one waits")
now = now + 70; I:maintain()
check(I:getNumber("wave") == 3, "after four minutes wave 3 arrives anyway")
check(broadcasts[#broadcasts]:find("leader"), "wave 3 announces the leader")
local tier = I:getNumber("tier")
local leaders = 0
for _, m in ipairs(members()) do if m.template == I.tiers[tier].leader then leaders = leaders + 1 end end
check(leaders >= 1, "wave 3 has its leader")

-- 4. held: pooled rewards by contribution
for _, m in ipairs(members()) do if not m.dead then kill(m, (m.template == I.tiers[tier].leader) and { p1 } or { p1, p2 }) end end
local before = p1.cash
now = now + 10; I:maintain()
check(I:getNumber("phase") == 0 and p1.cash > 0 and p2.cash > 0, "town held: paid " .. p1.cash)
check(p1.cash == I.tiers[tier].credits and p2.cash == I.tiers[tier].credits, "credits match the tier")
check(broadcasts[#broadcasts]:find("has held") and broadcasts[#broadcasts]:find("Ann"), "held announced with names")
check(#loots >= 2, "loot created")
check(I:getNumber("nextStart") >= now + 3 * 3600 and I:getNumber("nextStart") <= now + 6 * 3600, "next invasion in 3 to 6 hours")
local leftover = 0
for k in pairs(memory) do if k:find("member:") then leftover = leftover + 1 end end
check(leftover == 0, "member keys cleaned")

-- 5. low contribution isn't paid
spawned = {}
now = now + 7 * 3600; I:maintain(); now = now + 121; I:maintain()
local lazy = newPlayer("Lazy")
local firstWave = members()
for i, m in ipairs(firstWave) do kill(m, i == 1 and { p1, lazy } or { p1 }) end
for w = 2, 3 do now = now + 5; I:maintain(); for _, m in ipairs(members()) do if not m.dead then kill(m, { p1 }) end end end
now = now + 5; I:maintain()
check(lazy.cash == 0 and p1.cash > I.tiers[tier].credits - 1, "one point is not enough to be paid")

-- 6. fallen: out of time
now = now + 7 * 3600; I:maintain(); now = now + 121; I:maintain()
local army = members()
now = now + 26 * 60; I:maintain()
local allGone = true
for _, m in ipairs(army) do if not m.gone and not m.dead then allGone = false end end
check(I:getNumber("phase") == 0 and allGone and broadcasts[#broadcasts]:find("overrun"), "time runs out: overrun, attackers withdraw")

-- 7. seasons
seasonOverrides = { invasionDelay = 0.5, invasionPay = 1.5 }
now = now + 7 * 3600; I:maintain(); now = now + 121; I:maintain()
tier = I:getNumber("tier")
local pp = newPlayer("Pay")
I:pay(pp, tier, 3)
check(pp.cash == math.floor(I.tiers[tier].credits * 1.5), "invasionPay multiplies the credits")
I:finish(now)
check(I:getNumber("nextStart") <= now + 3 * 3600, "invasionDelay shortens the wait")
seasonOverrides = {}

-- 8. rolls and failures
check(I:rollsFor(3) == 1 and I:rollsFor(10) == 2 and I:rollsFor(20) == 3 and I:rollsFor(99) == 3, "rolls 1, +1 per 10, max 3")
memory = {}; spawned = {}; noSpawn = true
I:start(); now = now + 21 * 60; I:maintain(); now = now + 121; I:maintain()
check(I:getNumber("phase") == 0 and broadcasts[#broadcasts]:find("turned back"), "no ground to spawn on: they turn back")
noSpawn = false
on = false; local n = #broadcasts
I:start()
check(I:getNumber("phase") == 0, "switch off: nothing starts")
zonesOff = {}
for _, t in ipairs(I.towns) do zonesOff[t.zone] = true end
on = true; memory = {}
I:start(); now = now + 21 * 60; I:maintain()
check(I:getNumber("phase") == 0 and I:getNumber("nextStart") == now + I.retrySeconds, "no enabled zones: retry later")

-- 9. every template exists
local missing = {}
local function exists(name)
	for _, dir in ipairs({ "MMOCoreORB/bin/scripts/mobile", "MMOCoreORB/bin/scripts/custom_scripts/mobile" }) do
		local h = io.popen('grep -rl "addCreatureTemplate(' .. name .. ', \\"' .. name .. '\\")" ' .. root .. dir .. ' 2>/dev/null | head -1')
		local out = h:read("*l") h:close()
		if out and out ~= "" then return true end
	end
	return false
end
local seen = {}
for _, def in ipairs(I.tiers) do
	local names = { def.leader }
	for _, wave in ipairs(def.waves) do for _, e in ipairs(wave) do names[#names + 1] = e[1] end end
	for _, n in ipairs(names) do if not seen[n] then seen[n] = true if not exists(n) then missing[#missing + 1] = n end end end
end
check(#missing == 0, "every attacker template exists" .. (#missing > 0 and (": " .. table.concat(missing, ",")) or ""))

say(fails == 0 and "\nALL PASSED" or ("\n" .. fails .. " FAILED"))
os.exit(fails == 0 and 0 or 1)
