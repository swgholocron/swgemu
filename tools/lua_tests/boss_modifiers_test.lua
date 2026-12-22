-- Offline test for custom_scripts/screenplays/boss_modifiers.lua with a fake engine.
--   lua5.3 tools/lua_tests/boss_modifiers_test.lua
-- It fakes just the engine calls the module uses (objects, shared memory, events, observers, spawning).

local root = arg[0]:gsub("tools/lua_tests/[^/]*$", "")
if root == "" then root = "./" end

----------------------------------------------------------------------------------- fake engine
HEALTH = 0
DAMAGERECEIVED = 97
local objects, nextId, memory, events, observers, chat, spawned, now = {}, 1, {}, {}, {}, {}, {}, 1000

os.time = function() return now end

local function newObject(kind, name, maxHam)
	local o = { id = nextId, kind = kind, name = name, ham = maxHam, max = maxHam, dead = false, inc = false, combat = false,
		x = 0, y = 0, z = 0, damageTaken = {}, flytext = 0, zone = "tatooine" }
	objects[nextId] = o
	nextId = nextId + 1
	return o
end

local function A(o) return o end -- a "pointer" is just the table

function SceneObject(p)
	return {
		getObjectID = function() return p.id end,
		isCreatureObject = function() return true end,
		isPlayerCreature = function() return p.kind == "player" end,
		getDisplayedName = function() return p.name end,
		setCustomObjectName = function(_, n) p.name = n end,
		getWorldPositionX = function() return p.x end,
		getWorldPositionY = function() return p.y end,
		getWorldPositionZ = function() return p.z end,
		getZoneName = function() return p.zone end,
		showFlyText = function() p.flytext = p.flytext + 1 end,
		destroyObjectFromWorld = function() p.gone = true end,
		getPlayersInRange = function(_, range)
			local t = {}
			for _, o in pairs(objects) do
				if o.kind == "player" and math.abs(o.x - p.x) <= range then t[#t + 1] = o end
			end
			return t
		end,
	}
end

function CreatureObject(p)
	return {
		isDead = function() return p.dead end,
		isIncapacitated = function() return p.inc end,
		isInCombat = function() return p.combat end,
		getHAM = function(_, pool) return p.ham end,
		getMaxHAM = function(_, pool) return p.max end,
		healDamage = function(_, amount, pool) p.ham = math.min(p.max, p.ham + amount) end,
		inflictDamage = function(_, attacker, pool, dmg, destroy)
			assert(destroy == 0, "module must never use lethal damage")
			p.ham = p.ham - dmg
			p.damageTaken[#p.damageTaken + 1] = dmg
		end,
		engageCombat = function(_, enemy) p.engaged = enemy end,
	}
end

function spawnMobile(zone, template, respawn, x, z, y, heading, cell)
	local o = newObject("mobile", template, 1000)
	o.template, o.x, o.y, o.z = template, x, y, z
	spawned[#spawned + 1] = o
	return o
end

-- same wrappers as screenplays/screenplay.lua
function writeData(k, d) writeSharedMemory(string.format(k), d) end
function readData(k) return readSharedMemory(string.format(k)) end
function writeStringData(k, d) writeStringSharedMemory(string.format(k), string.format(d)) end
function readStringData(k) return readStringSharedMemory(string.format(k)) end
function getSceneObject(id) return objects[id] end
function getRandomNumber(a, b) return math.random(a, b) end
function writeSharedMemory(k, v) memory[k] = v end
function readSharedMemory(k) return memory[k] or 0 end
function writeStringSharedMemory(k, v) memory[k] = v end
function readStringSharedMemory(k) return memory[k] or "" end
function createEvent(ms, play, fn, p, arg) events[#events + 1] = { play = play, fn = fn, p = p } end
function createObserver(ev, play, fn, p) observers[#observers + 1] = { ev = ev, play = play, fn = fn, p = p } end
function spatialChat(p, text) chat[#chat + 1] = text end
customOn = true
function isCustomContentEnabled(f) assert(f == "BossModifiers"); return customOn end
function registerScreenPlay() end
ScreenPlay = { new = function(_, t) return t end }
local say = print
print = function() end -- silence the module's log lines
function printf(...) io.write(string.format(...)) end

seasonOverrides = {}
function seasonEffect(n, d) if seasonOverrides[n] ~= nil then return seasonOverrides[n] end return d end

dofile(root .. "MMOCoreORB/bin/scripts/custom_scripts/screenplays/boss_modifiers.lua")

local function runEvents()
	local due = events
	events = {}
	for _, e in ipairs(due) do _G[e.play][e.fn](_G[e.play], e.p, "") end
end

local fails = 0
local function check(cond, msg)
	if cond then say("PASS " .. msg) else say("FAIL " .. msg) fails = fails + 1 end
end

local function newBoss() return newObject("mobile", "Draco", 1000000) end
local function newPlayer(x) local p = newObject("player", "Tester", 10000); p.x = x or 0; return p end

----------------------------------------------------------------------------------- tests
-- 1. roll
math.randomseed(7)
local counts = { 0, 0, 0 }
local seen = {}
for i = 1, 500 do
	local b = newBoss()
	local names = BossModifiers:apply(b)
	counts[#names] = counts[#names] + 1
	for _, n in ipairs(names) do seen[n] = true end
	local dup = #names == 2 and names[1] == names[2]
	if dup then fails = fails + 1 say("FAIL duplicate modifier rolled") end
end
check(counts[1] > 0 and counts[2] > 0 and counts[3] == 0, "rolls 1 or 2 modifiers, never more (" .. counts[1] .. "/" .. counts[2] .. ")")
check(counts[2] / 500 > 0.25 and counts[2] / 500 < 0.45, "about 35% roll a second modifier")
local all = true
for _, m in ipairs(BossModifiers.mods) do all = all and seen[m.name] end
check(all, "every modifier gets rolled")

-- 2. name tag
local b = newBoss()
BossModifiers:apply(b, { "reflect", "regen" })
check(b.name:find("Draco") and b.name:find("Reflective") and b.name:find("Regenerating"), "name shows modifiers: " .. b.name)
check(not BossModifiers:has(b, "scorch"), "forced list doesn't enable others")

-- 2b. config switch
customOn = false
local off = newBoss()
check(BossModifiers:apply(off, { "reflect" }) == nil and off.name == "Draco", "config switch off: no modifiers, name untouched")
customOn = true

-- 3. a broken engine call must not stop the spawn
local bad = newBoss()
local oldDisplay = SceneObject
SceneObject = function() error("boom") end
local r = BossModifiers:apply(bad)
SceneObject = oldDisplay
check(r == nil, "apply swallows script errors")
check(BossModifiers:apply(nil) == nil, "apply(nil) is safe")

-- 4. reflect
local boss, p = newBoss(), newPlayer()
BossModifiers:apply(boss, { "reflect" })
BossModifiers:onDamaged(boss, p, 10000)
check(p.damageTaken[1] == 800, "reflect returns 8% of the hit (" .. tostring(p.damageTaken[1]) .. ")")
BossModifiers:onDamaged(boss, p, 1000000)
check(p.damageTaken[2] == 4000, "reflect is capped per hit (" .. tostring(p.damageTaken[2]) .. ")")
BossModifiers:onDamaged(boss, p, nil)
check(#p.damageTaken == 2, "no reflect when the damage amount is unknown")
p.inc = true
BossModifiers:onDamaged(boss, p, 10000)
check(#p.damageTaken == 2, "no reflect onto an incapacitated player")
local pet = newObject("mobile", "pet", 100)
check(BossModifiers:onDamaged(boss, pet, 10000) == 0 and #pet.damageTaken == 0, "no reflect onto non players")

-- 5. summon waves
boss, p = newBoss(), newPlayer()
spawned = {}
BossModifiers:apply(boss, { "summon" })
boss.ham = boss.max * 0.80; BossModifiers:onDamaged(boss, p, 1)
check(#spawned == 0, "no adds above 75%")
boss.ham = boss.max * 0.74; BossModifiers:onDamaged(boss, p, 1)
check(#spawned == 2, "wave at 75%")
BossModifiers:onDamaged(boss, p, 1)
check(#spawned == 2, "a wave only fires once")
boss.ham = boss.max * 0.20; BossModifiers:onDamaged(boss, p, 1)
check(#spawned == 6, "50% and 25% waves both fire when damage jumps past them (" .. #spawned .. ")")
check(spawned[1].engaged == p, "adds engage the attacker")
-- boss dies: adds despawn after the tick notices
boss.dead = true
events = {}
BossModifiers:tick(boss)
runEvents()
local gone = 0
for _, a in ipairs(spawned) do if a.gone then gone = gone + 1 end end
check(gone == 6, "adds are removed after the boss dies")

-- 6. regenerate (only in combat)
boss = newBoss(); boss.ham = 500000
BossModifiers:apply(boss, { "regen" })
BossModifiers:tick(boss)
check(boss.ham == 500000, "no regen out of combat")
boss.combat = true
BossModifiers:tick(boss)
check(boss.ham == 510000, "regen heals 1% per tick in combat (" .. boss.ham .. ")")
boss.ham = boss.max
BossModifiers:tick(boss)
check(boss.ham == boss.max, "regen never overheals")

-- 7. scorch
boss = newBoss(); boss.combat = true
local near, far = newPlayer(5), newPlayer(40)
BossModifiers:apply(boss, { "scorch" })
BossModifiers:tick(boss)
check(near.damageTaken[1] == 250 and #far.damageTaken == 0, "scorch burns players within range only")
near.dead = true
BossModifiers:tick(boss)
check(#near.damageTaken == 1, "scorch skips dead players")

-- 8. enrage
boss = newBoss(); boss.combat = true
local victim, bystander = newPlayer(10), newPlayer(100)
BossModifiers:apply(boss, { "enrage" })
BossModifiers:onDamaged(boss, victim, 1)
now = now + 100
BossModifiers:tick(boss)
check(#victim.damageTaken == 0, "no enrage before the timer")
now = now + 100
BossModifiers:tick(boss)
check(victim.damageTaken[1] == 300 and #bystander.damageTaken == 0, "enrage hits players in range after the timer")
for i = 1, 20 do BossModifiers:tick(boss) end
check(victim.damageTaken[#victim.damageTaken] == 1200, "enrage ramps up to the cap")
boss.combat = false
BossModifiers:tick(boss)
boss.combat = true
local before = #victim.damageTaken
BossModifiers:tick(boss)
check(#victim.damageTaken == before, "enrage clock resets when the fight ends")

-- 9. tick keeps itself scheduled while alive and stops when dead
boss = newBoss()
BossModifiers:apply(boss, { "regen" })
events = {}
BossModifiers:tick(boss)
check(#events == 1 and events[1].fn == "tick", "tick reschedules itself")
boss.dead = true
events = {}
BossModifiers:tick(boss)
check(#events == 1 and events[1].fn == "despawnAdds", "tick stops after death and schedules cleanup")

say(fails == 0 and "\nALL PASSED" or ("\n" .. fails .. " FAILED"))
os.exit(fails == 0 and 0 or 1)
