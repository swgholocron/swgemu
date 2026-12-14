-- The Crafting Guild: Jack of All Trades, Outfitter and Master of All Trades.
-- Skills, strings and the skill table come from tools/crafters_guild.py (holocron3.tre). NPCs spawn on the Hydian
-- Crossroads station (custom_scripts/screenplays/hydian_crossroads/hydian_crossroads.lua); the directions in their
-- dialogue name the station rooms they stand in.
--
-- Unlock:
--   1. Ossa Tarlen recruits a character that is glowing (Force-sensitive). Recorded for the whole account.
--   2. The Crafting Guild Tradesmaster checks Master Merchant once per character, then tells them to surrender
--      all skills. That check is recorded on the character (CraftersGuild/verified), so dropping and retraining
--      Novice Jack of All Trades later needs no Master Merchant. The server refuses the novice box without it.
--   3. Novice Jack of All Trades costs all 250 skill points; Grey Jedi and the guild exclude each other.

includeFile("../custom_scripts/screenplays/crafters_guild/crafters_guild_skills.lua")
includeFile("../custom_scripts/screenplays/crafters_guild/crafters_guild_convos.lua")

CraftersGuild = ScreenPlay:new {
	firstSkill = "crafting_guild_joat_novice",
	greyJediSkill = "combat_jedi_novice",
	merchantSkill = "crafting_merchant_master",
	tradesmaster = "trainer_craftingguild_tradesmaster",

	greetings = {
		trainer_craftingguild_tradesmaster = "Welcome to the Guild's bench. Every trade in the galaxy starts with the same few tools. Let's see your hands.",
		trainer_craftingguild_quartermaster = "An Outfitter kits out a whole crew, boots to starship. If you've mastered the basics, I have eight trades to teach you.",
		trainer_craftingguild_elder = "Few reach the Elders' table. Sit. We have the rest of your work to finish.",
	},

	readyGreeting = "Your old skills are behind you? Good. Ask to learn, and I'll make a Novice Jack of All Trades of you. If you still carry anything but your Force training, I can't.",

	-- Shared answers from the Tradesmaster's unlock check.
	gateText = {
		not_recruited = "The Guild doesn't train strangers. If you've finished with the Aurilia village on Dathomir, speak with Ossa Tarlen; she keeps a table in the station cantina. She decides who walks our road.",
		grey_jedi = "You've taken the Grey path. Ossa will have told you: when the Order passed us over, there were two roads. The Grey Jedi give everything to the Force; the Guild gives everything to the work. Nobody walks both, and you've chosen yours. I can't train you.",
		need_merchant = "Ossa sent you, but the Guild starts with a merchant's ledger. Come back when you are a Master Merchant.",
		verify = "A Master Merchant. Ossa said you'd come. Hear me well: the Guild teaches nothing to a crafter still clinging to old ways. Surrender all of your skills and prepare for advanced training to begin. Your Force training stays with you. When your slate is clean, come back and I will teach you everything.",
	},

	-- What each trainer says to a player who doesn't qualify yet.
	trainerInfo = {
		trainer_craftingguild_tradesmaster = {
			lore = "Ossa and the rest of us kept the Service Corps' stores before the Purge. Now we keep its skills. The Guild teaches every trade to one pair of hands, so no crew ever has to go looking for a smith, a cook or a shipwright again.",
			goodbye = "Mind the bench on your way out. Everything on it is sharp. When I've taught you all I can, the Quartermaster is waiting in the armory.",
		},
		trainer_craftingguild_quartermaster = {
			prereq = "crafting_guild_joat_master",
			previous = "trainer_craftingguild_tradesmaster",
			previousRank = "Adept of All Trades",
			not_member = "You're not one of ours. Outfitters come from the Guild's own ranks: start with the Tradesmaster, down in the hangar by the supply crates where the shuttles land. If the Guild hasn't heard of you yet, Ossa Tarlen in the cantina is the one to see first.",
			lore = "A quartermaster's work is simple: whatever the crew needs, have it ready before they ask. Armor, blasters, droids, hulls, rations, uniforms, a roof. An Outfitter can make all of it. I teach the first ranks of eight trades, and I teach them hard.",
			goodbye = "Come back when the Tradesmaster's done with you. I'll have your kit waiting. And once you've mastered my trades, the Elders sit in the greenhouse on the top deck; take the lift up.",
		},
		trainer_craftingguild_elder = {
			prereq = "crafting_guild_outfitter_master",
			previous = "trainer_craftingguild_quartermaster",
			previousRank = "Master Outfitter",
			not_member = "I am an Elder of the Crafting Guild, and you are not yet a member of it. Speak with Ossa Tarlen in the cantina, then the Tradesmaster down in the hangar. It is a long road. I will still be here at the end of it.",
			lore = "The Elders sit at the end of the Guild's road. We teach the last ranks of every trade and the mastery of each: the starship hull, the finest armor, the city plan. When you leave this table, there will be nothing left in the galaxy you cannot make.",
			goodbye = "Go well. The work will wait for you; it always has.",
		},
	},
}

