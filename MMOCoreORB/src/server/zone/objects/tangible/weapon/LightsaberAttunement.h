/*
 * Lightsaber attunement (Core3.CustomSaberAttunement): a lightsaber learns its wielder from how they fight.
 *
 * Bonding   the first kill a player makes with an unbonded lightsaber (not a training saber) bonds it to them. A bonded
 *           saber can't be traded, and only its owner gets its traits.
 * Points    a kill of a level 50+ creature earns points toward every kind it qualifies for:
 *             Edge     the target wore medium or heavy armor
 *             Flow     the wielder was fighting three or more enemies at once
 *             Resolve  the target was a dark side / Dark Jedi foe
 * Tiers     150 / 500 / 1200 points of one kind make tier I / II / III. A saber has only three tier-ups in all, taken
 *           in the order they are earned, so no saber becomes everything. Bonus per tier: 3% / 6% / 10%.
 * Traits    Edge: damage against armored creatures. Flow: attack speed. Resolve: damage against dark side foes.
 *           Only against creatures (never players).
 * Data      lives on the weapon as Lua string data, so it needs no schema change.
 */

#ifndef LIGHTSABERATTUNEMENT_H_
#define LIGHTSABERATTUNEMENT_H_

#include "conf/ConfigManager.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/creature/ai/AiAgent.h"
#include "server/zone/objects/tangible/weapon/WeaponObject.h"

namespace LightsaberAttunement {

	enum Kind { EDGE = 0, FLOW = 1, RESOLVE = 2, KINDS = 3 };

	const int MIN_VICTIM_LEVEL = 50;
	const int MAX_TIER_UPS = 3;
	const int FLOW_ENEMIES = 3;
	const int THRESHOLDS[3] = { 150, 500, 1200 };
	const int BONUS_PERCENT[4] = { 0, 3, 6, 10 };

	inline bool enabled() {
		auto config = ConfigManager::instance();

		return config->getBool("Core3.CustomContentEnabled", true) && config->getBool("Core3.CustomSaberAttunement", false);
	}

	inline const char* kindName(int kind) {
		return kind == EDGE ? "Edge" : (kind == FLOW ? "Flow" : "Resolve");
	}

	inline String pointsKey(int kind) {
		return String("attunePoints") + kindName(kind);
	}

	inline String tierKey(int kind) {
		return String("attuneTier") + kindName(kind);
	}

	inline const char* ownerKey() {
		return "attuneOwner";
	}

	inline const char* killsKey() {
		return "attuneKills";
	}

	inline const char* ownerNameKey() {
		return "attuneOwnerName";
	}

	inline int number(WeaponObject* weapon, const String& key) {
		String value = weapon->getLuaStringData(key);

		return value.isEmpty() ? 0 : Integer::valueOf(value);
	}

	inline int points(WeaponObject* weapon, int kind) {
		return weapon == nullptr ? 0 : number(weapon, pointsKey(kind));
	}

	inline int tier(WeaponObject* weapon, int kind) {
		return weapon == nullptr ? 0 : number(weapon, tierKey(kind));
	}

	inline int tierUps(WeaponObject* weapon) {
		int total = 0;

		for (int kind = 0; kind < KINDS; kind++)
			total += tier(weapon, kind);

		return total;
	}

	inline bool isCandidate(WeaponObject* weapon) {
		if (weapon == nullptr || !weapon->isJediWeapon())
			return false;

		String name = weapon->getObjectTemplate() != nullptr ? weapon->getObjectTemplate()->getFullTemplateString() : "";

		return !name.contains("training");
	}

	inline bool isBondedTo(WeaponObject* weapon, CreatureObject* player) {
		if (weapon == nullptr || player == nullptr)
			return false;

		String owner = weapon->getLuaStringData(ownerKey());

		return !owner.isEmpty() && owner == String::valueOf(player->getObjectID());
	}

	inline bool isDarkFoe(AiAgent* agent) {
		String faction = agent->getFactionString();
		String group = agent->getSocialGroup();

		return faction == "dark_jedi" || group == "dark_jedi" || group == "darkside";
	}

	inline bool isArmored(AiAgent* agent) {
		return agent->getArmor() >= 2;
	}

