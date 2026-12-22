-- Offline test for custom_scripts/screenplays/challenge_trials.lua.  lua5.3 tools/lua_tests/challenge_trials_test.lua
local root = arg[0]:gsub("tools/lua_tests/[^/]*$", "")
if root == "" then root = "./" end
local say = print
print = function() end
function printf() end
local objects, nextId, observers, events, broadcasts, loots, now = {}, 1, {}, {}, {}, {}, 7000000
local function obj(kind) local o = { id = nextId, kind = kind, msgs = {}, states = {}, sp = {}, cash = 0, x = 0, y = 0, items = {} } objects[nextId] = o nextId = nextId + 1 return o end
local function player(name, x) local p = obj("player") p.name = name p.x = x or 0 p.inventory = obj("container") return p end
function SceneObject(p) return { getObjectID = function() return p.id end, isPlayerCreature = function() return p.kind == "player" end, isAiAgent = function() return p.kind == "mobile" end,
	getSlottedObject = function() return p.inventory end, isContainerFullRecursive = function() return p.full end, setCustomObjectName = function(_, n) p.custom = n end,
	isInRangeWithObject = function(_, o, r) return math.abs(p.x - o.x) <= r end } end
function CreatureObject(p) return {
	hasScreenPlayState = function(_, bit, name) return p.states[name] == bit end,
	setScreenPlayState = function(_, bit, name) p.states[name] = bit end, removeScreenPlayState = function(_, bit, name) p.states[name] = nil end,
	sendSystemMessage = function(_, m) p.msgs[#p.msgs + 1] = m end, isInCombat = function() return p.combat end, isDead = function() return p.dead end,
	isIncapacitated = function() return p.incap end, addCashCredits = function(_, n) p.cash = p.cash + n end, isGrouped = function() return p.group ~= nil end,
	getGroupSize = function() return #p.group end, getGroupMember = function(_, i) return p.group[i + 1] end, getFirstName = function() return p.name end } end
function AiAgent(p) return { getCreatureTemplateName = function() return p.template end } end
function readScreenPlayData(p, play, k) return p.sp[k] end
function writeScreenPlayData(p, play, k, v) p.sp[k] = v end
function getTimestamp() return now end
function getRandomNumber(a, b) return math.random(a, b) end
function createEvent(ms, play, fn, p, arg) events[#events + 1] = { fn = fn, p = p, arg = arg } end
local function runEvents() local e = events events = {} for _, ev in ipairs(e) do ChallengeTrials[ev.fn](ChallengeTrials, ev.p, ev.arg) end end
function createObserver(ev, play, fn, p) p.obs = p.obs or {} p.obs[fn] = true observers[#observers + 1] = { fn = fn, p = p } end
function dropObserver(ev, play, fn, p) if p.obs then p.obs[fn] = nil end end
function createLoot(inv, g, l) loots[#loots + 1] = g end
function giveItem(inv, tpl) local o = obj("item") o.template = tpl return o end
function broadcastToGalaxy(p, t) broadcasts[#broadcasts + 1] = t end
function registerScreenPlay() end
ScreenPlay = { new = function(_, t) return t end }
KILLEDCREATURE, OBJECTRADIALUSED = 1, 2
local on = true
function isCustomContentEnabled(f) assert(f == "ChallengeTrials") return on end
local lastSui
SuiListBox = { new = function(play, fn) local s = { rows = {} } s.setTitle = function() end s.setPrompt = function(t) s.prompt = t end s.add = function(t) s.rows[#s.rows + 1] = t end s.sendTo = function(p) lastSui = s end return s end }
dofile(root .. "MMOCoreORB/bin/scripts/custom_scripts/screenplays/challenge_trials.lua")
local T = ChallengeTrials
local fails = 0
local function check(c, m) if c then say("PASS " .. m) else say("FAIL " .. m) fails = fails + 1 end end
local function boss(template) local b = obj("mobile") b.template = template return b end

-- menu
local a = player("Ann")
T:masterUsed(nil, a)
check(lastSui and #lastSui.rows == 5 and lastSui.rows[1]:find("The Warren") and lastSui.rows[1]:find("150000"), "menu lists the trials with pay: " .. lastSui.rows[1])

-- begin
T:masterChosen(a, nil, 0, "0")
check(a.states.ChallengeTrial == 1 and a.sp.active == "warren" and a.obs.killed, "accepting a trial sets the handicap state and the kill observer")
check(#events == 1 and events[1].fn == "tick", "watch loop scheduled")
T:masterUsed(nil, a)
check(#lastSui.rows == 6 and lastSui.rows[6]:find("Abandon"), "menu offers abandon during a trial")
T:masterChosen(a, nil, 0, "1")
check(a.sp.active == "warren", "can't start a second trial")

-- killing the wrong thing, then the boss
check(T:killed(a, boss("krayt_dragon_ancient")) == 0 and a.states.ChallengeTrial == 1, "other kills don't count")
check(T:killed(a, boss("warren_agro_droid_boss")) == 1, "killing the boss completes it")
check(a.states.ChallengeTrial == nil and a.sp["done:warren"] == "1" and not a.obs.killed, "handicap lifted, observer dropped, completion recorded")
check(a.cash == 150000 and #loots == 2, "paid credits and 2 bonus rolls")
check(a.msgs[#a.msgs]:find("Trial Medal"), "first completion gives a medal")
check(broadcasts[#broadcasts]:find("without a single healing item"), "first completion is announced")

-- repeat: cooldown on reward, no medal
T:masterChosen(a, nil, 0, "0")
T:killed(a, boss("warren_agro_droid_boss"))
check(a.cash == 150000 and a.msgs[#a.msgs]:find("cooldown"), "repeat inside 20h: no reward")
now = now + 21 * 3600
T:masterChosen(a, nil, 0, "0")
local count = #loots
T:killed(a, boss("warren_agro_droid_boss"))
check(a.cash == 300000 and #loots == count + 2 and not a.msgs[#a.msgs]:find("Medal"), "after 20h: paid again, no second medal")
T:masterUsed(nil, a)
check(lastSui.prompt:find("Trials completed: 1 of 5"), "completion count shown")

-- failing
local b = player("Bo")
T:masterChosen(b, nil, 0, "1")
events = {}; T:masterChosen(b, nil, 1, "0")
T:fail(b, "You abandon the trial.")
check(b.states.ChallengeTrial == nil and b.msgs[#b.msgs]:find("failed"), "abandon ends the trial")
T:masterChosen(b, nil, 0, "0")
runEvents()
check(b.states.ChallengeTrial == 1 and #events == 1, "tick keeps a healthy trial going")
b.incap = true; runEvents()
check(b.states.ChallengeTrial == nil and b.msgs[#b.msgs]:find("fallen"), "incapacitated: trial failed")
b.incap = false
T:masterChosen(b, nil, 0, "0")
now = now + 3 * 3600 + 1; runEvents()
check(b.states.ChallengeTrial == nil and b.msgs[#b.msgs]:find("three hours"), "three hours: trial failed")
-- stale tick from an old attempt is ignored
T:masterChosen(b, nil, 0, "0")
local oldEvent = events[#events]
T:fail(b, "x"); now = now + 5; T:masterChosen(b, nil, 0, "0")
events = {}
T:tick(b, oldEvent.arg)
check(b.states.ChallengeTrial == 1 and #events == 0, "an old tick doesn't touch a newer trial")
T:fail(b)
-- logout
local c = player("Cy")
T:masterChosen(c, nil, 0, "0")
T:playerLoggedIn(c)
check(c.states.ChallengeTrial == nil and c.msgs[#c.msgs]:find("logged out"), "logging in clears a leftover trial")
-- combat
local d = player("Di"); d.combat = true
T:masterChosen(d, nil, 0, "0")
check(d.states.ChallengeTrial == nil, "can't start in combat")

-- group sharing
local g1, g2, g3, g4 = player("G1", 0), player("G2", 100), player("G3", 400), player("G4", 50)
for _, p in ipairs({ g1, g2, g3 }) do p.group = { g1, g2, g3, g4 } end
g4.group = { g1, g2, g3, g4 }
now = now + 30 * 3600
for _, p in ipairs({ g1, g2, g3 }) do T:masterChosen(p, nil, 0, "1") end -- overlord
T:masterChosen(g4, nil, 0, "0") -- different trial
T:killed(g1, boss("death_watch_overlord"))
check(g1.sp["done:overlord"] == "1" and g2.sp["done:overlord"] == "1", "nearby grouped trial-taker completes too")
check(g3.states.ChallengeTrial == 1 and g3.sp["done:overlord"] == nil, "a groupmate out of range doesn't")
check(g4.states.ChallengeTrial == 1 and g4.sp["done:overlord"] == nil, "a groupmate on another trial doesn't")

-- full inventory
local f = player("Full"); f.inventory.full = true
T:masterChosen(f, nil, 0, "2")
T:killed(f, boss("axkva_min"))
check(f.cash == 400000 and f.sp["done:axkva"] == "1", "full inventory: credits still paid")

-- all templates exist
local missing = {}
for _, t in ipairs(T.trials) do
	local h = io.popen('grep -rl "addCreatureTemplate(' .. t.boss .. ', \\"' .. t.boss .. '\\")" ' .. root .. 'MMOCoreORB/bin/scripts/mobile ' .. root .. 'MMOCoreORB/bin/scripts/custom_scripts/mobile 2>/dev/null | head -1')
	local out = h:read("*l") h:close()
	if not out or out == "" then missing[#missing + 1] = t.boss end
end
check(#missing == 0, "every boss template exists" .. (#missing > 0 and (": " .. table.concat(missing, ",")) or ""))

-- switch
on = false; local n = #observers
T:start()
check(#observers == n, "switch off: no Trial Master")

say(fails == 0 and "\nALL PASSED" or ("\n" .. fails .. " FAILED"))
os.exit(fails == 0 and 0 or 1)