---------------------------------------------------------------------------
-- Recruitment (account-wide)
---------------------------------------------------------------------------
function CraftersGuild:getAccountKey(pPlayer)
	local pGhost = CreatureObject(pPlayer):getPlayerObject()

	if (pGhost == nil) then
		return nil
	end

	return "CraftersGuildAccount:" .. PlayerObject(pGhost):getAccountID()
end

function CraftersGuild:isRecruited(pPlayer)
	local key = self:getAccountKey(pPlayer)

	if (key == nil) then
		return false
	end

	local status = getQuestStatus(key)

	return status ~= nil and status ~= ""
end

function CraftersGuild:recruit(pPlayer)
	local key = self:getAccountKey(pPlayer)

	if (key ~= nil) then
		setQuestStatus(key, "1")
	end
end

-- Recruitment only needs the character to be glowing (Force-sensitive, badge path or the Echoes hunt), not to have
-- finished the village - the GLOWING bit is set once and never cleared, so this also covers anyone further along.
function CraftersGuild:isGlowing(pPlayer)
	return VillageJediManagerCommon.hasJediProgressionScreenPlayState(pPlayer, VILLAGE_JEDI_PROGRESSION_GLOWING)
end

---------------------------------------------------------------------------
-- Tradesmaster check (per character)
---------------------------------------------------------------------------
function CraftersGuild:isVerified(pPlayer)
	return readScreenPlayData(pPlayer, "CraftersGuild", "verified") == "1"
end

function CraftersGuild:setVerified(pPlayer)
	writeScreenPlayData(pPlayer, "CraftersGuild", "verified", "1")
end

-- Why the trainer can't train this character yet, or nil to run the normal trainer.
--   Tradesmaster: not_recruited, grey_jedi, need_merchant, verify (the Master Merchant check passes now).
--   Quartermaster / Elder: grey_jedi, not_member, in_training (still working through the previous trainer).
function CraftersGuild:getTrainerGate(pPlayer, trainerType)
	local info = self.trainerInfo[trainerType]

	if (info == nil) then
		return nil
	end

	local creature = CreatureObject(pPlayer)

	if (trainerType ~= self.tradesmaster) then
		if (creature:hasSkill(info.prereq)) then
			return nil
		elseif (creature:hasSkill(self.greyJediSkill)) then
			return "grey_jedi"
		elseif (not creature:hasSkill(self.firstSkill)) then
			return "not_member"
		end

		return "in_training"
	end

	if (creature:hasSkill(self.firstSkill) or self:isVerified(pPlayer)) then
		return nil
	elseif (creature:hasSkill(self.greyJediSkill)) then
		return "grey_jedi"
	elseif (not self:isRecruited(pPlayer)) then
		return "not_recruited"
	elseif (not creature:hasSkill(self.merchantSkill)) then
		return "need_merchant"
	end

	return "verify"
end

function CraftersGuild:getGreeting(pPlayer, trainerType)
	if (trainerType == self.tradesmaster and not CreatureObject(pPlayer):hasSkill(self.firstSkill)) then
		return self.readyGreeting
	end

	return self.greetings[trainerType]
end

---------------------------------------------------------------------------
-- Talk for players who don't qualify yet
---------------------------------------------------------------------------
-- How many of a trainer's skills the character has, and how many it teaches.
function CraftersGuild:getProgress(pPlayer, trainerType)
	local skills = trainerSkills[trainerType] or {}
	local have = 0

	for i = 1, #skills, 1 do
		if (CreatureObject(pPlayer):hasSkill(skills[i])) then
			have = have + 1
		end
	end

	return have, #skills
end

