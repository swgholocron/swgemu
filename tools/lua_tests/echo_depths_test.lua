-- Offline test for custom_scripts/screenplays/echo_depths.lua.  lua5.3 tools/lua_tests/echo_depths_test.lua
local root = arg[0]:gsub("tools/lua_tests/[^/]*$", "")
if root == "" then root = "./" end
local say = print
print = function() end
function printf() end
local objects, nextId, memory, observers, broadcasts, loots, events, now = {}, 1, {}, {}, {}, {}, {}, 6000000
local function obj(kind) local o = { id = nextId, kind = kind, msgs = {}, cash = 0, sp = {}, zone = "dungeon2", x = 0, y = 0, inventory = nil } objects[nextId] = o nextId = nextId + 1 return o end
local function player(name, cash)
	local p = obj("player") p.name = name p.cash = cash or 1000000 p.inventory = obj("container") p.zone = "dungeon2" p.hereX = 0 return p
end
function SceneObject(p) return { getWorldPositionX = function() return p.wx or 0 end, getWorldPositionY = function() return p.wy or 0 end, getObjectID = function() return p.id end, isPlayerCreature = function() return p.kind == "player" end,
	getSlottedObject = function() return p.inventory end, isContainerFullRecursive = function() return p.full end,
	destroyObjectFromWorld = function() p.gone = true objects[p.id] = nil end, isInRangeWithObject = function(_, o, r) return math.abs(p.hereX - o.hereX) <= r end,
	switchZone = function(_, zone, x, z, y, cell) p.zone, p.x, p.y, p.cell = zone, x, y, cell end } end
