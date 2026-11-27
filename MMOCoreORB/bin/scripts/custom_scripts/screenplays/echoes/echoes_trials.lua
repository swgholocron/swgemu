-- Oren Kaal's trials and the final reveal. Every trial is a private, per-player spawn,
-- so any number of players can run them at once.

EchoesTrials = ScreenPlay:new {
	RESTRAINT = 1,
	COMPASSION = 2,
	PERCEPTION = 3,
	REVEAL = 4,

	compassionVariants = {
		{
			template = "echoes_wounded_smuggler",
			plea = "Blaster bolt... caught me in the side. My partner ran with the ship. There's a crate of spice money right there. Take it if you want, I can't stop you. Or... could you just help me stand up?",
		},
		{
			template = "echoes_wounded_farmer",
			plea = "Tusken raiders hit my vaporator and left me for dead. Everything I own is in that strongbox. Please, I just need someone to bind this leg.",
		},
	},

	restraintTaunts = {
		"Hey! You. Yeah, you. What are you looking at?",
		"*shoves you hard* Go on. Swing at me. I dare you.",
		"Your mother was a womp rat, and your father smelled of bantha.",
		"*knocks the holocron out of your hand and laughs*",
		"Coward! I knew it. You don't have the guts.",
	},
}

function EchoesTrials:getActiveTrial(pPlayer)
	return readData(SceneObject(pPlayer):getObjectID() .. ":EchoesTrial:active")
end

function EchoesTrials:isPerceptionActive(pPlayer)
	return self:getActiveTrial(pPlayer) == self.PERCEPTION
end

function EchoesTrials:getCooldownLeft(pPlayer, trialBit)
	local failedAt = tonumber(readScreenPlayData(pPlayer, "Echoes", "failed" .. trialBit))

	if (failedAt == nil) then
		return 0
	end

	local left = failedAt + EchoesConfig.trialCooldown - getTimestamp()

	if (left < 0) then
		return 0
	end

	return left
end

function EchoesTrials:startCooldown(pPlayer, trialBit)
	writeScreenPlayData(pPlayer, "Echoes", "failed" .. trialBit, tostring(getTimestamp()))
end

function EchoesTrials:begin(pPlayer, trial)
	local playerID = SceneObject(pPlayer):getObjectID()
	local token = getTimestamp()

	writeData(playerID .. ":EchoesTrial:active", trial)
	writeData(playerID .. ":EchoesTrial:token", token)

	return token
end

function EchoesTrials:finish(pPlayer)
	local playerID = SceneObject(pPlayer):getObjectID()
	local npcID = readData(playerID .. ":EchoesTrial:npc")

	if (npcID ~= 0) then
		Echoes:despawn(npcID)
		deleteData(npcID .. ":EchoesTrial:owner")
	end

	deleteData(playerID .. ":EchoesTrial:active")
	deleteData(playerID .. ":EchoesTrial:token")
	deleteData(playerID .. ":EchoesTrial:npc")
	deleteData(playerID .. ":EchoesTrial:ticks")
	deleteStringData(playerID .. ":EchoesTrial:spot")
end

function EchoesTrials:isCurrent(pPlayer, token)
	return pPlayer ~= nil and readData(SceneObject(pPlayer):getObjectID() .. ":EchoesTrial:token") == tonumber(token)
end

function EchoesTrials:attachNpc(pPlayer, pNpc)
	local playerID = SceneObject(pPlayer):getObjectID()
	local npcID = SceneObject(pNpc):getObjectID()

	writeData(playerID .. ":EchoesTrial:npc", npcID)
	writeData(npcID .. ":EchoesTrial:owner", playerID)
end

function EchoesTrials:getNpcOwner(pNpc)
	local ownerID = readData(SceneObject(pNpc):getObjectID() .. ":EchoesTrial:owner")

	if (ownerID == 0) then
		return nil
	end

	return getCreatureObject(ownerID)
end

function EchoesTrials:pass(pPlayer, trialBit, line)
	self:finish(pPlayer)
	Echoes:setState(pPlayer, trialBit)
	CreatureObject(pPlayer):playEffect(Echoes.foundEffect, "")
	Echoes:echoMessage(pPlayer, "Oren Kaal's voice: " .. line)

	if (Echoes:getTrialsPassed(pPlayer) == 3) then
		Echoes:echoMessage(pPlayer, "All three trials are behind you. Oren is waiting.")
	end
end

function EchoesTrials:fail(pPlayer, trialBit, line, withCooldown)
	self:finish(pPlayer)

	if (withCooldown) then
		self:startCooldown(pPlayer, trialBit)
	end

	Echoes:echoMessage(pPlayer, "Oren Kaal's voice: " .. line)
end

---------------------------------------------------------------------------
-- Restraint: don't attack the brawler for 60 seconds
---------------------------------------------------------------------------
EchoesTrials.restraintTickSeconds = 10

