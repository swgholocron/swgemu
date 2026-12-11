/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.*/

/*
 * Effects a Jedi Holocron or Sith Holocron leaves on a character (see HolocronStudy.h for the menu that grants them).
 * Kept apart from HolocronStudy.h so combat, visibility and bounty code can check them without pulling in the SUI.
 */

#ifndef HOLOCRONEFFECTS_H_
#define HOLOCRONEFFECTS_H_

#include "server/zone/objects/creature/CreatureObject.h"

namespace HolocronEffects {

	inline uint32 kataDefenseCRC() {
		return STRING_HASHCODE("holocron_kata_defense");
	}

	inline uint32 kataDamageCRC() {
		return STRING_HASHCODE("holocron_kata_damage");
	}

	inline uint32 forceMasteryCRC() {
		return STRING_HASHCODE("holocron_force_mastery");
	}

	inline uint32 shroudCRC() {
		return STRING_HASHCODE("holocron_shroud");
	}

	inline uint32 falseTrailCRC() {
		return STRING_HASHCODE("holocron_false_trail");
	}

	// Squad Leader's Commander's resolve: their Rally and Steady Aim last twice as long.
	inline uint32 commandersResolveCRC() {
		return STRING_HASHCODE("holocron_commanders_resolve");
	}

	inline int commanderDurationMultiplier(CreatureObject* leader) {
		return (leader != nullptr && leader->hasBuff(commandersResolveCRC())) ? 2 : 1;
	}

	// Where a False Trail points bounty hunters, kept on the character as "x y".
	inline const char* falseTrailKey() {
		return "holocronFalseTrail";
	}

	// Force mastery charge: the next Force power is free and twice as strong.
	inline bool hasForceMastery(CreatureObject* creature) {
		return creature != nullptr && creature->isPlayerCreature() && creature->hasBuff(forceMasteryCRC());
	}

	// Spends the charge. The caller holds the creature's lock.
	inline void useForceMastery(CreatureObject* creature) {
		if (!hasForceMastery(creature))
			return;

		creature->removeBuff(forceMasteryCRC());
		creature->sendSystemMessage("The holocron's power surges through you and is spent.");
	}

	// Shroud: no visibility is gained while it lasts.
	inline bool isShrouded(CreatureObject* creature) {
		return creature != nullptr && creature->hasBuff(shroudCRC());
	}

	// False Trail: bounty hunters tracking the character are shown this position instead.
	inline bool getFalseTrail(CreatureObject* creature, Vector3& position) {
		if (creature == nullptr || !creature->hasBuff(falseTrailCRC()))
			return false;

		String data = creature->getLuaStringData(falseTrailKey());
		int space = data.indexOf(" ");

		if (space <= 0)
			return false;

		position.setX(Float::valueOf(data.subString(0, space)));
		position.setY(Float::valueOf(data.subString(space + 1)));
		position.setZ(0);

		return true;
	}
}

#endif /* HOLOCRONEFFECTS_H_ */
