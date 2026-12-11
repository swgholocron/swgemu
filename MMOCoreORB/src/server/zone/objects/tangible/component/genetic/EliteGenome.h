/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.*/

/*
 * Elite genome: DNA sampled from the elite DNA creatures (creature templates named elite_dna_*) lets a Bio-Engineer
 * make pets far beyond the normal 18,000 HAM / 645-970 damage ceiling.
 *
 *   DNA sample      tagged "eliteGenome" when it comes from an elite creature (DnaManager::generateSample)
 *   genetic comp.   "eliteGenome" = how many of its five DNA slots were elite (GeneticLabratory); each slot gives a
 *                   fifth of the bonus: a perfect all-elite pet has 225,000 health/action/mind and 1,350-4,500
 *                   damage. "eliteArmor" = the armor rolled for it (2 medium, 3 heavy; luck helps)
 *   pet deed / pet  carry the slot count; only Master Creature Handlers and Grey Jedi Grand Masters can tame, call
 *                   or command them, they hit players and players' pets for half damage, and lose twice the vitality
 *                   when they die
 */

#ifndef ELITEGENOME_H_
#define ELITEGENOME_H_

#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/creature/ai/AiAgent.h"
#include "server/zone/objects/tangible/TangibleObject.h"
#include "server/zone/objects/tangible/deed/pet/PetDeed.h"

namespace EliteGenome {

	inline const char* key() {
		return "eliteGenome";
	}

	inline const char* armorKey() {
		return "eliteArmor";
	}

	inline const char* templatePrefix() {
		return "elite_dna_";
	}

	const int SLOTS = 5;

	// A perfect all-elite pet: 12.5 times the normal 18,000 HAM, and power 1000 gives 1,350 - 4,500 damage.
	const float HAM_MULTIPLIER = 12.5f;
	const float ELITE_MIN_DAMAGE_PER_POWER = 1.35f;
	const float ELITE_MAX_DAMAGE_PER_POWER = 4.5f;

	const float PVP_DAMAGE_MULTIPLIER = 0.5f;
	const int DEATH_VITALITY_MULTIPLIER = 2;

	// Armor roll when the genetic component is made (per mille): base chance plus the crafter's luck.
	const int MEDIUM_BASE = 150;
	const int MEDIUM_PER_LUCK = 1;
	const int MEDIUM_MAX = 350;
	const int HEAVY_BASE = 30;
	const int HEAVY_PER_LUCK_X100 = 30;
	const int HEAVY_MAX = 80;

	inline int eliteSlots(TangibleObject* object) {
		if (object == nullptr)
			return 0;

		String value = object->getLuaStringData(key());

		if (value.isEmpty())
			return 0;

		int slots = Integer::valueOf(value);

		return slots < 0 ? 0 : (slots > SLOTS ? SLOTS : slots);
	}

	inline bool isElite(TangibleObject* object) {
		return eliteSlots(object) > 0;
	}

	// A creature pet's elite slots, from the deed it was tamed from.
	inline int petSlots(AiAgent* pet) {
		if (pet == nullptr)
			return 0;

		PetDeed* deed = pet->getPetDeed();

		return deed != nullptr ? eliteSlots(deed) : 0;
	}

	inline bool isElitePet(AiAgent* pet) {
		return petSlots(pet) > 0;
	}

	// Sampling an elite genome pet deed: a Master Bio-Engineer can sample one up to level 350, as with creatures.
	inline bool canSampleDeed(CreatureObject* player, int deedLevel) {
		return player != nullptr && player->hasSkill("outdoors_bio_engineer_master") && deedLevel <= 350;
	}

	inline bool canControl(CreatureObject* player) {
		return player != nullptr && (player->hasSkill("outdoors_creaturehandler_master") || player->hasSkill("force_rank_gray_master"));
	}

	inline const char* cannotControlMessage() {
		return "Only a Master Creature Handler or a Grey Jedi Grand Master can control a pet with an elite genome.";
	}

	// 1 light, 2 medium, 3 heavy.
	inline int rollArmor(CreatureObject* crafter, int slots) {
		if (slots <= 0)
			return 0;

		int luck = crafter != nullptr ? crafter->getSkillMod("luck") + crafter->getSkillMod("force_luck") : 0;

		if (luck < 0)
			luck = 0;

		int heavy = HEAVY_BASE + (luck * HEAVY_PER_LUCK_X100) / 100;
		int medium = MEDIUM_BASE + luck * MEDIUM_PER_LUCK;

		heavy = (heavy > HEAVY_MAX ? HEAVY_MAX : heavy) * slots / SLOTS;
		medium = (medium > MEDIUM_MAX ? MEDIUM_MAX : medium) * slots / SLOTS;

		int roll = System::random(999);

		if (roll < heavy)
			return 3;

		if (roll < heavy + medium)
			return 2;

		return 1;
	}
}

#endif /* ELITEGENOME_H_ */
