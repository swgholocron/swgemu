/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.*/

#ifndef REQUESTSTATMIGRATIONDATACOMMAND_H_
#define REQUESTSTATMIGRATIONDATACOMMAND_H_

#include "server/zone/objects/player/sessions/MigrateStatsSession.h"
#include "server/zone/packets/player/StatMigrationTargetsMessage.h"
#include "server/zone/managers/player/creation/PlayerCreationManager.h"

class RequestStatMigrationDataCommand : public QueueCommand {
public:

	RequestStatMigrationDataCommand(const String& name, ZoneProcessServer* server)
		: QueueCommand(name, server) {

	}

	// Moves values to the nearest layout inside the species limits that spends exactly the species total. A character
	// whose stats are outside the limits (e.g. made before their species bonuses changed) would otherwise open a stat
	// migration window that can't be submitted. Returns false (values untouched) if no such layout exists.
	static bool fitToSpeciesLimits(CreatureObject* creature, int values[9]) {
		auto creationManager = PlayerCreationManager::instance();
		String species = PlayerCreationManager::instance()->getLimitsRace(creature);

		int fitted[9], mins[9], maxs[9];
		int total = creationManager->getTotalAttributeLimit(species);
		int sum = 0;

		for (int i = 0; i < 9; ++i) {
			mins[i] = creationManager->getMinimumAttributeLimit(species, i);
			maxs[i] = creationManager->getMaximumAttributeLimit(species, i);
			fitted[i] = Math::max(mins[i], Math::min(maxs[i], values[i]));
			sum += fitted[i];
		}

		for (int i = 0; i < 9 && sum != total; ++i) {
			if (sum < total) {
				int add = Math::min(total - sum, maxs[i] - fitted[i]);
				fitted[i] += add;
				sum += add;
			} else {
				int remove = Math::min(sum - total, fitted[i] - mins[i]);
				fitted[i] -= remove;
				sum -= remove;
			}
		}

		if (sum != total)
			return false;

		for (int i = 0; i < 9; ++i)
			values[i] = fitted[i];

		return true;
	}

	int doQueueCommand(CreatureObject* creature, const uint64& target, const UnicodeString& arguments) const {

		if (!checkStateMask(creature))
			return INVALIDSTATE;

		if (!checkInvalidLocomotions(creature))
			return INVALIDLOCOMOTION;

		ManagedReference<Facade*> facade = creature->getActiveSession(SessionFacadeType::MIGRATESTATS);
		ManagedReference<MigrateStatsSession*> session = dynamic_cast<MigrateStatsSession*>(facade.get());

		if (session == nullptr) {
			session = new MigrateStatsSession(creature);

			const DeltaVector<int>* baseHam = creature->getBaseHAM();
			int values[9];
			bool fitted = false;

			for (int i = 0; i < 9; ++i)
				values[i] = baseHam->get(i);

			// Staff keep their own stats; everyone else starts from a layout the window will accept.
			auto ghost = creature->getPlayerObject();

			if (ghost != nullptr && !ghost->isPrivileged()) {
				int before[9];

				for (int i = 0; i < 9; ++i)
					before[i] = values[i];

				if (fitToSpeciesLimits(creature, values)) {
					for (int i = 0; i < 9 && !fitted; ++i)
						fitted = values[i] != before[i];
				}
			}

			for (int i = 0; i < 9; ++i) {
				session->setAttributeToModify(i, values[i]);
			}

			creature->addActiveSession(SessionFacadeType::MIGRATESTATS, session);

			if (fitted) {
				creature->sendSystemMessage("Your stats were outside your species' limits, so the stat migration window starts from the nearest valid layout. Adjust it and accept to apply.");

				StatMigrationTargetsMessage* smtm = new StatMigrationTargetsMessage(creature, session);
				creature->sendMessage(smtm);
			} else {
				StatMigrationTargetsMessage* smtm = new StatMigrationTargetsMessage(creature);
				creature->sendMessage(smtm);
			}
		} else {
			StatMigrationTargetsMessage* smtm = new StatMigrationTargetsMessage(creature, session);
			creature->sendMessage(smtm);
		}

		return SUCCESS;
	}

};

#endif //REQUESTSTATMIGRATIONDATACOMMAND_H_