	// Damage multiplier for a hit by `attacker` with `weapon` on `defender`
	inline float damageMultiplier(CreatureObject* attacker, WeaponObject* weapon, CreatureObject* defender) {
		if (!isBondedTo(weapon, attacker) || defender == nullptr || !defender->isAiAgent() || !enabled())
			return 1.0f;

		AiAgent* agent = defender->asAiAgent();

		if (agent == nullptr || agent->isPet())
			return 1.0f;

		int percent = 0;

		if (isArmored(agent))
			percent += BONUS_PERCENT[tier(weapon, EDGE)];

		if (isDarkFoe(agent))
			percent += BONUS_PERCENT[tier(weapon, RESOLVE)];

		return 1.0f + percent / 100.0f;
	}

	// Fraction taken off the weapon's attack time
	inline float speedBonus(CreatureObject* attacker, WeaponObject* weapon) {
		if (!isBondedTo(weapon, attacker) || !enabled())
			return 0.0f;

		return BONUS_PERCENT[tier(weapon, FLOW)] / 100.0f;
	}

	// The attacker's weapon after a kill: bonds it, adds points, grants tier-ups. The caller holds the killer's lock.
	inline void recordKill(CreatureObject* killer, AiAgent* victim) {
		if (killer == nullptr || victim == nullptr || !killer->isPlayerCreature() || !enabled())
			return;

		ManagedReference<WeaponObject*> weapon = killer->getWeapon();

		if (!isCandidate(weapon) || victim->isPet() || victim->getLevel() < MIN_VICTIM_LEVEL)
			return;

		Locker weaponLocker(weapon, killer);

		String owner = weapon->getLuaStringData(ownerKey());

		if (owner.isEmpty()) {
			weapon->setLuaStringData(ownerKey(), String::valueOf(killer->getObjectID()));
			weapon->setLuaStringData(ownerNameKey(), killer->getFirstName());
			weapon->setForceNoTrade(true);
			killer->sendSystemMessage("Your lightsaber bonds to you. It will learn from how you fight, and can no longer be traded.");
		} else if (owner != String::valueOf(killer->getObjectID())) {
			return;
		}

		weapon->setLuaStringData(killsKey(), String::valueOf(number(weapon, killsKey()) + 1));

		bool earned[KINDS] = { isArmored(victim), killer->getDefenderList()->size() >= FLOW_ENEMIES, isDarkFoe(victim) };

		for (int kind = 0; kind < KINDS; kind++) {
			if (!earned[kind])
				continue;

			int total = points(weapon, kind) + 1;

			weapon->setLuaStringData(pointsKey(kind), String::valueOf(total));

			int current = tier(weapon, kind);

			if (current < 3 && total >= THRESHOLDS[current] && tierUps(weapon) < MAX_TIER_UPS) {
				weapon->setLuaStringData(tierKey(kind), String::valueOf(current + 1));

				String roman = current == 0 ? "I" : (current == 1 ? "II" : "III");

				killer->sendSystemMessage(String("Your lightsaber has attuned: ") + kindName(kind) + " " + roman + " (" + String::valueOf(BONUS_PERCENT[current + 1])
					+ "%)." + (tierUps(weapon) >= MAX_TIER_UPS ? " It has learned all it can." : ""));
			}
		}
	}

	// The weapon's attribute lines
	inline void fillAttributes(AttributeListMessage* alm, WeaponObject* weapon) {
		if (weapon == nullptr || weapon->getLuaStringData(ownerKey()).isEmpty())
			return;

		String line = "Bonded to " + weapon->getLuaStringData(ownerNameKey()) + ", " + String::valueOf(number(weapon, killsKey())) + " kills";

		alm->insertAttribute("Attunement", line);

		for (int kind = 0; kind < KINDS; kind++) {
			int t = tier(weapon, kind);
			String roman = t == 1 ? "I" : (t == 2 ? "II" : "III");
			String text = t > 0 ? (roman + " (" + String::valueOf(BONUS_PERCENT[t]) + "%)") : String("none yet");

			alm->insertAttribute(String("Attune ") + kindName(kind), text + ", " + String::valueOf(points(weapon, kind)) + " points");
		}
	}
}

#endif /* LIGHTSABERATTUNEMENT_H_ */
