/*
 * Group synergy (Core3.CustomGroupSynergy): a party with different roles fights better together.
 *
 * Every member is placed in ONE role by their professions, first match wins:
 *   Healer    medic, Jedi healing discipline
 *   Jedi      lightsaber / Jedi disciplines
 *   Support   entertainer, scout / ranger, creature handler
 *   Vanguard  brawler and melee, commando, Jedi defender discipline
 *   Gunner    marksman, ranged weapons, bounty hunter, smuggler, spy, officer
 * Roles present among grouped members within RANGE metres (alive) give the whole group a bonus to damage dealt AND a
 * reduction to damage taken, against creatures only (never players):
 *   2 roles 2%, 3 roles 4%, 4 roles 6%, all 5 roles 8%.
 */

#ifndef GROUPSYNERGY_H_
#define GROUPSYNERGY_H_

#include "conf/ConfigManager.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/group/GroupObject.h"

namespace GroupSynergy {

	enum Role { NONE = 0, HEALER = 1, JEDI = 2, SUPPORT = 3, VANGUARD = 4, GUNNER = 5, ROLES = 5 };

	const float RANGE = 80.0f;
	const int BONUS_PERCENT[6] = { 0, 0, 2, 4, 6, 8 };
	const int NOTICE_SECONDS = 60;

	inline bool enabled() {
		auto config = ConfigManager::instance();

		return config->getBool("Core3.CustomContentEnabled", true) && config->getBool("Core3.CustomGroupSynergy", false);
	}

	inline const char* roleName(int role) {
		switch (role) {
		case HEALER: return "Healer";
		case JEDI: return "Jedi";
		case SUPPORT: return "Support";
		case VANGUARD: return "Vanguard";
		case GUNNER: return "Gunner";
		}

		return "none";
	}

	inline bool hasAny(CreatureObject* player, const char* const* skills, int count) {
		for (int i = 0; i < count; i++) {
			if (player->hasSkill(skills[i]))
				return true;
		}

		return false;
	}

	inline int roleOf(CreatureObject* player) {
		static const char* const healer[] = { "science_medic_novice", "force_discipline_healing_novice" };
		static const char* const jedi[] = { "force_discipline_light_saber_novice", "force_discipline_powers_novice", "force_discipline_enhancements_novice", "force_title_jedi_rank_01" };
		static const char* const support[] = { "social_entertainer_novice", "outdoors_scout_novice", "outdoors_creaturehandler_novice" };
		static const char* const vanguard[] = { "combat_brawler_novice", "combat_commando_novice", "force_discipline_defender_novice" };
		static const char* const gunner[] = { "combat_marksman_novice", "combat_rifleman_novice", "combat_pistol_novice", "combat_carbine_novice", "combat_bountyhunter_novice",
			"combat_smuggler_novice", "combat_spy_novice", "combat_officer_novice" };

		if (player == nullptr)
			return NONE;

		if (hasAny(player, healer, 2))
			return HEALER;

		if (hasAny(player, jedi, 4))
			return JEDI;

		if (hasAny(player, support, 3))
			return SUPPORT;

		if (hasAny(player, vanguard, 3))
			return VANGUARD;

		if (hasAny(player, gunner, 8))
			return GUNNER;

		return NONE;
	}

	// How many different roles stand with `player` (counting them), and a text list of them
	inline int rolesNear(CreatureObject* player, String* names = nullptr) {
		if (player == nullptr || !player->isPlayerCreature() || !player->isGrouped())
			return 0;

		ManagedReference<GroupObject*> group = player->getGroup();

		if (group == nullptr)
			return 0;

		bool present[ROLES + 1] = { false, false, false, false, false, false };

		for (int i = 0; i < group->getGroupSize(); i++) {
			ManagedReference<CreatureObject*> member = group->getGroupMember(i);

			if (member == nullptr || !member->isPlayerCreature() || member->isDead() || member->isIncapacitated())
				continue;

			if (member != player && !member->isInRange(player, RANGE))
				continue;

			int role = roleOf(member);

			if (role != NONE)
				present[role] = true;
		}

		int count = 0;

		for (int role = 1; role <= ROLES; role++) {
			if (present[role]) {
				count++;

				if (names != nullptr)
					*names += (names->isEmpty() ? "" : ", ") + String(roleName(role));
			}
		}

		return count;
	}

	inline int bonusPercent(CreatureObject* player) {
		if (!enabled())
			return 0;

		return BONUS_PERCENT[rolesNear(player)];
	}

	// Tell the player (at most once a minute per level) what their group's mix is giving them
	inline void notify(CreatureObject* player, int percent, const String& names) {
		if (percent <= 0 || player == nullptr)
			return;

		String last = player->getLuaStringData("synergyNotice");
		uint64 now = Time().getTime();
		String level = String::valueOf(percent);

		if (!last.isEmpty()) {
			int split = last.indexOf(':');

			if (split > 0 && last.subString(0, split) == level && now - Long::valueOf(last.subString(split + 1)) < NOTICE_SECONDS)
				return;
		}

		player->setLuaStringData("synergyNotice", level + ":" + String::valueOf(now));
		player->sendSystemMessage("Group synergy (" + names + "): " + level + "% more damage dealt and " + level + "% less damage taken against creatures.");
	}

	// Damage multiplier for a hit by `attacker` on `defender` (one of them a player, the other a creature)
	inline float damageMultiplier(CreatureObject* attacker, CreatureObject* defender) {
		if (attacker == nullptr || defender == nullptr || !enabled())
			return 1.0f;

		if (attacker->isPlayerCreature() && defender->isAiAgent() && !defender->isPet()) {
			String names;
			int roles = rolesNear(attacker, &names);
			int percent = BONUS_PERCENT[roles];

			if (percent > 0) {
				notify(attacker, percent, names);

				return 1.0f + percent / 100.0f;
			}
		} else if (defender->isPlayerCreature() && attacker->isAiAgent() && !attacker->isPet()) {
			String names;
			int roles = rolesNear(defender, &names);
			int percent = BONUS_PERCENT[roles];

			if (percent > 0) {
				notify(defender, percent, names);

				return 1.0f - percent / 100.0f;
			}
		}

		return 1.0f;
	}
}

#endif /* GROUPSYNERGY_H_ */
