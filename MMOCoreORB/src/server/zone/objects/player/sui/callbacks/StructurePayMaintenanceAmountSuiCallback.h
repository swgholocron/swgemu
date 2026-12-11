/*
 * StructurePayMaintenanceAmountSuiCallback.h
 *
 * Takes the typed maintenance amount and pays it from the source the player picked.
 */

#ifndef STRUCTUREPAYMAINTENANCEAMOUNTSUICALLBACK_H_
#define STRUCTUREPAYMAINTENANCEAMOUNTSUICALLBACK_H_

#include "server/zone/objects/player/sui/SuiCallback.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/structure/StructureObject.h"
#include "server/zone/managers/structure/StructureManager.h"

class StructurePayMaintenanceAmountSuiCallback : public SuiCallback {
	bool fromBank;

public:
	StructurePayMaintenanceAmountSuiCallback(ZoneServer* serv, bool bank) : SuiCallback(serv) {
		fromBank = bank;
	}

	void run(CreatureObject* creature, SuiBox* sui, uint32 eventIndex, Vector<UnicodeString>* args) {
		bool cancelPressed = (eventIndex == 1);

		if (!sui->isInputBox() || cancelPressed || args->size() < 1)
			return;

		ManagedReference<SceneObject*> obj = sui->getUsingObject().get();

		if (obj == nullptr || !obj->isStructureObject()) {
			if (creature != nullptr)
				creature->sendSystemMessage("@player_structure:invalid_target"); // "Your original structure target is no longer valid. Aborting..."
			return;
		}

		int amount = 0;

		try {
			amount = Integer::valueOf(args->get(0).toString());
		} catch (Exception& e) {
			return;
		}

		if (amount <= 0)
			return;

		StructureObject* structure = cast<StructureObject*>(obj.get());

		ManagedReference<Zone*> zone = structure->getZone();

		if (zone == nullptr)
			return;

		//Creature is already locked (done in handleSuiEventNotification in SuiManager).
		Locker _lock(structure, creature);

		StructureManager::instance()->payMaintenance(structure, creature, amount, fromBank);
	}
};

#endif /* STRUCTUREPAYMAINTENANCEAMOUNTSUICALLBACK_H_ */