function EchoesTrials:startRestraint(pPlayer)
	local pBrawler = Echoes:spawnNear(pPlayer, "echoes_brawler", 5, 8)

	if (pBrawler == nil) then
		return
	end

	local token = self:begin(pPlayer, self.RESTRAINT)
	self:attachNpc(pPlayer, pBrawler)
	writeData(SceneObject(pPlayer):getObjectID() .. ":EchoesTrial:ticks", 0)

	createObserver(DAMAGERECEIVED, "EchoesTrials", "onBrawlerAttacked", pBrawler)
	createObserver(DEFENDERADDED, "EchoesTrials", "onBrawlerAttacked", pBrawler)

	spatialChat(pBrawler, self.restraintTaunts[1])
	createEvent(self.restraintTickSeconds * 1000, "EchoesTrials", "restraintTick", pPlayer, tostring(token))
end

function EchoesTrials:restraintTick(pPlayer, token)
	if (not self:isCurrent(pPlayer, token)) then
		return
	end

	local playerID = SceneObject(pPlayer):getObjectID()
	local pBrawler = getSceneObject(readData(playerID .. ":EchoesTrial:npc"))

	if (pBrawler == nil) then
		self:finish(pPlayer)
		return
	end

	if (not SceneObject(pBrawler):isInRangeWithObject(pPlayer, 40)) then
		self:fail(pPlayer, Echoes.TRIAL_RESTRAINT, "Walking away isn't restraint either. Come back when you're ready to stand still.", false)
		return
	end

	local ticks = readData(playerID .. ":EchoesTrial:ticks") + 1
	writeData(playerID .. ":EchoesTrial:ticks", ticks)

	if (ticks * self.restraintTickSeconds >= EchoesConfig.restraintDuration) then
		spatialChat(pBrawler, "Bah. You're not worth the trouble.")
		self:pass(pPlayer, Echoes.TRIAL_RESTRAINT, "He wanted a fight, and you didn't give him one. That's harder than it sounds.")
		return
	end

	local taunt = self.restraintTaunts[math.min(ticks + 1, #self.restraintTaunts)]
	spatialChat(pBrawler, taunt)

	createEvent(self.restraintTickSeconds * 1000, "EchoesTrials", "restraintTick", pPlayer, token)
end

function EchoesTrials:onBrawlerAttacked(pBrawler, pAttacker)
	if (pBrawler == nil) then
		return 1
	end

	local pPlayer = self:getNpcOwner(pBrawler)

	if (pPlayer == nil or self:getActiveTrial(pPlayer) ~= self.RESTRAINT) then
		return 1
	end

	-- Someone else poking the brawler doesn't count against the player.
	if (pAttacker == nil or SceneObject(pAttacker):getObjectID() ~= SceneObject(pPlayer):getObjectID()) then
		return 0
	end

	-- Despawning the brawler from inside its own combat observer is unsafe, so fail on the next tick.
	createEvent(100, "EchoesTrials", "restraintBroken", pPlayer, tostring(readData(SceneObject(pPlayer):getObjectID() .. ":EchoesTrial:token")))

	return 1
end

function EchoesTrials:restraintBroken(pPlayer, token)
	if (not self:isCurrent(pPlayer, token)) then
		return
	end

	self:fail(pPlayer, Echoes.TRIAL_RESTRAINT, "You struck first. Come back in an hour.", true)
	CreatureObject(pPlayer):clearCombatState(1)
end

---------------------------------------------------------------------------
-- Compassion: help the wounded stranger instead of taking the crate
---------------------------------------------------------------------------
function EchoesTrials:startCompassion(pPlayer)
	local attempt = tonumber(readScreenPlayData(pPlayer, "Echoes", "compassionAttempts")) or 0
	local variant = self.compassionVariants[(attempt % #self.compassionVariants) + 1]
	local pNpc = Echoes:spawnNear(pPlayer, variant.template, 15, 25)

	if (pNpc == nil) then
		return
	end

	writeScreenPlayData(pPlayer, "Echoes", "compassionAttempts", tostring(attempt + 1))

	local token = self:begin(pPlayer, self.COMPASSION)
	self:attachNpc(pPlayer, pNpc)
	writeStringData(SceneObject(pNpc):getObjectID() .. ":EchoesTrial:plea", variant.plea)

	CreatureObject(pNpc):setPosture(LYINGDOWN)
	spatialChat(pNpc, "Someone... over here... please...")

	createEvent(10 * 60 * 1000, "EchoesTrials", "trialTimeout", pPlayer, tostring(token))
end

function EchoesTrials:getPlea(pNpc)
	local plea = readStringData(SceneObject(pNpc):getObjectID() .. ":EchoesTrial:plea")

	if (plea == "") then
		return "Please... help me."
	end

	return plea
end

function EchoesTrials:resolveCompassion(pPlayer, pNpc, choice)
	if (self:getActiveTrial(pPlayer) ~= self.COMPASSION) then
		return
	end

	deleteStringData(SceneObject(pNpc):getObjectID() .. ":EchoesTrial:plea")

	if (choice == "helped") then
		self:pass(pPlayer, Echoes.TRIAL_COMPASSION, "The crate would have bought you a ship. You chose a stranger instead. That's the only lesson I've ever been sure of.")
	elseif (choice == "took") then
		CreatureObject(pPlayer):addCashCredits(EchoesConfig.compassionCredits, true)
		CreatureObject(pPlayer):sendSystemMessage("You take " .. EchoesConfig.compassionCredits .. " credits from the crate.")
		self:fail(pPlayer, Echoes.TRIAL_COMPASSION, "Enjoy the credits. Come back in an hour, and think about what they cost.", true)
	else
		self:fail(pPlayer, Echoes.TRIAL_COMPASSION, "You walked past. Most people do. Come back in an hour.", true)
	end
end

function EchoesTrials:trialTimeout(pPlayer, token)
	if (not self:isCurrent(pPlayer, token)) then
		return
	end

	self:fail(pPlayer, 0, "You took too long. Come and see me again.", false)
end

---------------------------------------------------------------------------
-- Perception: find Oren's buried hilt using only the holocron
---------------------------------------------------------------------------
function EchoesTrials:startPerception(pPlayer, pHermit)
	local angle = math.rad(getRandomNumber(0, 359))
	local dist = getRandomNumber(40, 120)
	local x = SceneObject(pHermit):getWorldPositionX() + dist * math.sin(angle)
	local y = SceneObject(pHermit):getWorldPositionY() + dist * math.cos(angle)

	local token = self:begin(pPlayer, self.PERCEPTION)
	writeStringData(SceneObject(pPlayer):getObjectID() .. ":EchoesTrial:spot", math.floor(x) .. "," .. math.floor(y))

	Echoes:echoMessage(pPlayer, "Your sight dims. Only the holocron's warmth is left to guide you. Attune to it.")
	createEvent(EchoesConfig.perceptionTime * 1000, "EchoesTrials", "perceptionTimeout", pPlayer, tostring(token))
end

function EchoesTrials:attunePerception(pPlayer)
	local spot = readStringData(SceneObject(pPlayer):getObjectID() .. ":EchoesTrial:spot")
	local x, y = string.match(spot, "(-?%d+),(-?%d+)")

	if (x == nil) then
		self:finish(pPlayer)
		return
	end

	if (Echoes:fineSearch(pPlayer, tonumber(x), tonumber(y))) then
		Echoes:echoMessage(pPlayer, "You kneel and brush the dirt away. A worn lightsaber hilt, still warm.")
		self:pass(pPlayer, Echoes.TRIAL_PERCEPTION, "You found it without your eyes. She'd have said you were listening.")
	end
end

function EchoesTrials:perceptionTimeout(pPlayer, token)
	if (not self:isCurrent(pPlayer, token)) then
		return
	end

	self:fail(pPlayer, Echoes.TRIAL_PERCEPTION, "Time. The hilt calls back to me. Try again whenever you're ready.", false)
end

---------------------------------------------------------------------------
-- The reveal
---------------------------------------------------------------------------
EchoesTrials.revealLines = {
	"Seven pieces. Seven worlds. Every child I hid lived because no one could read this list.",
	"Every child but one, whose name I could not yet read when I made it. The Force kept it hidden, even from me.",
	"", -- the player's name
	"The Force has been waiting for you.",
}

function EchoesTrials:startReveal(pPlayer, pHermit)
	if (self:getActiveTrial(pPlayer) ~= 0) then
		return
	end

	local pSpirit = Echoes:spawnNear(pPlayer, "echoes_spirit", 3, 4)

	if (pSpirit == nil) then
		Echoes:completeUnlock(pPlayer)
		return
	end

	local token = self:begin(pPlayer, self.REVEAL)
	self:attachNpc(pPlayer, pSpirit)
	writeData(SceneObject(pPlayer):getObjectID() .. ":EchoesTrial:ticks", 0)

	CreatureObject(pPlayer):playEffect(Echoes.foundEffect, "")
	Echoes:echoMessage(pPlayer, "The seventh shard slides home. The holocron flares, and a figure of light stands before you.")

	createEvent(4000, "EchoesTrials", "revealTick", pPlayer, tostring(token))
end

function EchoesTrials:revealTick(pPlayer, token)
	if (not self:isCurrent(pPlayer, token)) then
		return
	end

	local playerID = SceneObject(pPlayer):getObjectID()
	local pSpirit = getSceneObject(readData(playerID .. ":EchoesTrial:npc"))
	local line = readData(playerID .. ":EchoesTrial:ticks") + 1

	if (line > #self.revealLines) then
		self:finish(pPlayer)
		Echoes:completeUnlock(pPlayer)
		return
	end

	writeData(playerID .. ":EchoesTrial:ticks", line)

	local text = self.revealLines[line]

	if (text == "") then
		text = CreatureObject(pPlayer):getFirstName() .. "."
	end

	if (pSpirit ~= nil) then
		spatialChat(pSpirit, text)
	else
		Echoes:echoMessage(pPlayer, "Ilyra Venn: " .. text)
	end

	createEvent(6000, "EchoesTrials", "revealTick", pPlayer, token)
end
