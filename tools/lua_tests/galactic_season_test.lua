-- Offline test for custom_scripts/screenplays/galactic_season.lua.  lua5.3 tools/lua_tests/galactic_season_test.lua
local root = arg[0]:gsub("tools/lua_tests/[^/]*$", "")
if root == "" then root = "./" end
local say = print
print = function() end
function printf() end
local quest, broadcasts, events, now = {}, {}, {}, 5000000
local config = { CustomSeasonDays = 14, CustomSeasonForce = 0 }
local enabled = true
function getQuestStatus(k) return quest[k] or "" end
function setQuestStatus(k, v) quest[k] = v end
function removeQuestStatus(k) quest[k] = nil end
function getTimestamp() return now end
function getRandomNumber(a, b) return math.random(a, b) end
function getCustomConfigNumber(n, d) return config[n] or d end
function isCustomContentEnabled(f) assert(f == "GalacticSeason"); return enabled end
function broadcastToGalaxy(p, t) assert(p == nil); broadcasts[#broadcasts + 1] = t end
function createEvent(ms, play, fn) events[#events + 1] = fn end
function registerScreenPlay() end
ScreenPlay = { new = function(_, t) return t end }
local msgs = {}
function CreatureObject(p) return { sendSystemMessage = function(_, m) msgs[#msgs + 1] = m end } end
dofile(root .. "MMOCoreORB/bin/scripts/custom_scripts/screenplays/galactic_season.lua")

local fails = 0
local function check(c, m) if c then say("PASS " .. m) else say("FAIL " .. m) fails = fails + 1 end end
local DAY = 86400

GalacticSeason:start()
local first = GalacticSeason:getNumber("current")
check(first >= 1 and first <= 4 and #broadcasts == 1 and broadcasts[1]:find("new Galactic Season begins"), "start picks a season and announces it")
check(#events == 1 and events[1] == "maintain", "loop scheduled")
local len = GalacticSeason:getNumber("ends") - now
check(len == math.floor(14 * GalacticSeason.seasons[first].length * DAY), "length follows CustomSeasonDays (" .. len .. ")")

-- restart: same season continues, no new announcement
GalacticSeason:start()
check(GalacticSeason:getNumber("current") == first and #broadcasts == 1, "a restart keeps the running season quietly")

-- rotation never repeats
local repeated = false
for i = 1, 300 do
	local before = GalacticSeason:getNumber("current")
	now = GalacticSeason:getNumber("ends") + 1
	GalacticSeason:maintain()
	if GalacticSeason:getNumber("current") == before then repeated = true end
end
check(not repeated, "season never repeats back to back (300 rotations)")

-- effects
quest = {}
GalacticSeason:start()
quest["GalacticSeason:current"] = "2"
quest["GalacticSeason:ends"] = tostring(now + 10 * DAY)
check(seasonEffect("bountyPay", 1) == 1.25 and seasonEffect("claimSlots", 0) == 0 and seasonEffect("huntRespawn", 1) == 0.5, "Hunting Season effects, defaults for the rest")
quest["GalacticSeason:current"] = "1"
check(seasonEffect("claimSlots", 0) == 1 and seasonEffect("claimHardWeight", 20) == 35, "Dark Side Surge effects")
quest["GalacticSeason:current"] = "4"
check(seasonEffect("bountyPay", 1) == 1 and seasonEffect("bossSecondChance", 35) == 35, "Long Calm changes nothing")

-- forcing
config.CustomSeasonForce = 3
GalacticSeason:maintain()
check(GalacticSeason:getNumber("current") == 3 and seasonEffect("bountyPay", 1) == 1.5, "CustomSeasonForce holds a season")
check(GalacticSeason:summary() == "Blood Moon", "forced season has no countdown")
local n = #broadcasts
GalacticSeason:maintain()
check(#broadcasts == n, "forced season isn't re-announced")
config.CustomSeasonForce = 0
now = now + 100 * DAY
GalacticSeason:maintain()
check(GalacticSeason:getNumber("current") ~= 0 and GalacticSeason:getNumber("ends") > now, "dropping the force picks a fresh season")

-- summary, login notice
quest["GalacticSeason:current"] = "2"
quest["GalacticSeason:ends"] = tostring(now + 5 * DAY - 10)
check(GalacticSeason:summary() == "Hunting Season, 5 days left", "summary counts days left")
GalacticSeason:playerLoggedIn({})
check(#msgs == 1 and msgs[1]:find("Hunting Season") and msgs[1]:find("Bounty"), "login notice names the season")

-- off
enabled = false
msgs = {}
GalacticSeason:playerLoggedIn({})
check(#msgs == 0 and seasonEffect("bountyPay", 1) == 1 and GalacticSeason:summary() == nil, "switch off: no notices, all defaults")
events = {}
GalacticSeason:start()
check(#events == 0, "switch off: nothing starts")

say(fails == 0 and "\nALL PASSED" or ("\n" .. fails .. " FAILED"))
os.exit(fails == 0 and 0 or 1)
