/*
 * FsVillageTravel.h
 *
 * Who may enter the Dathomir village. Shared by the village barrier (FsVillageAreaImplementation::notifyEnter) and the
 * travel terminal / ticket purchase, so the Village Shuttleport is only offered to players the barrier would let in.
 * A player may enter with the Village Elder quest active or completed, in god mode, or when any character on their
 * account has completed the Village Elder quest (account flag set by custom_scripts/screenplays/village_account_access.lua).
 * Entry is the only thing shared; Jedi progression stays per character. No other travel point has this restriction.
 */

#ifndef FSVILLAGETRAVEL_H_
#define FSVILLAGETRAVEL_H_

#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/objects/player/variables/PlayerQuestData.h"
#include "server/zone/managers/director/DirectorManager.h"

class FsVillageTravel {
public:
	static const String& planetName() {
		static const String name = "dathomir";
		return name;
	}

	// Must match the travel point name in bin/scripts/managers/planet/planet_manager.lua.
	static const String& pointName() {
		static const String name = "Village Shuttleport";
		return name;
	}

	static bool isVillagePoint(const String& planet, const String& point) {
		return planet == planetName() && point == pointName();
	}

	// Must match VillageAccountAccess:getKey in custom_scripts/screenplays/village_account_access.lua.
	static String accountKey(PlayerObject* ghost) {
		StringBuffer key;
		key << "VillageAccess:" << ghost->getAccountID();
		return key.toString();
	}

	static bool hasAccountAccess(PlayerObject* ghost) {
		return DirectorManager::instance()->getQuestStatus(accountKey(ghost)) == "1";
	}

	static bool canEnterVillage(CreatureObject* player) {
		if (player == nullptr)
			return false;

		PlayerObject* ghost = player->getPlayerObject();

		if (ghost == nullptr)
			return false;

		if (ghost->hasGodMode())
			return true;

		if (ghost->hasActiveQuestBitSet(PlayerQuestData::FS_VILLAGE_ELDER) || ghost->hasCompletedQuestsBitSet(PlayerQuestData::FS_VILLAGE_ELDER))
			return true;

		return hasAccountAccess(ghost);
	}
};

#endif /* FSVILLAGETRAVEL_H_ */
