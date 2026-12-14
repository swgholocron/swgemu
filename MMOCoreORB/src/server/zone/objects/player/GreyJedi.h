/*
 * GreyJedi.h
 *
 * Helpers for Grey Jedi, who learn the combat_jedi_* and force_rank_gray_* skills instead of going through
 * the village / Padawan path. They get the same starter kit and the same lightsaber crystal tuning as a
 * regular Jedi.
 */

#ifndef GREYJEDI_H_
#define GREYJEDI_H_

#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/creature/variables/Skill.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/managers/crafting/schematicmap/SchematicMap.h"
#include "server/zone/managers/skill/SkillManager.h"
#include "server/zone/ZoneServer.h"

namespace GreyJedi {

	// First skill of the Grey Jedi path.
	inline const char* firstSkill() {
		return "combat_jedi_novice";
	}

	// True for the skill boxes of the Grey Jedi path.
	inline bool isGreyJediSkillName(const String& name) {
		return name.beginsWith("combat_jedi") || name.beginsWith("force_rank_gray");
	}

	// True when the character has any Grey Jedi skill.
	inline bool hasGreyJediSkill(CreatureObject* creature) {
		if (creature == nullptr)
			return false;

		const SkillList* list = creature->getSkillList();

		for (int i = 0; i < list->size(); ++i) {
			Skill* skill = list->get(i);

			if (skill == nullptr)
				continue;

			const String& name = skill->getSkillName();

			if (isGreyJediSkillName(name))
				return true;
		}

		return false;
	}

	// Regular Jedi (Padawan or better) and Grey Jedi may tune lightsaber crystals and pearls.
	inline bool canTuneCrystals(CreatureObject* creature) {
		return creature->hasSkill("force_title_jedi_rank_01") || hasGreyJediSkill(creature);
	}

	// Last skill of the Grey Jedi path.
	inline const char* masterSkill() {
		return "force_rank_gray_master";
	}

	// True when the character has any Jedi-tree skill requirement that a Grey Jedi stands in for.
	inline bool isJediSkillName(const String& name) {
		return name.beginsWith("force_title_jedi") || name.beginsWith("force_rank_") || name.beginsWith("jedi_") || name.beginsWith("combat_jedi") || name.beginsWith("force_sensitive") || name.beginsWith("force_discipline");
	}

	// A Grey Jedi may use or wear anything a Jedi can: if an item asks for any Jedi skill, a Grey Jedi qualifies.
	inline bool meetsJediRequirement(CreatureObject* creature, const Vector<String>& skillsRequired) {
		if (!hasGreyJediSkill(creature))
			return false;

		for (int i = 0; i < skillsRequired.size(); ++i) {
			if (isJediSkillName(skillsRequired.get(i)))
				return true;
		}

		return false;
	}

	// Searches everything below an object (inventory, bank, bags) for an item made from the template CRC.
	// Returns its object ID, or 0.
	inline uint64 findTemplate(SceneObject* parent, uint32 crc, int depth = 0) {
		if (parent == nullptr || depth > 8)
			return 0;

		for (int i = 0; i < parent->getContainerObjectsSize(); ++i) {
			ManagedReference<SceneObject*> child = parent->getContainerObject(i);

			if (child == nullptr)
				continue;

			if (child->getServerObjectCRC() == crc)
				return child->getObjectID();

			uint64 found = findTemplate(child, crc, depth + 1);

			if (found != 0)
				return found;
		}

		return 0;
	}

	// Object ID of the item made from the template that the character wears, carries or has banked, or 0.
	inline uint64 findTemplate(CreatureObject* creature, uint32 crc) {
		for (int i = 0; i < creature->getSlottedObjectsSize(); ++i) {
			ManagedReference<SceneObject*> object = creature->getSlottedObject(i);

			if (object == nullptr)
				continue;

			if (object->getServerObjectCRC() == crc)
				return object->getObjectID();

			uint64 found = findTemplate(object.get(), crc);

			if (found != 0)
				return found;
		}

		return 0;
	}

