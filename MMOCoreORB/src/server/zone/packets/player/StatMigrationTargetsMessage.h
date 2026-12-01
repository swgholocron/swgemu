/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.*/

#ifndef STATMIGRATIONTARGETSMESSAGE_H_
#define STATMIGRATIONTARGETSMESSAGE_H_

#include "engine/service/proto/BaseMessage.h"

class StatMigrationTargetsMessage : public BaseMessage {
public:
	StatMigrationTargetsMessage(CreatureObject* creo) : BaseMessage() {
		insertShort(0x09);
		insertInt(0xEFAC38C4);  // CRC

		const DeltaVector<int>* baseHam = creo->getBaseHAM();

		for (int i = 0; i < 9; ++i) {
			insertInt(baseHam->get(i));
		}

		insertInt(0); // Points Remaining

		setCompression(true);
	}

	StatMigrationTargetsMessage(CreatureObject* creo, MigrateStatsSession* stats) {
		insertShort(0x09);
		insertInt(0xEFAC38C4);  // CRC

		// The pool to spend is the species total (staff holding more keep their current total).
		int totalLimit = PlayerCreationManager::instance()->getTotalAttributeLimit(PlayerCreationManager::instance()->getLimitsRace(creo));
		int currentTotal = 0;

		for (int i = 0; i < 9; ++i)
			currentTotal += creo->getBaseHAM(i);

		// Only staff may keep a larger total; the server rejects it for anyone else, so offering it would lock the window.
		auto ghost = creo->getPlayerObject();

		if (currentTotal > totalLimit && ghost != nullptr && ghost->isPrivileged())
			totalLimit = currentTotal;

		for (int i = 0; i < 9; ++i) {
			int val = stats->getAttribtueToModify(i);

			totalLimit -= val;

			insertInt(val);
		}

		insertInt(totalLimit);

		setCompression(true);
	}

};

#endif /*STATMIGRATIONTARGETSMESSAGE_H_*/