function CreatureObject(p) return {
	isDead = function() return p.dead end, isIncapacitated = function() return p.incap end, isInCombat = function() return p.combat end,
	isGrouped = function() return p.group ~= nil end, getGroupSize = function() return #p.group end, getGroupMember = function(_, i) return p.group[i + 1] end,
	getFirstName = function() return p.name end, getCashCredits = function() return p.cash end, subtractCashCredits = function(_, n) p.cash = p.cash - n end,
	addCashCredits = function(_, n) p.cash = p.cash + n end, sendSystemMessage = function(_, m) p.msgs[#p.msgs + 1] = m end,
	setOptionsBitmask = function() end, getPvpStatusBitmask = function() return 0 end, clearOptionBit = function() end } end
function AiAgent() return { addObjectFlag = function() end } end
function BuildingObject() return { getCell = function() return obj("cell") end } end
local noSpawnPoint, zonesOff = false, {}
local spawned = {}
function spawnMobile(zone, template, r, x, z, y, h, cell) local o = obj("mobile") o.template, o.zone = template, zone spawned[#spawned + 1] = o return o end
function getSpawnPoint(zone, x, y, mn, mx) if noSpawnPoint then return nil end return { x + mn, 0, y + mn } end
function isZoneEnabled(z) return not zonesOff[z] end
function getSceneObject(id) return objects[id] end
function getRandomNumber(a, b) return math.random(a, b) end
function getTimestamp() return now end
function readData(k) return tonumber(memory[k]) or 0 end
function writeData(k, v) memory[k] = v end
function deleteData(k) memory[k] = nil end
function readStringData(k) return memory[k] end
function writeStringData(k, v) memory[k] = v end
function readScreenPlayData(p, play, k) return p.sp[k] end
function writeScreenPlayData(p, play, k, v) p.sp[k] = v end
function createEvent(ms, play, fn) events[#events + 1] = fn end
function createObserver(ev, play, fn, p) observers[#observers + 1] = { fn = fn, p = p } end
function createLoot(inv, g, l) loots[#loots + 1] = g end
function registerScreenPlay() end
ScreenPlay = { new = function(_, t) return t end }
OBJECTRADIALUSED, AI_STATIC, AIENABLED = 1, 2, 3
local on = true
function isCustomContentEnabled(f) assert(f == "EchoDepths") return on end
local lastSui
SuiListBox = { new = function(play, fn) local s = { rows = {}, fn = fn } s.setTitle = function(t) s.title = t end s.setPrompt = function(t) s.prompt = t end s.add = function(t) s.rows[#s.rows + 1] = t end s.sendTo = function(p) lastSui = s s.to = p end return s end }
HydianCrossroads = { stationId = 99, planet = "dungeon2" }
objects[99] = obj("station"); nextId = 100
local bossApplied = {}
BossModifiers = { apply = function(_, pBoss, keys) bossApplied[#bossApplied + 1] = { boss = pBoss, keys = keys } end }
dofile(root .. "MMOCoreORB/bin/scripts/custom_scripts/screenplays/echo_depths.lua")
local D = EchoDepths
local fails = 0
local function check(c, m) if c then say("PASS " .. m) else say("FAIL " .. m) fails = fails + 1 end end
local function mobsOf(slot) local l = {} for id in string.gmatch(D:getText(slot, "mobs"), "[^,]+") do l[#l + 1] = objects[tonumber(id)] end return l end
local function killAll(slot) for _, m in ipairs(mobsOf(slot)) do m.dead = true end end
local function tick() now = now + 5; D:maintain() end
-- kills everything, including a sprung ambush, until the floor is cleared or the run ends
local function clearFloor(slot)
	for _ = 1, 3 do
		killAll(slot)
		if D:getNumber(slot, "ambushAt") > 0 then D:setNumber(slot, "ambushAt", now - 1) end
		tick()
		if D:getNumber(slot, "phase") ~= 1 or D:getNumber(slot, "active") == 0 then return end
	end
end
math.randomseed(11)

D:start()
check(#observers == 1 and observers[1].fn == "wardenUsed" and readData("EchoDepths:exitCell") ~= 0, "warden spawned, exit cell stored in shared memory")

-- menu
local a = player("Ana")
D:wardenUsed(nil, a)
check(lastSui.rows[1]:find("Descend") and lastSui.rows[2]:find("Claim") and lastSui.prompt:find("0 of 6"), "warden menu")

-- party rules
local b, c = player("Bo"), player("Cy", 5)
a.group, b.group, c.group = { a, b, c }, { a, b, c }, { a, b, c }
D:begin(a)
check(a.cash == 1000000 and a.msgs[#a.msgs]:find("doesn't have"), "a member without the cash stops the run, nobody pays")
c.cash = 200000
b.combat = true
D:begin(a)
check(a.cash == 1000000 and a.msgs[#a.msgs]:find("can't go down"), "a member in combat stops the run")
b.combat = false
c.hereX = 100
D:begin(a)
check(a.cash == 900000 and b.cash == 900000 and c.cash == 200000, "a groupmate out of range is left behind, others pay 100000")
local slot = D:slotOf(a)
check(slot == 1 and D:getNumber(slot, "active") == 1 and D:slotOf(c) == 0, "run in slot 1, Cy not in it")
check(a.zone ~= "dungeon2" and b.zone == a.zone and a.x == b.x, "party teleported to floor 1")
check(#mobsOf(slot) >= 5 and D:getNumber(slot, "floor") == 1, "floor 1 populated (" .. #mobsOf(slot) .. ")")
D:begin(a)
check(a.msgs[#a.msgs]:find("already"), "can't start a second run")

-- floor 1 -> decision
local mobs1 = #mobsOf(slot)
tick()
check(D:getNumber(slot, "phase") == 1, "fighting while enemies live")
do
	local m = mobsOf(slot)[1]
	m.wx, m.wy = 0, 60
	for _, o in ipairs(mobsOf(slot)) do if o ~= m then o.wx, o.wy = 500, 500 end end
	a.wx, a.wy = 0, 0
	D:setNumber(slot, "nextNag", 0)
	D:setNumber(slot, "ambushAt", 0)
	tick()
	check(a.msgs[#a.msgs]:find("left on this floor") and a.msgs[#a.msgs]:find("60 m to the north"), "status shows enemies left and the nearest direction: " .. a.msgs[#a.msgs])
end
clearFloor(slot)
check(D:getNumber(slot, "phase") == 2 and D:getNumber(slot, "cleared") == 1 and lastSui.to == a and lastSui.rows[1]:find("floor 2"), "floor cleared: leader gets the choice")
check(a.sp["best:" .. D:weekId()] == "1" and b.sp["best:" .. D:weekId()] == "1", "weekly depth recorded")
check(a.msgs[#a.msgs]:find("40000"), "banked rewards shown")

-- a non-leader can't decide; leader descends
D:decide(b, nil, 0, "0")
check(D:getNumber(slot, "phase") == 2, "non-leader choice ignored")
D:decide(a, nil, 0, "0")
check(D:getNumber(slot, "floor") == 2 and D:getNumber(slot, "phase") == 1 and #mobsOf(slot) >= 6, "descend: floor 2")

-- floor 2, 3 (mid boss)
clearFloor(slot); D:decide(a, nil, 0, "0")
check(D:getNumber(slot, "floor") == 3, "floor 3")
local bosses = 0
for _, m in ipairs(mobsOf(slot)) do for _, th in ipairs(D.themes) do if m.template == th.mid then bosses = bosses + 1 end end end
check(bosses >= 1 and #bossApplied == 1 and bossApplied[1].keys == nil, "mid-boss with a random Boss Modifier")

-- leave after floor 3: pay floors 1..3
clearFloor(slot)
local before = a.cash
local lootBefore = #loots
D:decide(a, nil, 0, "1")
local credits = 40000 + 60000 + 120000
check(D:getNumber(slot, "active") == 0 and a.cash - before >= credits and b.cash >= 900000 + credits, "leaving pays the banked credits (" .. (a.cash - before) .. ")")
check(#loots - lootBefore >= 2 * (1 + 1 + 2) - 0, "and the bonus rolls (" .. (#loots - lootBefore) .. ")")
check(a.zone == "dungeon2" and a.cell ~= 0 and a.cell == readData("EchoDepths:exitCell"), "back at the Hydian hangar, in its cell")
check(D:slotOf(a) == 0 and D:slotOf(b) == 0, "run cleaned up")
check(a.sp["best:" .. D:weekId()] == "3", "weekly best is 3")

-- weekly rewards
D:wardenChosen(a, nil, 0, "1")
local cb = a.cash
check(a.msgs[#a.msgs]:find("Weekly reward for reaching floor 3"), "floor 3 weekly reward")
D:wardenChosen(a, nil, 0, "1")
check(a.msgs[#a.msgs]:find("Nothing to claim") and a.cash == cb, "claimed once")
now = now + 8 * 24 * 3600
check(D:bestDepth(a) == 0, "a new week starts at zero")
now = now - 8 * 24 * 3600

-- full clear
local d, e = player("Di"), player("Ed")
d.group, e.group = { d, e }, { d, e }
D:begin(d)
local s2 = D:slotOf(d)
for floor = 1, 6 do
	check(D:getNumber(s2, "floor") == floor, "reached floor " .. floor)
	clearFloor(s2)
	if floor < 6 then D:decide(d, nil, 0, "0") end
end
check(D:getNumber(s2, "active") == 0 and d.msgs[#d.msgs - 1]:find("conquered") or d.msgs[#d.msgs]:find("conquered") or d.msgs[#d.msgs - 1]:find("reward"), "six floors cleared: run ends")
local total = 40000 + 60000 + 120000 + 150000 + 220000 + 450000
check(d.cash >= 1000000 - 100000 + total, "full clear pays all floors (" .. d.cash .. ")")
check(#bossApplied == 3 and #bossApplied[3].keys == 2 and bossApplied[3].keys[1] ~= bossApplied[3].keys[2], "final boss gets two different modifiers")
check(d.sp["best:" .. D:weekId()] == "6", "best depth 6")
D:wardenChosen(d, nil, 0, "1")
check(d.msgs[#d.msgs]:find("floor 6") , "weekly rewards at 3, 5, 6")

-- wipe: pays nothing, no teleport for the fallen
local f, g = player("Fe"), player("Gu")
f.group, g.group = { f, g }, { f, g }
D:begin(f); local s3 = D:slotOf(f)
clearFloor(s3); D:decide(f, nil, 0, "0")
local cashF = f.cash
f.dead, g.incap = true, true
tick()
check(D:getNumber(s3, "active") == 0 and f.cash == cashF and g.cash == 900000, "whole party down: run over, nothing paid")
check(D:slotOf(f) == 0, "markers cleared")

-- one survivor keeps it going and is the only one paid
local h, i = player("Hu"), player("Io")
h.group, i.group = { h, i }, { h, i }
D:begin(h); local s4 = D:slotOf(h)
clearFloor(s4)
i.dead = true
D:decide(h, nil, 0, "1")
check(h.cash > 900000 and i.cash == 900000, "a fallen player shares nothing")

-- timeout
local j = player("Jo")
D:begin(j); local s5 = D:slotOf(j)
now = now + 21 * 60; D:maintain()
check(D:getNumber(s5, "active") == 0 and j.cash == 900000 and j.msgs[#j.msgs]:find("time is up"), "floor timeout ends the run unpaid")
check(j.zone == "dungeon2", "survivors are returned")

-- no decision
local k = player("Ka")
D:begin(k); local s6 = D:slotOf(k)
clearFloor(s6)
now = now + 4 * 60; D:maintain()
check(D:getNumber(s6, "active") == 0 and k.cash > 900000, "no answer: leave with the rewards")

-- ambush affix
local ambushSeen, swarmSeen, hardenedSeen = false, false, false
for n = 1, 60 do
	local c1 = D:composeFloor(1)
	if c1.affix == "ambush" then ambushSeen = true end
	if c1.affix == "swarm" and #c1.list == 7 then swarmSeen = true end
	if c1.affix == "hardened" then hardenedSeen = true end
end
check(ambushSeen and swarmSeen and hardenedSeen, "all three affixes occur on normal floors")
local m1 = D:composeFloor(3)
check(m1.affix == nil and m1.boss ~= nil and #m1.list == 4, "boss floors have no affix, a boss and escorts")
local l = player("La"); D:begin(l); local s7 = D:slotOf(l)
D:setNumber(s7, "ambushAt", now - 1); D:setText(s7, "theme", D.themes[1].name)
local before7 = #mobsOf(s7)
D:maintain()
check(#mobsOf(s7) == before7 + 4 and D:getNumber(s7, "ambushAt") == 0, "ambush brings four more")
killAll(s7); D:maintain()
D:endRun(s7, "x", false)

-- slots full
local ps = {}
for n = 1, 4 do ps[n] = player("P" .. n) D:begin(ps[n]) end
check(D:slotOf(ps[1]) ~= 0 and D:slotOf(ps[3]) ~= 0 and D:slotOf(ps[4]) == 0 and ps[4].msgs[#ps[4].msgs]:find("full"), "three runs at once, the fourth waits")
for n = 1, 3 do D:endRun(D:slotOf(ps[n]), "x", false) end

-- spawn failures, switches
noSpawnPoint = true
local q = player("Qu"); D:begin(q)
check(D:slotOf(q) == 0 and q.cash == 1000000, "no ground to build a floor: nobody pays or moves")
noSpawnPoint = false
on = false; events = {}; local o = #observers
D:start()
check(#events == 0 and #observers == o, "switch off: nothing starts")

-- every theme template exists
local missing, seen = {}, {}
local function exists(name)
	local h2 = io.popen('grep -rl "addCreatureTemplate(' .. name .. ', \\"' .. name .. '\\")" ' .. root .. 'MMOCoreORB/bin/scripts/mobile ' .. root .. 'MMOCoreORB/bin/scripts/custom_scripts/mobile 2>/dev/null | head -1')
	local out = h2:read("*l") h2:close() return out and out ~= ""
end
for _, th in ipairs(D.themes) do
	local names = { th.mid, th.final }
	for _, pool in ipairs(th.pools) do for _, n in ipairs(pool) do names[#names + 1] = n end end
	for _, n in ipairs(names) do if not seen[n] then seen[n] = true if not exists(n) then missing[#missing + 1] = n end end end
end
check(#missing == 0, "every theme template exists" .. (#missing > 0 and (": " .. table.concat(missing, ",")) or ""))
check(exists("echo_depths_warden"), "warden template exists")

say(fails == 0 and "\nALL PASSED" or ("\n" .. fails .. " FAILED"))
os.exit(fails == 0 and 0 or 1)