	// Creates the robe in the inventory unless the character already has one. The robe given is recorded on the
	// character (by object ID), so it is not given again for as long as that robe still exists anywhere, even if it
	// has been moved somewhere the search above does not reach. If the recorded robe is gone (destroyed or deleted)
	// a new one is created.
	inline void giveRobeIfMissing(CreatureObject* creature, PlayerObject* ghost, const String& robePath) {
		uint32 crc = robePath.hashCode();
		String recordKey = "robe_" + String::valueOf(crc);

		String recorded = ghost->getScreenPlayData("GreyJedi", recordKey);

		if (!recorded.isEmpty()) {
			uint64 recordedID = UnsignedLong::valueOf(recorded);

			if (recordedID != 0 && creature->getZoneServer()->getObject(recordedID) != nullptr)
				return;
		}

		uint64 owned = findTemplate(creature, crc);

		if (owned != 0) {
			ghost->setScreenPlayData("GreyJedi", recordKey, String::valueOf(owned));
			return;
		}

		ManagedReference<SceneObject*> inventory = creature->getSlottedObject("inventory");

		if (inventory == nullptr || inventory->isContainerFullRecursive()) {
			creature->sendSystemMessage("@jedi_spam:inventory_full_jedi_robe"); // retried on the next login
			return;
		}

		ManagedReference<SceneObject*> robe = creature->getZoneServer()->createObject(crc, 2);

		if (robe == nullptr)
			return;

		Locker robeLocker(robe, creature);

		if (!inventory->transferObject(robe, -1, true)) {
			robe->destroyObjectFromDatabase(true);
			return;
		}

		inventory->broadcastObject(robe, true);

		ghost->setScreenPlayData("GreyJedi", recordKey, String::valueOf(robe->getObjectID()));
	}

	// Adds the (lower-cased) abilities of the skill and of every box below it in the skill tree.
	inline void collectTreeAbilities(const Skill* skill, SortedVector<String>& abilities, int depth = 0) {
		if (skill == nullptr || depth > 8)
			return;

		const Vector<String>* granted = skill->getAbilities();

		for (int i = 0; i < granted->size(); ++i)
			abilities.put(granted->get(i).toLowerCase());

		for (int i = 0; i < skill->getTotalChildren(); ++i)
			collectTreeAbilities(skill->getChildNode(i), abilities, depth + 1);
	}