function CraftersGuild:getProgressText(pPlayer, trainerType)
	local info = self.trainerInfo[trainerType]
	local earlier = self.trainerInfo[info.previous]

	-- Still short of the trainer before that one: point them at where they really are.
	if (earlier.prereq ~= nil and not CreatureObject(pPlayer):hasSkill(earlier.prereq)) then
		local have, total = self:getProgress(pPlayer, earlier.previous)

		return "You're still at the Tradesmaster's bench down in the hangar: " .. have .. " of " .. total .. " lessons toward " .. earlier.previousRank .. ". After that comes the Quartermaster in the armory, and only then me."
	end

	local have, total = self:getProgress(pPlayer, info.previous)

	return "You've learned " .. have .. " of the " .. total .. " lessons that lead to " .. info.previousRank .. ". Finish them all, then come back to me."
end

-- First thing the trainer says to a player who doesn't qualify.
function CraftersGuild:getGateText(pPlayer, trainerType, gate)
	if (gate == nil) then
		return self:getGreeting(pPlayer, trainerType)
	elseif (gate == "in_training") then
		return "Not yet. " .. self:getProgressText(pPlayer, trainerType)
	elseif (gate == "not_member") then
		return self.trainerInfo[trainerType].not_member
	end

	return self.gateText[gate]
end

-- Answer to "What does it take to train with you?"
function CraftersGuild:getRequirementsText(pPlayer, trainerType)
	local creature = CreatureObject(pPlayer)

	if (creature:hasSkill(self.greyJediSkill)) then
		return self.gateText.grey_jedi
	end

	if (trainerType == self.tradesmaster) then
		local text

		if (self:isRecruited(pPlayer)) then
			text = "Ossa Tarlen has already vouched for you. "
		else
			text = "First, Ossa Tarlen must vouch for you; you'll find her in the station cantina. She only talks business with those who have finished the Aurilia village on Dathomir. "
		end

		if (self:isVerified(pPlayer)) then
			text = text .. "I've seen your merchant's ledger already. "
		elseif (creature:hasSkill(self.merchantSkill)) then
			text = text .. "You're a Master Merchant; that will do. "
		else
			text = text .. "Then you must be a Master Merchant. Every Guild crafter starts by learning what things are worth. "
		end

		return text .. "Last, you surrender every skill but your Force training. Novice Jack of All Trades takes all 250 of your skill points, and every lesson after it is paid in Crafting Guild experience, earned at the crafting bench."
	end

	local info = self.trainerInfo[trainerType]

	if (not creature:hasSkill(self.firstSkill)) then
		return info.not_member
	end

	return "My lessons begin once you are " .. info.previousRank .. ". " .. self:getProgressText(pPlayer, trainerType) .. " Each lesson costs Crafting Guild experience, which you earn at the crafting bench."
end

---------------------------------------------------------------------------
-- Training cost
---------------------------------------------------------------------------
local function withCommas(n)
	local text = tostring(math.floor(n))

	while true do
		local replaced, count = text:gsub("^(%d+)(%d%d%d)", "%1,%2")
		text = replaced

		if (count == 0) then
			return text
		end
	end
end

-- "Would you like to continue?" line for a guild skill, or nil to keep the stock text.
function CraftersGuild:getLearnText(pPlayer, skillName)
	if (skillName == nil or CraftersGuildSkillNames[skillName] == nil) then
		return nil
	end

	local pSkill = LuaSkillManager():getSkill(skillName)

	if (pSkill == nil) then
		return nil
	end

	local skill = LuaSkill(pSkill)
	local name = CraftersGuildSkillNames[skillName]
	local points = skill:getSkillPointsRequired()
	local xp = skill:getXpCost()
	local cost

	-- Same price the stock trainer charges: 75% of the table cost, less any Force persuasion.
	local credits = SkillTrainer:getTrainingCost(skill, skillName)
	local persuasion = CreatureObject(pPlayer):getSkillMod("force_persuade")

	if (persuasion > 0) then
		credits = credits - ((credits * persuasion) / 100)
	end

	local price = credits > 0 and (withCommas(credits) .. " credits, ") or ""

	if (points >= 250) then
		cost = "costs " .. (credits > 0 and (withCommas(credits) .. " credits and ") or "") .. "all 250 of your skill points. Your Force training stays with you"
	elseif (points > 0) then
		cost = "costs " .. price .. points .. " skill points"
	elseif (xp > 0) then
		cost = "costs " .. price .. "no skill points and " .. withCommas(xp) .. " Crafting Guild experience"
	elseif (credits > 0) then
		cost = "costs " .. withCommas(credits) .. " credits"
	else
		cost = "costs nothing"
	end

	return "Training in " .. name .. " " .. cost .. ". Would you like to continue?"
end
