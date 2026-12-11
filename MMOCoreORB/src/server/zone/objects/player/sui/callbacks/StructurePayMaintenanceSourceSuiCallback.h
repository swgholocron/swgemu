/*
 * StructurePayMaintenanceSourceSuiCallback.h
 *
 * Lets the player choose if the maintenance payment comes from cash or from the bank.
 */

#ifndef STRUCTUREPAYMAINTENANCESOURCESUICALLBACK_H_
#define STRUCTUREPAYMAINTENANCESOURCESUICALLBACK_H_

#include "server/zone/objects/player/sui/SuiCallback.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/structure/StructureObject.h"
#include "server/zone/managers/structure/StructureManager.h"

class StructurePayMaintenanceSourceSuiCallback : public SuiCallback {
public:
	StructurePayMaintenanceSourceSuiCallback(ZoneServer* serv) : SuiCallback(serv) {
	}

	void run(CreatureObject* creature, SuiBox* sui, uint32 eventIndex, Vector<UnicodeString>* args) {
		bool cancelPressed = (eventIndex == 1);

		if (!sui->isListBox() || cancelPressed || args->size() < 1)
			return;

		ManagedReference<SceneObject*> obj = sui->getUsingObject().get();

		if (creature == nullptr)
			return;

		if (obj == nullptr || !obj->isStructureObject()) {
			creature->sendSystemMessage("@player_structure:invalid_target"); // "Your original structure target is no longer valid. Aborting..."
			return;
		}

		int index = -1;

		try {
			index = Integer::valueOf(args->get(0).toString());
		} catch (Exception& e) {
			return;
		}

		// 0 = Cash, 1 = Bank
		if (index < 0 || index > 1)
			return;

		StructureObject* structure = cast<StructureObject*>(obj.get());

		ManagedReference<Zone*> zone = structure->getZone();

		if (zone == nullptr)
			return;

		//Creature is already locked (done in handleSuiEventNotification in SuiManager).
		Locker _lock(structure, creature);

		StructureManager::instance()->promptPayMaintenanceAmount(structure, creature, index == 1);
	}
};

#endif /* STRUCTUREPAYMAINTENANCESOURCESUICALLBACK_H_ */