	// Abilities are saved on the character, so when the skills table moves an ability between Grey Jedi boxes the
	// character keeps whatever their boxes gave at the time. This brings them in line with the current table: abilities
	// their Grey Jedi boxes grant are added (with the schematics those boxes grant), and Grey Jedi abilities that none of their skills grant any more are removed.
	// Abilities that no Grey Jedi box has ever granted are never touched. Safe to call on every login.
	inline void syncAbilities(CreatureObject* creature, PlayerObject* ghost) {
		if (creature == nullptr || ghost == nullptr || !creature->isPlayerCreature() || !hasGreyJediSkill(creature))
			return;

		SkillManager* skillManager = SkillManager::instance();

		SortedVector<String> greyAbilities;
		greyAbilities.setNoDuplicateInsertPlan();

		collectTreeAbilities(skillManager->getSkill("combat_jedi"), greyAbilities);
		collectTreeAbilities(skillManager->getSkill("force_rank_gray"), greyAbilities);

		if (greyAbilities.size() == 0)
			return;

		SortedVector<String> granted;
		granted.setNoDuplicateInsertPlan();

		Vector<String> toAdd;
		Vector<String> schematicGroups;
		const SkillList* skillList = creature->getSkillList();

		// The client is sent the active ability list, which can differ from the saved one hasAbility() checks, so an
		// ability is only treated as known when the client list has it.
		const AbilityList* clientAbilities = ghost->getAbilityList();

		for (int i = 0; i < skillList->size(); ++i) {
			Skill* skill = skillList->get(i);

			if (skill == nullptr)
				continue;

			const Vector<String>* abilities = skill->getAbilities();
			bool greySkill = isGreyJediSkillName(skill->getSkillName());

			// Schematics move between boxes too (e.g. the first real saber now comes with Light Side II).
			if (greySkill) {
				const Vector<String>* groups = skill->getSchematicsGranted();

				for (int j = 0; j < groups->size(); ++j) {
					if (!schematicGroups.contains(groups->get(j)))
						schematicGroups.add(groups->get(j));
				}
			}

			for (int j = 0; j < abilities->size(); ++j) {
				const String& name = abilities->get(j);

				granted.put(name.toLowerCase());

				if (greySkill && !clientAbilities->contains(name) && !toAdd.contains(name))
					toAdd.add(name);
			}
		}

		// Every Grey Jedi went through the first box, and it has always taught these two: Saber One Hand Hit 1 is the
		// basic saber attack, and cert_onehandlightsaber_training is what keeps a training lightsaber from being
		// clamped to 5-10 damage. A character saved before the box listed them would otherwise never use either.
		const char* starterAbilities[] = { "cert_onehandlightsaber_training", "saber1hHit1" };

		for (int i = 0; i < 2; ++i) {
			if (!clientAbilities->contains(starterAbilities[i]) && !toAdd.contains(starterAbilities[i]))
				toAdd.add(starterAbilities[i]);
		}

		Vector<String> toRemove;
		const AbilityList* abilityList = ghost->getAbilityList();

		for (int i = 0; i < abilityList->size(); ++i) {
			Ability* ability = abilityList->get(i);

			if (ability == nullptr)
				continue;

			String name = ability->getAbilityName().toLowerCase();

			if (greyAbilities.contains(name) && !granted.contains(name))
				toRemove.add(ability->getAbilityName());
		}

		// One at a time: addAbility/removeAbility keep the saved and the client lists in step even when they differ, where
		// the batch versions skip anything the saved list already has (or lacks).
		for (int i = 0; i < toAdd.size(); ++i)
			skillManager->addAbility(ghost, toAdd.get(i), true);

		for (int i = 0; i < toRemove.size(); ++i)
			skillManager->removeAbility(ghost, toRemove.get(i), true);

		// Already known schematics are skipped and nothing is sent when there is nothing new.
		if (schematicGroups.size() > 0)
			SchematicMap::instance()->addSchematics(ghost, schematicGroups, true);
	}

	// A Grey Jedi is Force Sensitive: Jedi state 1 and the Force Sensitive skill, the same two things the Village Elder
	// step of the village intro gives. A character let into the village by account-wide access can train Grey Jedi
	// without ever doing that step, and without them its Jedi commands never worked in the client.
	inline void ensureForceSensitive(CreatureObject* creature, PlayerObject* ghost) {
		if (creature == nullptr || ghost == nullptr || !creature->isPlayerCreature() || !hasGreyJediSkill(creature))
			return;

		if (ghost->getJediState() < 1)
			ghost->setJediState(1);

		if (!creature->hasSkill("force_title_jedi_novice"))
			SkillManager::instance()->awardSkill("force_title_jedi_novice", creature, true, false, true);
	}

	// Gives a Grey Jedi the starter schematics and the Grey Jedi robes their skills earn: the starter robe with the
	// first skill and the mantle with the last. A robe is only created if none exists. Safe to call repeatedly.
	inline void giveStarterKit(CreatureObject* creature, PlayerObject* ghost) {
		if (creature == nullptr || ghost == nullptr || !creature->isPlayerCreature())
			return;

		ensureForceSensitive(creature, ghost);

		Vector<String> groups;
		groups.add("craftSaberTraining");
		groups.add("craftJediTool");

		SchematicMap::instance()->addSchematics(ghost, groups, true);

		if (creature->hasSkill(firstSkill()))
			giveRobeIfMissing(creature, ghost, "object/tangible/wearables/robe/robe_jedi_gray_01.iff");

		if (creature->hasSkill(masterSkill()))
			giveRobeIfMissing(creature, ghost, "object/tangible/wearables/robe/robe_jedi_gray_02.iff");
	}
}

#endif /* GREYJEDI_H_ */
