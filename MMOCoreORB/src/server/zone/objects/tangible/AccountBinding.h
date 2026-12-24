/*
 * Account binding: an item can be bound to the game account that won it (Black Market auction lightsabers). The account id
 * lives on the item as Lua string data, so no schema change is needed. A bound item
 *   - can be equipped by any character on that account, but only if the character is a Jedi or Grey Jedi,
 *   - can only be traded to another character on the same account (its template is no-trade for everyone else).
 */

#ifndef ACCOUNTBINDING_H_
#define ACCOUNTBINDING_H_

#include "engine/engine.h"
#include "server/zone/objects/scene/SceneObject.h"
#include "server/zone/objects/tangible/TangibleObject.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/packets/scene/AttributeListMessage.h"

namespace AccountBinding {

	inline const char* key() {
		return "accountBound";
	}

	inline String boundAccount(SceneObject* object) {
		if (object == nullptr || !object->isTangibleObject())
			return "";

		return object->asTangibleObject()->getLuaStringData(key());
	}

	inline bool isBound(SceneObject* object) {
		return !boundAccount(object).isEmpty();
	}

	inline bool isBoundTo(SceneObject* object, CreatureObject* player) {
		if (player == nullptr)
			return false;

		String account = boundAccount(object);

		if (account.isEmpty())
			return false;

		PlayerObject* ghost = player->getPlayerObject();

		return ghost != nullptr && account == String::valueOf(ghost->getAccountID());
	}

	// The Black Market lightsabers. Ones collected before binding existed carry no tag; they get it when their holder logs in.
	inline bool isBlackMarketSaber(SceneObject* object) {
		if (object == nullptr || !object->isWeaponObject() || object->getObjectTemplate() == nullptr)
			return false;

		const String& name = object->getObjectTemplate()->getFullTemplateString();

		return name.contains("sword_lightsaber_adeen") || name.contains("sword_lightsaber_umakk");
	}

	inline void collectUnbound(SceneObject* parent, Vector<ManagedReference<SceneObject*> >& found, int depth = 0) {
		if (parent == nullptr || depth > 8)
			return;

		for (int i = 0; i < parent->getContainerObjectsSize(); ++i) {
			ManagedReference<SceneObject*> child = parent->getContainerObject(i);

			if (child == nullptr)
				continue;

			if (isBlackMarketSaber(child) && !isBound(child))
				found.add(child);

			collectUnbound(child, found, depth + 1);
		}
	}

	// On login: every Black Market saber the character wears, carries or has banked is bound to their account.
	inline int bindExisting(CreatureObject* creature) {
		PlayerObject* ghost = creature->getPlayerObject();

		if (ghost == nullptr)
			return 0;

		Vector<ManagedReference<SceneObject*> > found;

		for (int i = 0; i < creature->getSlottedObjectsSize(); ++i) {
			ManagedReference<SceneObject*> object = creature->getSlottedObject(i);

			if (object == nullptr)
				continue;

			if (isBlackMarketSaber(object) && !isBound(object))
				found.add(object);

			collectUnbound(object, found);
		}

		String account = String::valueOf(ghost->getAccountID());

		for (int i = 0; i < found.size(); ++i) {
			Locker locker(found.get(i), creature);

			found.get(i)->asTangibleObject()->setLuaStringData(key(), account);
		}

		return found.size();
	}

	inline void fillAttributes(AttributeListMessage* alm, SceneObject* object) {
		if (isBound(object))
			alm->insertAttribute("@frostfang_n:account_bound", "Account bound (Jedi and Grey Jedi only)");
	}
}

#endif
