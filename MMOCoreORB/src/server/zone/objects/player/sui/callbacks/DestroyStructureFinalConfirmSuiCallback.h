/*
 * DestroyStructureFinalConfirmSuiCallback.h
 *
 * The last question before a structure is destroyed, redeeded or packed: Yes carries on, No stops it.
 */

#ifndef DESTROYSTRUCTUREFINALCONFIRMSUICALLBACK_H_
#define DESTROYSTRUCTUREFINALCONFIRMSUICALLBACK_H_

#include "server/zone/objects/player/sui/SuiCallback.h"
#include "server/zone/objects/player/sui/messagebox/SuiMessageBox.h"
#include "server/zone/objects/player/sessions/DestroyStructureSession.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/objects/player/sui/SuiWindowType.h"

class DestroyStructureFinalConfirmSuiCallback : public SuiCallback {
public:
	DestroyStructureFinalConfirmSuiCallback(ZoneServer* serv) : SuiCallback(serv) {
	}

	void run(CreatureObject* player, SuiBox* sui, uint32 eventIndex, Vector<UnicodeString>* args) {
		bool cancelPressed = (eventIndex == 1);

		ManagedReference<DestroyStructureSession*> session = player->getActiveSession(SessionFacadeType::DESTROYSTRUCTURE).castTo<DestroyStructureSession*>();

		if (session == nullptr)
			return;

		if (cancelPressed) {
			session->cancelSession();
			return;
		}

		session->destroyStructure();
	}

	// Shows the Yes / No popup. The destroy session stays open until it is answered.
	static void send(CreatureObject* player, ZoneServer* server) {
		ManagedReference<PlayerObject*> ghost = player->getPlayerObject();

		if (ghost == nullptr)
			return;

		ManagedReference<SuiMessageBox*> box = new SuiMessageBox(player, SuiWindowType::STRUCTURE_DESTROY_CODE);
		box->setCallback(new DestroyStructureFinalConfirmSuiCallback(server));
		box->setPromptTitle("Confirm");
		box->setPromptText("Are you sure you want to destroy this structure?");
		box->setOkButton(true, "@yes");
		box->setCancelButton(true, "@no");

		ghost->addSuiBox(box);
		player->sendMessage(box->generateMessage());
	}
};

#endif /* DESTROYSTRUCTUREFINALCONFIRMSUICALLBACK_H_ */
