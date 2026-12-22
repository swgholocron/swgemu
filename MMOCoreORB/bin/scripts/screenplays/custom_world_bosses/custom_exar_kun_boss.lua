-- The Possessed Cultist stands at the Temple of Exar Kun. Killing him calls up the Shadow of Exar Kun. The cultist does
-- not come back on his own: his respawn clock only starts once the boss is gone (killed, or despawned after 30 minutes),
-- so there can never be two bosses at once.
custom_exar_kun_boss_shard_1 = ScreenPlay:new {
	numberOfActs = 1,

	cultistRespawnMs = 3600 * 1000,
	bossLifetimeMs = 1800 * 1000,
}
registerScreenPlay("custom_exar_kun_boss_shard_1", true)

function custom_exar_kun_boss_shard_1:start()
	if (isZoneEnabled("yavin4")) then
		self:spawnMobiles()
 	end
end

function custom_exar_kun_boss_shard_1:spawnMobiles()
	writeData("custom_exar_kun_boss_shard_1:spawnState", 0)
	self:spawnCultist()
	return 0
end

-- Respawn time 0: the spawn system never brings the cultist back; spawnCultist is only called when the boss is gone.
function custom_exar_kun_boss_shard_1:spawnCultist()
	if (readData("custom_exar_kun_boss_shard_1:spawnState") == 1) then
		return 0
	end

	local pTrigger = spawnMobile("yavin4", "custom_exar_kun_cultist", 0, 5108, 73, 5537, 0, 0)

	if (pTrigger ~= nil) then
		createObserver(OBJECTDESTRUCTION, "custom_exar_kun_boss_shard_1", "notifyTriggerDead", pTrigger)
	end

	return 0
end

function custom_exar_kun_boss_shard_1:notifyTriggerDead(pTrigger, pPlayer)
	if (readData("custom_exar_kun_boss_shard_1:spawnState") == 1) then
		return 1
	end

	local pBoss = spawnMobile("yavin4", "custom_exar_kun_boss", 0, 5108, 73, 5537, 0, 0)

	if (pBoss == nil) then
		-- The boss could not be placed: bring the cultist back so the encounter is not lost.
		createEvent(60 * 1000, "custom_exar_kun_boss_shard_1", "spawnCultist", nil, "")
		return 1
	end

	local bossId = SceneObject(pBoss):getObjectID()

	writeData("custom_exar_kun_boss_shard_1:spawnState", 1)
	writeStringData("kunboss", tostring(bossId))
	spatialChat(pBoss, "Who dares to disturb my slumber?!?! Now YOU WILL DIE!!!")
	createObserver(OBJECTDESTRUCTION, "custom_exar_kun_boss_shard_1", "notifyBossDead", pBoss)
	createEvent(self.bossLifetimeMs, "custom_exar_kun_boss_shard_1", "despawnBoss", nil, tostring(bossId))

	return 1
end

function custom_exar_kun_boss_shard_1:notifyBossDead(pBoss, pPlayer)
	self:bossGone()
	return 1
end

-- The boss is gone for any reason: only now does the cultist's respawn clock start.
function custom_exar_kun_boss_shard_1:bossGone()
	writeData("custom_exar_kun_boss_shard_1:spawnState", 0)
	deleteStringData("kunboss")
	createEvent(self.cultistRespawnMs, "custom_exar_kun_boss_shard_1", "spawnCultist", nil, "")
end

-- Fires 30 minutes after a boss spawned. It only acts if that same boss is still the live one.
function custom_exar_kun_boss_shard_1:despawnBoss(pNil, bossIdString)
	if (readStringData("kunboss") ~= bossIdString) then
		return 0
	end

	local pKunBoss = getSceneObject(tonumber(bossIdString))

	if (pKunBoss ~= nil) then
		forcePeace(pKunBoss)
		SceneObject(pKunBoss):destroyObjectFromWorld()
		SceneObject(pKunBoss):destroyObjectFromDatabase()
	end

	self:bossGone()
	return 0
end
