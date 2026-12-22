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

	const float PVP_DAMAGE_MULTIPLIER = 0.1f;
	const float PVP_MAX_HIT_FRACTION = 0.03f;
	const int DEATH_VITALITY_MULTIPLIER = 2;

	// Armor roll when the genetic component is made (per mille): base chance plus the crafter's luck.
	const int MEDIUM_BASE = 150;
	const int MEDIUM_PER_LUCK = 1;
	const int MEDIUM_MAX = 350;
	const int HEAVY_BASE = 30;
	const int HEAVY_PER_LUCK_X100 = 30;
	const int HEAVY_MAX = 80;

	// Elite pets are made to fight level 300 creatures, so they are not held to the normal pet limits:
	//  - armor: the rating comes from the best of the five DNA samples (or the lab roll, if higher), and no resistance
	//    is left at zero or vulnerable: every resistance has a floor by armor rating, scaled by how many slots are elite
	//  - accuracy: level 300 creatures hit with 19 - 30 (accuracy 1900 - 3000), a normal pet with about 0.9, so an elite
	//    pet's chance to hit moves towards 5.0 (accuracy 500, which hits any defender) by the elite share
	//  - poison and disease: always roll their chance, three times the potency and twice the strength when perfect
	const int RESIST_FLOOR_LIGHT = 25;
	const int RESIST_FLOOR_MEDIUM = 40;
	const int RESIST_FLOOR_HEAVY = 55;
	const float ELITE_HIT = 5.0f;
	const float DOT_POTENCY_MULTIPLIER = 3.0f;
	const float DOT_STRENGTH_MULTIPLIER = 2.0f;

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

	// The lowest value an elite pet's resistance can have (percent), by armor rating and elite slots.
	inline int resistFloor(int armorRating, int slots) {
		if (slots <= 0)
			return 0;

		int full = armorRating >= 3 ? RESIST_FLOOR_HEAVY : (armorRating == 2 ? RESIST_FLOOR_MEDIUM : RESIST_FLOOR_LIGHT);

		return full * (slots > SLOTS ? SLOTS : slots) / SLOTS;
	}

	// An elite pet's chance to hit (the number the combat code multiplies by 100 for accuracy), given its crafted one.
	inline float eliteHitChance(int slots, float base) {
		if (slots <= 0 || base >= ELITE_HIT)
			return base;

		return base + (ELITE_HIT - base) * (slots > SLOTS ? SLOTS : slots) / float(SLOTS);
	}

	// 1.0 for a normal pet, up to the full multiplier for a perfect elite pet.
	inline float eliteScale(int slots, float full) {
		if (slots <= 0)
			return 1.f;

		return 1.f + (full - 1.f) * (slots > SLOTS ? SLOTS : slots) / float(SLOTS);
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

	// ---- Elite breeding lineages (Core3.CustomEliteBreeding) ----
	// A Master Bio-Engineer can breed two elite pet deeds: the deed it is used on becomes the offspring (that deed's species),
	// the partner is used up. Each generation is 3% stronger than the better parent, with a chance of a mutation, and the
	// deed keeps its lineage (generation, mutations, who bred it).
	const int BREED_COST_CREDITS = 500000;
	const int MAX_GENERATION = 10;
	const int GENERATION_BONUS_PERCENT = 3;
	const int MUTATION_CHANCE_PERCENT = 15;
	const int MUTATION_BONUS_PERCENT = 10;

	inline const char* generationKey() {
		return "lineageGeneration";
	}

	inline const char* mutationsKey() {
		return "lineageMutations";
	}

	inline const char* breederKey() {
		return "lineageBreeder";
	}

	inline int numberData(TangibleObject* object, const char* name) {
		if (object == nullptr)
			return 0;

		String value = object->getLuaStringData(name);

		return value.isEmpty() ? 0 : Integer::valueOf(value);
	}

	inline int generation(TangibleObject* object) {
		return numberData(object, generationKey());
	}

	inline bool canBreed(CreatureObject* player) {
		return player != nullptr && player->hasSkill("outdoors_bio_engineer_master");
	}
}

#endif /* ELITEGENOME_H_ */
