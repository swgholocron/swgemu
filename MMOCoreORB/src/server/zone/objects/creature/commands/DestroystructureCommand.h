/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.*/

#ifndef DESTROYSTRUCTURECOMMAND_H_
#define DESTROYSTRUCTURECOMMAND_H_

#include "server/zone/objects/scene/SceneObject.h"
#include "server/zone/objects/structure/StructureObject.h"
#include "server/zone/objects/player/sui/messagebox/SuiMessageBox.h"
#include "server/zone/objects/player/sui/SuiWindowType.h"
#include "server/zone/managers/structure/StructureManager.h"
#include "server/zone/objects/player/sessions/DestroyStructureSession.h"
#include "server/zone/objects/tangible/terminal/Terminal.h"
#include "server/zone/managers/gcw/GCWManager.h"
#include "server/zone/objects/tangible/components/CampTerminalMenuComponent.h"

class DestroystructureCommand : public QueueCommand {
public:

	DestroystructureCommand(const String& name, ZoneProcessServer* server)
		: QueueCommand(name, server) {

	}

	int doQueueCommand(CreatureObject* creature, const uint64& target, const UnicodeString& arguments) const {
		if (!checkStateMask(creature))
			return INVALIDSTATE;

		if (!checkInvalidLocomotions(creature))
			return INVALIDLOCOMOTION;

		if (creature->containsActiveSession(SessionFacadeType::DESTROYSTRUCTURE)) {
			creature->sendSystemMessage("@player_structure:pending_destroy"); //You already have an outstanding destroy command for another structure. You must wait for that to expire before attempting a new structure destroy action.
			return GENERALERROR;
		}

		ManagedReference<PlayerManager*> playerManager = server->getPlayerManager();

		uint64 targetid = creature->getTargetID();
		ManagedReference<SceneObject*> obj = playerManager->getInRangeStructureWithAdminRights(creature, targetid);

		if (obj == nullptr || !obj->isStructureObject())
			return INVALIDTARGET;

		StructureObject* structure = cast<StructureObject*>( obj.get());

		ManagedReference<PlayerObject*> ghost = creature->getPlayerObject();

		if (ghost == nullptr)
			return GENERALERROR;

		if (structure->getOwnerObjectID() != creature->getObjectID()) {
			// Only the owner character can destroy (or pack) a structure. Everyone else, other characters on the same
			// account and staff included, gets a popup with an OK button.
			ManagedReference<SuiMessageBox*> notOwnerBox = new SuiMessageBox(creature, SuiWindowType::STRUCTURE_DESTROY_CONFIRM);
			notOwnerBox->setPromptTitle("Destroy Structure");
			notOwnerBox->setPromptText("This action can not be performed. Only the owner can destroy this structure.");
			notOwnerBox->setOkButton(true, "@ok");

			ghost->addSuiBox(notOwnerBox);
			creature->sendMessage(notOwnerBox->generateMessage());

			return INVALIDTARGET;
		}

		if (structure->isGCWBase() && !ghost->isStaff()) {
			ManagedReference<Zone*> zone = creature->getZone();

			if (zone == nullptr)
				return GENERALERROR;

			GCWManager* gcwMan = zone->getGCWManager();

			if (gcwMan == nullptr)
				return GENERALERROR;

			BuildingObject* buildingObject = cast<BuildingObject*>(structure);

			if (buildingObject == nullptr)
				return GENERALERROR;

			if (((structure->getPvpStatusBitmask() & ObjectFlag::OVERT) && gcwMan->isBaseVulnerable(buildingObject)) || (structure->getOwnerCreatureObject() != creature))
				return INVALIDTARGET;
		}

		if (structure->isTurret() || structure->isMinefield() || structure->isScanner()) {
			return INVALIDTARGET;
		}

		if (structure->isCampStructure())
			return disbandCamp(creature, structure);

		String message = structure->getRedeedMessage();
		if(!message.isEmpty()) {
			// A house that can be packed with its contents does not have to be emptied first.
			Locker structureLocker(structure, creature);

			if (!StructureManager::instance()->canPackWithContents(structure)) {
				if (StructureManager::instance()->hasForeignVendors(structure))
					creature->sendSystemMessage("Vendors that belong to other players are in this house. They must pick up their vendors before the house can be packed.");
				else
					creature->sendSystemMessage("@player_structure:" + message);

				return INVALIDTARGET;
			}
		}

		ManagedReference<DestroyStructureSession*> session = new DestroyStructureSession(creature, structure);
		session->initializeSession();

		return SUCCESS;
	}

	int disbandCamp(CreatureObject* creature, StructureObject* structure) const {
		Reference<Terminal*> campTerminal = nullptr;
		SortedVector < ManagedReference<SceneObject*> > *childObjects = structure->getChildObjects();

		for (int i = 0; i < childObjects->size(); ++i) {
			if (childObjects->get(i)->isTerminal()) {
				campTerminal = cast<Terminal*> (childObjects->get(i).get());
				break;
			}
		}

		if (campTerminal == nullptr) {
			return GENERALERROR;
		}

		CampTerminalMenuComponent* campMenu = cast<CampTerminalMenuComponent*>(campTerminal->getObjectMenuComponent());

		if (campMenu == nullptr)
			return GENERALERROR;

		campMenu->disbandCamp(campTerminal, creature);

		return SUCCESS;
	}
};

#endif //DESTROYSTRUCTURECOMMAND_H_
