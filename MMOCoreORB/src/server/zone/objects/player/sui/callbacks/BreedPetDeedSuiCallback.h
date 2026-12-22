/*
 * Elite breeding: the Master Bio-Engineer picked the partner for an elite pet deed.
 */

#ifndef BREEDPETDEEDSUICALLBACK_H_
#define BREEDPETDEEDSUICALLBACK_H_

#include "server/zone/objects/player/sui/SuiCallback.h"
#include "server/zone/objects/player/sui/listbox/SuiListBox.h"
#include "server/zone/objects/tangible/deed/pet/PetDeed.h"

class BreedPetDeedSuiCallback : public SuiCallback {
public:
	BreedPetDeedSuiCallback(ZoneServer* server) : SuiCallback(server) {
	}

	void run(CreatureObject* creature, SuiBox* sui, uint32 eventIndex, Vector<UnicodeString>* args) {
		bool cancelPressed = (eventIndex == 1);

		if (cancelPressed || !sui->isListBox() || args->size() < 1)
			return;

		SuiListBox* listBox = cast<SuiListBox*>(sui);

		if (listBox == nullptr)
			return;

		int index = Integer::valueOf(args->get(0).toString());

		if (index < 0 || index >= listBox->getMenuSize())
			return;

		ManagedReference<SceneObject*> using_ = sui->getUsingObject().get();
		ManagedReference<SceneObject*> partner = server->getObject(listBox->getMenuObjectID(index));

		if (using_ == nullptr || partner == nullptr || !using_->isTangibleObject() || partner->getGameObjectType() != SceneObjectType::PETDEED
			|| using_->getGameObjectType() != SceneObjectType::PETDEED)
			return;

		PetDeed* deed = cast<PetDeed*>(using_.get());
		PetDeed* mate = cast<PetDeed*>(partner.get());

		if (deed == nullptr || mate == nullptr)
			return;

		deed->breedWith(creature, mate);
	}
};

#endif /* BREEDPETDEEDSUICALLBACK_H_ */
