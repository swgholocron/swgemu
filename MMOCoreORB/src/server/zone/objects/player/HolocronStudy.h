/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.*/

/*
 * Jedi Holocron and Sith Holocron uses.
 *
 * A Jedi (Padawan or better) or Grey Jedi who uses one picks what to draw from it in one list: Lightsaber (Crystal
 * attunement, Saber kata, Name the blade), Force powers (Refill Force, Force mastery charge, Expanded Force pool),
 * Progression (Branch insight) and Staying hidden (Shroud, False trail). Every choice uses up the holocron.
 * A Jedi Holocron gives the defense kata and a Sith Holocron the damage kata; a Grey Jedi is offered both.
 * Anyone else can take Force-sensitive experience (same amount as Branch insight) or a study for their profession.
 */

#ifndef HOLOCRONSTUDY_H_
#define HOLOCRONSTUDY_H_

#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/objects/player/GreyJedi.h"
#include "server/zone/objects/player/HolocronEffects.h"
#include "server/zone/objects/player/sui/SuiCallback.h"
#include "server/zone/objects/player/sui/SuiWindowType.h"
#include "server/zone/objects/player/sui/listbox/SuiListBox.h"
#include "server/zone/objects/player/sui/inputbox/SuiInputBox.h"
#include "server/zone/objects/player/sui/messagebox/SuiMessageBox.h"
#include "server/zone/objects/creature/buffs/Buff.h"
#include "server/zone/objects/creature/buffs/BuffType.h"
#include "server/zone/objects/tangible/weapon/WeaponObject.h"
#include "server/zone/objects/tangible/component/lightsaber/LightsaberCrystalComponent.h"
#include "server/zone/managers/skill/SkillModManager.h"
#include "server/zone/managers/player/PlayerManager.h"
#include "server/zone/managers/mission/MissionManager.h"
#include "server/zone/managers/visibility/VisibilityManager.h"
#include "server/zone/objects/player/HolocronNames.h"
#include "server/zone/objects/player/FactionStatus.h"
#include "server/zone/objects/transaction/TransactionLog.h"
#include "server/zone/objects/creature/ai/AiAgent.h"
#include "server/zone/managers/loot/LootManager.h"
#include "server/zone/Zone.h"
#include "templates/params/creature/CreatureAttribute.h"
#include "server/zone/ZoneServer.h"

namespace HolocronStudy {

	enum Option : uint64 {
		REFILL_FORCE = 1,
		CRYSTAL_ATTUNEMENT,
		KATA_DEFENSE,
		KATA_DAMAGE,
		NAME_THE_BLADE,
		FORCE_MASTERY,
		FORCE_POOL,
		BRANCH_INSIGHT,
		SHROUD,
		FALSE_TRAIL
	};

	enum Category : uint64 {
		CATEGORY_LIGHTSABER = 101,
		CATEGORY_FORCE_POWERS,
		CATEGORY_PROGRESSION,
		CATEGORY_STAYING_HIDDEN,
		CATEGORY_PROFESSION,
		FACTION_TRADE,
		MAKE_DISPLAY
	};

	// Profession study, for characters who are not Jedi (shown only to the matching professions).
	enum ProfessionOption : uint64 {
		PROF_BOUNTY_HUNTER = 201,
		PROF_MEDIC,
		PROF_ENTERTAINER,
		PROF_SMUGGLER,
		PROF_SCOUT,
		PROF_SQUAD_LEADER,
		PROF_BIO_ENGINEER,
		PROF_CREATURE_HANDLER,
		// Force-sensitive experience, open to every profession (same amount as the Jedi's Branch insight)
		PROF_FS_COMBAT,
		PROF_FS_CRAFTING,
		PROF_FS_SENSES,
		PROF_FS_REFLEX
	};

	const int PROFESSION_SECONDS = 3600;
	const int FACTION_POINTS = 500;
	const int FACTION_POINTS_OPPOSITE = 1000;
	const float RECRUITER_RANGE = 12.f;
	const int SLICE_SUCCESS_PERCENT = 60;

	// Name the blade: seconds of meditation before the Force reaches back, and before the name is given.
	const int MEDITATION_REACH_SECONDS = 4;
	const int MEDITATION_NAME_SECONDS = 8;

	enum Stage : int {
		STAGE_MAIN = 0,
		STAGE_CATEGORY,
		STAGE_CRYSTAL,
		STAGE_SABER,
		STAGE_NAME,
		STAGE_BRANCH,
		STAGE_HOLOGRAM
	};

	const int KATA_SECONDS = 3600;
	const int FORCE_MASTERY_SECONDS = 1800;
	const int SHROUD_SECONDS = 86400;
	const int FALSE_TRAIL_SECONDS = 3600;

	const int FORCE_POOL_PER_HOLOCRON = 100;
	const int FORCE_POOL_MAX_HOLOCRONS = 10;

	const int BRANCH_FS_XP = 100000;
	const int BRANCH_JEDI_XP = 250000;

	inline const char* forcePoolKey() {
		return "holocronForcePool";
	}

	inline const char* forgedKey() {
		return "holocronForged";
	}

	// A display holocron is a decoration: its knowledge is sealed and it can't be studied.
	inline const char* displayKey() {
		return "holocronDisplay";
	}

	inline bool isDisplayHolocron(SceneObject* holocron) {
		TangibleObject* tano = holocron != nullptr ? holocron->asTangibleObject() : nullptr;

		return tano != nullptr && !tano->getLuaStringData(displayKey()).isEmpty();
	}

	inline bool isGreyJedi(CreatureObject* creature) {
		return GreyJedi::hasGreyJediSkill(creature);
	}

	// Padawan or better, or Grey Jedi: the same characters that may tune crystals.
	inline bool isJediUser(CreatureObject* creature) {
		return creature != nullptr && GreyJedi::canTuneCrystals(creature);
	}

	inline bool isSithHolocron(SceneObject* holocron) {
		return holocron != nullptr && holocron->getObjectTemplate() != nullptr && holocron->getObjectTemplate()->getFullTemplateString().contains("dark");
	}

	inline String holocronName(SceneObject* holocron) {
		return isSithHolocron(holocron) ? "Sith Holocron" : "Jedi Holocron";
	}

	// Who answers through the holocron: a fallen Jedi Master ("Jedi Master Plo Koon") for a Jedi Holocron, a Sith
	// Lord or Dark Jedi ("Darth Bane", "Exar Kun") for a Sith Holocron.
	inline String holocronSpirit(bool sith) {
		if (sith)
			return HolocronNames::SITH[System::random(HolocronNames::SITH_COUNT - 1)];

		return String("Jedi Master ") + HolocronNames::MASTERS[System::random(HolocronNames::MASTER_COUNT - 1)];
	}

	inline String holocronBladeName(bool sith) {
		if (sith)
			return HolocronNames::SITH_BLADES[System::random(HolocronNames::SITH_BLADE_COUNT - 1)];

		return HolocronNames::BLADES[System::random(HolocronNames::BLADE_COUNT - 1)];
	}

	inline int forcePoolCount(CreatureObject* creature) {
		String value = creature->getLuaStringData(forcePoolKey());

		return value.isEmpty() ? 0 : Integer::valueOf(value);
	}

	// The holocron must still be on the character (inventory or a bag in it).
	inline bool stillHasHolocron(CreatureObject* player, SceneObject* holocron) {
		return player != nullptr && holocron != nullptr && holocron->isASubChildOf(player);
	}

	inline void consumeHolocron(CreatureObject* player, SceneObject* holocron) {
		Locker locker(holocron, player);

		holocron->destroyObjectFromWorld(true);
		holocron->destroyObjectFromDatabase(true);
	}

	inline void sendBox(CreatureObject* player, SuiBox* box) {
		PlayerObject* ghost = player->getPlayerObject();

		if (ghost == nullptr)
			return;

		ghost->addSuiBox(box);
		player->sendMessage(box->generateMessage());
	}

	inline void openMenu(CreatureObject* player, SceneObject* holocron);
	inline void handleChoice(CreatureObject* player, SceneObject* holocron, int stage, uint64 choice, const UnicodeString& text, uint64 extra);

	class HolocronSuiCallback : public SuiCallback {
		int stage;
		uint64 extra;

	public:
		HolocronSuiCallback(ZoneServer* server, int stage, uint64 extra = 0) : SuiCallback(server), stage(stage), extra(extra) {
		}

		void run(CreatureObject* player, SuiBox* sui, uint32 eventIndex, Vector<UnicodeString>* args) {
			bool cancelPressed = (eventIndex == 1);

			if (cancelPressed || player == nullptr)
				return;

			ManagedReference<SceneObject*> holocron = sui->getUsingObject().get();

			if (!stillHasHolocron(player, holocron)) {
				player->sendSystemMessage("You no longer have the holocron.");
				return;
			}

			uint64 choice = 0;
			UnicodeString text;

			if (sui->isListBox()) {
				if (args->size() < 1)
					return;

				int index = Integer::valueOf(args->get(0).toString());

				if (index < 0)
					return;

				choice = cast<SuiListBox*>(sui)->getMenuObjectID(index);

				if (choice == 0)
					return;
			} else if (sui->isInputBox()) {
				if (args->size() < 1)
					return;

				text = args->get(0);
			}

			handleChoice(player, holocron, stage, choice, text, extra);
		}
	};

	inline void openMenu(CreatureObject* player, SceneObject* holocron) {
		if (player == nullptr || holocron == nullptr || player->getPlayerObject() == nullptr)
			return;

		if (!stillHasHolocron(player, holocron))
			return;

		if (isDisplayHolocron(holocron)) {
			player->sendSystemMessage("This holocron is on display. Its knowledge is sealed.");
			return;
		}

		bool sith = isSithHolocron(holocron);

		if (!isJediUser(player)) {
			ManagedReference<SuiListBox*> box = new SuiListBox(player, SuiWindowType::HOLOCRON_STUDY);
			box->setPromptTitle(holocronName(holocron));
			box->setPromptText("You can't hear what the holocron says, but you know what it's worth. Choose what to do with it.");
			box->setOkButton(true, "@ok");
			box->setCancelButton(true, "@cancel");

			box->addMenuItem("Profession study", CATEGORY_PROFESSION);
			box->addMenuItem("Trade to a faction recruiter", FACTION_TRADE);
			box->addMenuItem("Make a display holocron", MAKE_DISPLAY);

			box->setUsingObject(holocron);
			box->setCallback(new HolocronSuiCallback(player->getZoneServer(), STAGE_CATEGORY));

			sendBox(player, box);
			return;
		}

		ManagedReference<SuiListBox*> box = new SuiListBox(player, SuiWindowType::HOLOCRON_STUDY);
		box->setPromptTitle(holocronName(holocron));
		box->setPromptText(sith ?
			"The holocron's red light pulses with old anger. Choose what to seek from it." :
			"The holocron hums softly. Choose what to seek from it.");
		box->setOkButton(true, "@ok");
		box->setCancelButton(true, "@cancel");

		box->addMenuItem("Lightsaber", CATEGORY_LIGHTSABER);
		box->addMenuItem("Force powers", CATEGORY_FORCE_POWERS);
		box->addMenuItem("Progression", CATEGORY_PROGRESSION);
		box->addMenuItem("Staying hidden", CATEGORY_STAYING_HIDDEN);
		box->addMenuItem("Make a display holocron", MAKE_DISPLAY);

		box->setUsingObject(holocron);
		box->setCallback(new HolocronSuiCallback(player->getZoneServer(), STAGE_CATEGORY));

		sendBox(player, box);
	}

	inline void openCategory(CreatureObject* player, SceneObject* holocron, uint64 category) {
		bool sith = isSithHolocron(holocron);
		bool grey = isGreyJedi(player);
		int studied = forcePoolCount(player);

		ManagedReference<SuiListBox*> box = new SuiListBox(player, SuiWindowType::HOLOCRON_STUDY);
		box->setOkButton(true, "Study");
		box->setCancelButton(true, "@cancel");

		switch (category) {
		case CATEGORY_LIGHTSABER:
			box->setPromptTitle("Lightsaber");
			box->addMenuItem("Crystal attunement", CRYSTAL_ATTUNEMENT);

			if (grey || !sith)
				box->addMenuItem("Saber kata (defense stance)", KATA_DEFENSE);

			if (grey || sith)
				box->addMenuItem("Saber kata (damage stance)", KATA_DAMAGE);

			box->addMenuItem("Name the blade", NAME_THE_BLADE);
			break;
		case CATEGORY_FORCE_POWERS:
			box->setPromptTitle("Force powers");
			box->addMenuItem("Refill Force", REFILL_FORCE);
			box->addMenuItem("Force mastery charge", FORCE_MASTERY);
			box->addMenuItem("Expanded Force pool (" + String::valueOf(studied) + " of " + String::valueOf(FORCE_POOL_MAX_HOLOCRONS) + " studied)", FORCE_POOL);
			break;
		case CATEGORY_PROGRESSION:
			box->setPromptTitle("Progression");
			box->addMenuItem("Branch insight", BRANCH_INSIGHT);
			break;
		case CATEGORY_STAYING_HIDDEN:
			box->setPromptTitle("Staying hidden");
			box->addMenuItem("Shroud", SHROUD);
			box->addMenuItem("False trail", FALSE_TRAIL);
			break;
		default:
			return;
		}

		box->setPromptText("Choose what to draw from the holocron. This uses the holocron.");
		box->setUsingObject(holocron);
		box->setCallback(new HolocronSuiCallback(player->getZoneServer(), STAGE_MAIN));

		sendBox(player, box);
	}

	// Lightsaber crystals and pearls lying loose in the inventory (not ones inside a saber).
	inline void collectCrystals(SceneObject* container, Vector<ManagedReference<SceneObject*> >& found, int depth = 0) {
		if (container == nullptr || depth > 2)
			return;

		for (int i = 0; i < container->getContainerObjectsSize(); ++i) {
			ManagedReference<SceneObject*> object = container->getContainerObject(i);

			if (object == nullptr)
				continue;

			if (object->isLightsaberCrystalObject())
				found.add(object);
			else if (object->isContainerObject())
				collectCrystals(object, found, depth + 1);
		}
	}

	inline void collectSabers(CreatureObject* player, Vector<ManagedReference<WeaponObject*> >& found) {
		ManagedReference<WeaponObject*> equipped = player->getWeapon();

		if (equipped != nullptr && equipped->isJediWeapon())
			found.add(equipped);

		ManagedReference<SceneObject*> inventory = player->getSlottedObject("inventory");

		if (inventory == nullptr)
			return;

		for (int i = 0; i < inventory->getContainerObjectsSize(); ++i) {
			ManagedReference<SceneObject*> object = inventory->getContainerObject(i);

			if (object == nullptr || !object->isWeaponObject())
				continue;

			ManagedReference<WeaponObject*> weapon = object.castTo<WeaponObject*>();

			if (weapon != nullptr && weapon->isJediWeapon() && weapon != equipped)
				found.add(weapon);
		}
	}

	inline void openCrystalList(CreatureObject* player, SceneObject* holocron) {
		Vector<ManagedReference<SceneObject*> > crystals;
		collectCrystals(player->getSlottedObject("inventory"), crystals);

		if (crystals.size() == 0) {
			player->sendSystemMessage("You have no loose lightsaber crystals or pearls in your inventory. Remove one from your saber first.");
			return;
		}

		ManagedReference<SuiListBox*> box = new SuiListBox(player, SuiWindowType::HOLOCRON_STUDY_PICK);
		box->setPromptTitle("Crystal attunement");
		box->setPromptText("Choose a crystal or pearl. Its stats are rolled again and the better result is kept.");
		box->setOkButton(true, "Attune");
		box->setCancelButton(true, "@cancel");

		for (int i = 0; i < crystals.size(); ++i) {
			LightsaberCrystalComponent* crystal = crystals.get(i).castTo<LightsaberCrystalComponent*>();

			if (crystal == nullptr)
				continue;

			box->addMenuItem(crystal->getDisplayedName() + " (damage " + String::valueOf(crystal->getDamage()) + ")", crystal->getObjectID());
		}

		box->setUsingObject(holocron);
		box->setCallback(new HolocronSuiCallback(player->getZoneServer(), STAGE_CRYSTAL));

		sendBox(player, box);
	}

	inline void openSaberList(CreatureObject* player, SceneObject* holocron) {
		Vector<ManagedReference<WeaponObject*> > sabers;
		collectSabers(player, sabers);

		if (sabers.size() == 0) {
			player->sendSystemMessage("You need a lightsaber equipped or in your inventory.");
			return;
		}

		ManagedReference<SuiListBox*> box = new SuiListBox(player, SuiWindowType::HOLOCRON_STUDY_PICK);
		box->setPromptTitle("Name the blade");
		box->setPromptText("Choose the lightsaber to lay before you while you meditate.");
		box->setOkButton(true, "@ok");
		box->setCancelButton(true, "@cancel");

		for (int i = 0; i < sabers.size(); ++i)
			box->addMenuItem(sabers.get(i)->getDisplayedName(), sabers.get(i)->getObjectID());

		box->setUsingObject(holocron);
		box->setCallback(new HolocronSuiCallback(player->getZoneServer(), STAGE_SABER));

		sendBox(player, box);
	}

	inline void openBranchList(CreatureObject* player, SceneObject* holocron) {
		ManagedReference<SuiListBox*> box = new SuiListBox(player, SuiWindowType::HOLOCRON_STUDY_PICK);
		box->setPromptTitle("Branch insight");
		box->setPromptText("Choose where the holocron's knowledge goes.");
		box->setOkButton(true, "@ok");
		box->setCancelButton(true, "@cancel");

		box->addMenuItem("Force-sensitive Combat (" + String::valueOf(BRANCH_FS_XP) + " experience)", 1);
		box->addMenuItem("Force-sensitive Crafting (" + String::valueOf(BRANCH_FS_XP) + " experience)", 2);
		box->addMenuItem("Force-sensitive Senses (" + String::valueOf(BRANCH_FS_XP) + " experience)", 3);
		box->addMenuItem("Force-sensitive Reflex (" + String::valueOf(BRANCH_FS_XP) + " experience)", 4);
		box->addMenuItem("Jedi (" + String::valueOf(BRANCH_JEDI_XP) + " experience)", 5);

		box->setUsingObject(holocron);
		box->setCallback(new HolocronSuiCallback(player->getZoneServer(), STAGE_BRANCH));

		sendBox(player, box);
	}

	inline void addTimedBuff(CreatureObject* player, uint32 crc, int seconds, const VectorMap<String, int>& mods) {
		ManagedReference<Buff*> buff = new Buff(player, crc, seconds, BuffType::OTHER);

		Locker locker(buff);

		for (int i = 0; i < mods.size(); ++i)
			buff->setSkillModifier(mods.elementAt(i).getKey(), mods.elementAt(i).getValue());

		player->addBuff(buff);
	}

	inline void startKata(CreatureObject* player, SceneObject* holocron, bool defense) {
		player->removeBuff(HolocronEffects::kataDefenseCRC());
		player->removeBuff(HolocronEffects::kataDamageCRC());

		VectorMap<String, int> mods;

		if (defense) {
			mods.put("saber_block", 15);
			mods.put("jedi_toughness", 5);
			addTimedBuff(player, HolocronEffects::kataDefenseCRC(), KATA_SECONDS, mods);
			player->sendSystemMessage("You settle into a defensive saber kata: +15 saber block and +5 Jedi toughness for one hour.");
		} else {
			mods.put("private_melee_damage_bonus", 100);
			mods.put("melee_speed", 10);
			addTimedBuff(player, HolocronEffects::kataDamageCRC(), KATA_SECONDS, mods);
			player->sendSystemMessage("You settle into an aggressive saber kata: +100 melee damage and +10 melee speed for one hour.");
		}

		consumeHolocron(player, holocron);
	}

	inline void refillForce(CreatureObject* player, SceneObject* holocron) {
		PlayerObject* ghost = player->getPlayerObject();

		if (ghost == nullptr)
			return;

		if (ghost->getForcePower() >= ghost->getForcePowerMax()) {
			player->sendSystemMessage("@jedi_spam:holocron_force_max");
			return;
		}

		ghost->setForcePower(ghost->getForcePowerMax());
		player->sendSystemMessage("@jedi_spam:holocron_force_replenish");

		consumeHolocron(player, holocron);
	}

	inline void startForceMastery(CreatureObject* player, SceneObject* holocron) {
		if (player->hasBuff(HolocronEffects::forceMasteryCRC())) {
			player->sendSystemMessage("You already hold a Force mastery charge.");
			return;
		}

		VectorMap<String, int> mods;
		addTimedBuff(player, HolocronEffects::forceMasteryCRC(), FORCE_MASTERY_SECONDS, mods);
		player->sendSystemMessage("The holocron's power gathers in you. Your next Force attack or Force heal within 30 minutes costs no Force and is twice as strong.");

		consumeHolocron(player, holocron);
	}

	inline void expandForcePool(CreatureObject* player, SceneObject* holocron) {
		PlayerObject* ghost = player->getPlayerObject();

		if (ghost == nullptr)
			return;

		int studied = forcePoolCount(player);

		if (studied >= FORCE_POOL_MAX_HOLOCRONS) {
			player->sendSystemMessage("You have learned all the holocrons can teach about your Force pool.");
			return;
		}

		++studied;

		player->setLuaStringData(forcePoolKey(), String::valueOf(studied));
		player->addSkillMod(SkillModManager::PERMANENTMOD, "jedi_force_power_max", FORCE_POOL_PER_HOLOCRON, true);
		ghost->recalculateForcePower();

		player->sendSystemMessage("Your maximum Force grows by " + String::valueOf(FORCE_POOL_PER_HOLOCRON) + " (" + String::valueOf(studied) + " of " + String::valueOf(FORCE_POOL_MAX_HOLOCRONS) + " holocrons studied).");

		consumeHolocron(player, holocron);
	}

	inline void attuneCrystal(CreatureObject* player, SceneObject* holocron, uint64 crystalID) {
		ManagedReference<LightsaberCrystalComponent*> crystal = player->getZoneServer()->getObject(crystalID).castTo<LightsaberCrystalComponent*>();

		if (crystal == nullptr || !crystal->isASubChildOf(player)) {
			player->sendSystemMessage("That crystal is no longer in your inventory.");
			return;
		}

		Locker locker(crystal, player);

		if (crystal->getColor() != 31 && crystal->getOwnerID() != player->getObjectID()) {
			player->sendSystemMessage("Tune this crystal to yourself before attuning it.");
			return;
		}

		int before = crystal->getDamage();
		bool improved = crystal->holocronAttune() == 1;

		if (improved)
			player->sendSystemMessage(crystal->getDisplayedName() + " resonates with the holocron. Damage " + String::valueOf(before) + " -> " + String::valueOf(crystal->getDamage()) + ".");
		else
			player->sendSystemMessage(crystal->getDisplayedName() + " did not find a stronger resonance and keeps its stats.");

		locker.release();

		consumeHolocron(player, holocron);
	}

	// Name the blade: the Jedi sets the saber down and meditates; a fallen Jedi Master answers through the holocron
	// and names it. Standing up, entering combat, or losing the saber or holocron before then breaks the meditation
	// and keeps the holocron.
	inline bool meditationHolds(CreatureObject* player, SceneObject* holocron, WeaponObject* saber) {
		if (player == nullptr || !player->isMeditating() || player->isInCombat() || player->isDead() || player->isIncapacitated())
			return false;

		return stillHasHolocron(player, holocron) && saber != nullptr && saber->isASubChildOf(player);
	}

	inline void nameBlade(CreatureObject* player, SceneObject* holocron, uint64 saberID) {
		ManagedReference<WeaponObject*> saber = player->getZoneServer()->getObject(saberID).castTo<WeaponObject*>();

		if (saber == nullptr || !saber->isJediWeapon() || !saber->isASubChildOf(player)) {
			player->sendSystemMessage("That lightsaber is no longer with you.");
			return;
		}

		if (player->isInCombat()) {
			player->sendSystemMessage("@jedi_spam:not_while_in_combat");
			return;
		}

		if (player->isMeditating()) {
			player->sendSystemMessage("@jedi_spam:already_in_meditative_state");
			return;
		}

		player->playEffect("clienteffect/pl_force_meditate_self.cef", "");
		player->setMeditateState();
		player->registerObserver(ObserverEventType::POSTURECHANGED, player->getZoneServer()->getPlayerManager());

		bool sith = isSithHolocron(holocron);

		player->sendSystemMessage(sith ?
			"You place your lightsaber on the ground before you and sink into the dark side." :
			"You place your lightsaber on the ground before you and begin to meditate.");

		ManagedReference<CreatureObject*> playerRef = player;
		ManagedReference<SceneObject*> holocronRef = holocron;
		ManagedReference<WeaponObject*> saberRef = saber;

		Core::getTaskManager()->scheduleTask([playerRef, holocronRef, saberRef, sith] () {
			Locker locker(playerRef);

			if (meditationHolds(playerRef, holocronRef, saberRef))
				playerRef->sendSystemMessage(sith ? "The dark side reaches back to you..." : "The Force reaches back to you...");
		}, "HolocronNameBladeReachLambda", MEDITATION_REACH_SECONDS * 1000);

		Core::getTaskManager()->scheduleTask([playerRef, holocronRef, saberRef, sith] () {
			Locker locker(playerRef);

			if (!meditationHolds(playerRef, holocronRef, saberRef)) {
				playerRef->sendSystemMessage("Your meditation was broken. The holocron's light fades back into it.");
				return;
			}

			String spirit = holocronSpirit(sith);
			String bladeName = holocronBladeName(sith);

			Locker saberLocker(saberRef, playerRef);

			saberRef->setCustomObjectName(bladeName, true);
			saberRef->setLuaStringData(forgedKey(), spirit);

			saberLocker.release();

			playerRef->sendSystemMessage(spirit + " has touched your lightsaber, granting it the name " + bladeName + ".");

			consumeHolocron(playerRef, holocronRef);
		}, "HolocronNameBladeLambda", MEDITATION_NAME_SECONDS * 1000);
	}

	inline void branchInsight(CreatureObject* player, SceneObject* holocron, uint64 choice) {
		String xpType;
		int amount = BRANCH_FS_XP;

		switch (choice) {
		case 1: xpType = "fs_combat"; break;
		case 2: xpType = "fs_crafting"; break;
		case 3: xpType = "fs_senses"; break;
		case 4: xpType = "fs_reflex"; break;
		case 5: xpType = "jedi_general"; amount = BRANCH_JEDI_XP; break;
		default: return;
		}

		PlayerManager* playerManager = player->getZoneServer()->getPlayerManager();

		if (playerManager == nullptr)
			return;

		playerManager->awardExperience(player, xpType, amount, true, 1.0f, false);

		consumeHolocron(player, holocron);
	}

	inline void shroud(CreatureObject* player, SceneObject* holocron) {
		if (HolocronEffects::isShrouded(player)) {
			player->sendSystemMessage("You are already shrouded.");
			return;
		}

		VectorMap<String, int> mods;
		addTimedBuff(player, HolocronEffects::shroudCRC(), SHROUD_SECONDS, mods);

		VisibilityManager::instance()->clearVisibility(player);

		// Any bounty already on the character is called off. Done outside the player's lock: it fails the hunters' missions.
		uint64 playerID = player->getObjectID();
		ManagedReference<MissionManager*> missionManager = player->getZoneServer()->getMissionManager();

		if (missionManager != nullptr) {
			Core::getTaskManager()->executeTask([missionManager, playerID] () {
				missionManager->removePlayerFromBountyList(playerID);
			}, "HolocronShroudBountyLambda");
		}

		player->sendSystemMessage("The holocron folds the Force around you. Your Jedi visibility is cleared and stays hidden for 24 hours, and any bounty on you is called off.");

		consumeHolocron(player, holocron);
	}

	inline void falseTrail(CreatureObject* player, SceneObject* holocron) {
		if (player->hasBuff(HolocronEffects::falseTrailCRC())) {
			player->sendSystemMessage("A false trail is already laid.");
			return;
		}

		float angle = System::random(359) * (float)Math::DEG2RAD;
		float distance = 1500.f + System::random(1500);
		float x = player->getWorldPositionX() + Math::cos(angle) * distance;
		float y = player->getWorldPositionY() + Math::sin(angle) * distance;

		x = Math::max(-7000.f, Math::min(7000.f, x));
		y = Math::max(-7000.f, Math::min(7000.f, y));

		player->setLuaStringData(HolocronEffects::falseTrailKey(), String::valueOf((int)x) + " " + String::valueOf((int)y));

		VectorMap<String, int> mods;
		addTimedBuff(player, HolocronEffects::falseTrailCRC(), FALSE_TRAIL_SECONDS, mods);

		player->sendSystemMessage("The holocron casts your presence far away. For one hour, bounty hunters tracking you are led to a false trail.");

		consumeHolocron(player, holocron);
	}

	inline bool hasAnySkill(CreatureObject* player, const char* a, const char* b = nullptr) {
		return player->hasSkill(a) || (b != nullptr && player->hasSkill(b));
	}

	inline void openProfessionList(CreatureObject* player, SceneObject* holocron) {
		ManagedReference<SuiListBox*> box = new SuiListBox(player, SuiWindowType::HOLOCRON_STUDY);
		box->setPromptTitle("Profession study");
		box->setPromptText("Force-sensitive experience is open to every profession; the other studies are listed for the professions you have. This uses the holocron.");
		box->setOkButton(true, "Study");
		box->setCancelButton(true, "@cancel");

		int options = 0;

		box->addMenuItem("Force-sensitive Combat (" + String::valueOf(BRANCH_FS_XP) + " experience)", PROF_FS_COMBAT);
		box->addMenuItem("Force-sensitive Crafting (" + String::valueOf(BRANCH_FS_XP) + " experience)", PROF_FS_CRAFTING);
		box->addMenuItem("Force-sensitive Senses (" + String::valueOf(BRANCH_FS_XP) + " experience)", PROF_FS_SENSES);
		box->addMenuItem("Force-sensitive Reflex (" + String::valueOf(BRANCH_FS_XP) + " experience)", PROF_FS_REFLEX);

		if (hasAnySkill(player, "combat_bountyhunter_novice", "combat_meleebountyhunter_novice")) {
			box->addMenuItem("Bounty Hunter: Jedi resonance", PROF_BOUNTY_HUNTER);
			++options;
		}

		if (hasAnySkill(player, "science_medic_novice", "science_doctor_novice")) {
			box->addMenuItem("Medic: Healer's study", PROF_MEDIC);
			++options;
		}

		if (hasAnySkill(player, "social_entertainer_novice")) {
			box->addMenuItem("Entertainer: Holographic performance", PROF_ENTERTAINER);
			++options;
		}

		if (hasAnySkill(player, "combat_smuggler_novice")) {
			box->addMenuItem("Smuggler: Slicer's challenge", PROF_SMUGGLER);
			++options;
		}

		if (hasAnySkill(player, "outdoors_scout_novice", "outdoors_ranger_novice")) {
			box->addMenuItem("Ranger or Scout: Wilderness attunement", PROF_SCOUT);
			++options;
		}

		if (hasAnySkill(player, "outdoors_squadleader_novice")) {
			box->addMenuItem("Squad Leader: Commander's resolve", PROF_SQUAD_LEADER);
			++options;
		}

		if (hasAnySkill(player, "outdoors_bio_engineer_novice")) {
			box->addMenuItem("Bio-Engineer: Genetic insight", PROF_BIO_ENGINEER);
			++options;
		}

		if (hasAnySkill(player, "outdoors_creaturehandler_novice")) {
			box->addMenuItem("Creature Handler: Beast bond", PROF_CREATURE_HANDLER);
			++options;
		}

		if (options == 0) {
			player->sendSystemMessage("The holocron has nothing to teach your professions yet. You keep it.");
			return;
		}

		box->setUsingObject(holocron);
		box->setCallback(new HolocronSuiCallback(player->getZoneServer(), STAGE_MAIN));

		sendBox(player, box);
	}

	inline void professionBuff(CreatureObject* player, SceneObject* holocron, uint32 crc, const VectorMap<String, int>& mods, const String& message) {
		player->removeBuff(crc);
		addTimedBuff(player, crc, PROFESSION_SECONDS, mods);
		player->sendSystemMessage(message);

		consumeHolocron(player, holocron);
	}

	// Points the hunter toward the nearest Jedi with a bounty on this planet, and sharpens their tracking droids.
	inline void jediResonance(CreatureObject* player, SceneObject* holocron) {
		Zone* zone = player->getZone();
		ManagedReference<MissionManager*> missionManager = player->getZoneServer()->getMissionManager();

		ManagedReference<CreatureObject*> nearest;
		float nearestDistance = 0;

		if (zone != nullptr && missionManager != nullptr) {
			SortedVector<ManagedReference<TreeEntry*> > players;
			zone->getInRangePlayers(player->getWorldPositionX(), 0, player->getWorldPositionY(), 16000.f, &players);

			for (int i = 0; i < players.size(); ++i) {
				SceneObject* object = cast<SceneObject*>(players.get(i).get());
				CreatureObject* target = object != nullptr ? object->asCreatureObject() : nullptr;

				if (target == nullptr || target == player || !missionManager->hasPlayerBountyTargetInList(target->getObjectID()))
					continue;

				float distance = player->getWorldPosition().distanceTo(target->getWorldPosition());

				if (nearest == nullptr || distance < nearestDistance) {
					nearest = target;
					nearestDistance = distance;
				}
			}
		}

		if (nearest != nullptr) {
			float dx = nearest->getWorldPositionX() - player->getWorldPositionX();
			float dy = nearest->getWorldPositionY() - player->getWorldPositionY();
			float heading = (float)(atan2(dx, dy) * Math::RAD2DEG);

			if (heading < 0)
				heading += 360.f;

			const char* directions[] = {"north", "north-east", "east", "south-east", "south", "south-west", "west", "north-west"};
			const char* direction = directions[((int)((heading + 22.5f) / 45.f)) % 8];
			int rounded = ((int)(nearestDistance + 50.f) / 100) * 100;

			player->sendSystemMessage("The holocron resonates toward a hunted Jedi to the " + String(direction) + ", roughly " + String::valueOf(rounded) + " meters away.");
		} else {
			player->sendSystemMessage("The holocron stays silent. No hunted Jedi walks this world right now.");
		}

		VectorMap<String, int> mods;
		mods.put("droid_tracks", 3);

		professionBuff(player, holocron, STRING_HASHCODE("holocron_jedi_resonance"), mods, "Your tracking droids are sharpened by the holocron for one hour (+3 droid tracks).");
	}

	inline void slicersChallenge(CreatureObject* player, SceneObject* holocron) {
		bool sith = isSithHolocron(holocron);

		if (System::random(99) >= SLICE_SUCCESS_PERCENT) {
			if (sith) {
				player->inflictDamage(player, CreatureAttribute::HEALTH, 500, true);
				player->sendSystemMessage("The Sith Holocron lashes out with dark energy as your slice fails. It crumbles to dust.");
			} else {
				player->sendSystemMessage("Your slice fails and the holocron's light dies. It crumbles to dust.");
			}

			consumeHolocron(player, holocron);
			return;
		}

		ManagedReference<SceneObject*> inventory = player->getSlottedObject("inventory");
		ManagedReference<LootManager*> lootManager = player->getZoneServer()->getLootManager();

		if (inventory == nullptr || lootManager == nullptr)
			return;

		if (inventory->isContainerFullRecursive()) {
			player->sendSystemMessage("Your inventory is full. Make room before slicing the holocron.");
			return;
		}

		TransactionLog trx(TrxCode::SLICECONTAINER, player);
		trx.addState("holocron", holocron->getObjectID());

		lootManager->createLoot(trx, inventory, "lootcollectiontiertwo", 200);

		player->sendSystemMessage("You slice the holocron open. Something valuable was hidden inside.");

		consumeHolocron(player, holocron);
	}

	inline void beastBond(CreatureObject* player, SceneObject* holocron) {
		PlayerObject* ghost = player->getPlayerObject();

		if (ghost == nullptr)
			return;

		Vector<ManagedReference<AiAgent*> > pets;

		for (int i = 0; i < ghost->getActivePetsSize(); ++i) {
			ManagedReference<AiAgent*> pet = ghost->getActivePet(i);

			if (pet != nullptr && !pet->isDead())
				pets.add(pet);
		}

		if (pets.size() == 0) {
			player->sendSystemMessage("Call your pets first. The holocron bonds with the beasts at your side.");
			return;
		}

		uint32 crc = STRING_HASHCODE("holocron_beast_bond");

		for (int i = 0; i < pets.size(); ++i) {
			AiAgent* pet = pets.get(i);

			Locker petLocker(pet, player);

			pet->removeBuff(crc);

			ManagedReference<Buff*> buff = new Buff(pet, crc, PROFESSION_SECONDS, BuffType::OTHER);

			Locker buffLocker(buff);

			buff->setSkillModifier("private_damage_bonus", 100);
			buff->setAttributeModifier(CreatureAttribute::HEALTH, 2000);
			buff->setAttributeModifier(CreatureAttribute::ACTION, 2000);

			pet->addBuff(buff);
		}

		player->sendSystemMessage("The holocron binds your pets to you. For one hour they deal +100 damage and have +2000 health and action.");

		consumeHolocron(player, holocron);
	}

	inline void professionStudy(CreatureObject* player, SceneObject* holocron, uint64 choice) {
		VectorMap<String, int> mods;

		switch (choice) {
		case PROF_FS_COMBAT:
			branchInsight(player, holocron, 1);
			break;
		case PROF_FS_CRAFTING:
			branchInsight(player, holocron, 2);
			break;
		case PROF_FS_SENSES:
			branchInsight(player, holocron, 3);
			break;
		case PROF_FS_REFLEX:
			branchInsight(player, holocron, 4);
			break;
		case PROF_BOUNTY_HUNTER:
			if (hasAnySkill(player, "combat_bountyhunter_novice", "combat_meleebountyhunter_novice"))
				jediResonance(player, holocron);
			break;
		case PROF_MEDIC:
			if (!hasAnySkill(player, "science_medic_novice", "science_doctor_novice"))
				break;

			mods.put("healing_ability", 25);
			mods.put("healing_injury_treatment", 25);
			mods.put("healing_wound_treatment", 25);
			professionBuff(player, holocron, STRING_HASHCODE("holocron_healers_study"), mods, "The Jedi healing arts guide your hands for one hour (+25 healing ability, injury and wound treatment).");
			break;
		case PROF_ENTERTAINER:
			if (!hasAnySkill(player, "social_entertainer_novice"))
				break;

			mods.put("healing_dance_mind", 25);
			mods.put("healing_music_mind", 25);
			mods.put("healing_dance_wound", 25);
			mods.put("healing_music_wound", 25);
			mods.put("accelerate_entertainer_buff", 50);
			professionBuff(player, holocron, STRING_HASHCODE("holocron_holo_performance"), mods, "The holocron's recordings fill your performance for one hour. Your audience's buffs are stronger and build faster.");
			break;
		case PROF_SMUGGLER:
			if (hasAnySkill(player, "combat_smuggler_novice"))
				slicersChallenge(player, holocron);
			break;
		case PROF_SCOUT:
			if (!hasAnySkill(player, "outdoors_scout_novice", "outdoors_ranger_novice"))
				break;

			mods.put("creature_harvesting", 25);
			mods.put("foraging", 25);
			mods.put("camouflage", 15);
			mods.put("mask_scent", 15);
			professionBuff(player, holocron, STRING_HASHCODE("holocron_wilderness_attunement"), mods, "You feel the wilds through the holocron for one hour (+25 creature harvesting and foraging, +15 camouflage and mask scent).");
			break;
		case PROF_SQUAD_LEADER:
			if (!hasAnySkill(player, "outdoors_squadleader_novice"))
				break;

			mods.put("volley", 25);
			mods.put("group_burst_run", 25);
			professionBuff(player, holocron, HolocronEffects::commandersResolveCRC(), mods, "Your squad follows a Jedi general's example for one hour. Rally and Steady Aim last twice as long, and volley and group burst run are stronger.");
			break;
		case PROF_BIO_ENGINEER:
			if (!hasAnySkill(player, "outdoors_bio_engineer_novice"))
				break;

			mods.put("dna_harvesting", 25);
			professionBuff(player, holocron, STRING_HASHCODE("holocron_genetic_insight"), mods, "The holocron reveals the patterns of life to you for one hour (+25 DNA harvesting).");
			break;
		case PROF_CREATURE_HANDLER:
			if (hasAnySkill(player, "outdoors_creaturehandler_novice"))
				beastBond(player, holocron);
			break;
		default:
			break;
		}
	}

	// Handing a holocron to a recruiter of your own faction; more for the side that wants the other side's holocron.
	inline void factionTrade(CreatureObject* player, SceneObject* holocron) {
		PlayerObject* ghost = player->getPlayerObject();
		uint32 faction = player->getFaction();

		if (ghost == nullptr || faction == 0 || player->getFactionStatus() == FactionStatus::ONLEAVE) {
			player->sendSystemMessage("Only an Imperial or Rebel serving in the field can trade a holocron to a recruiter.");
			return;
		}

		bool imperial = faction == STRING_HASHCODE("imperial");
		String factionName = imperial ? "imperial" : "rebel";

		CloseObjectsVector* closeObjects = player->getCloseObjects();
		bool recruiterNear = false;

		if (closeObjects != nullptr) {
			SortedVector<TreeEntry*> objects;
			closeObjects->safeCopyReceiversTo(objects, CloseObjectsVector::CREOTYPE);

			for (int i = 0; i < objects.size() && !recruiterNear; ++i) {
				SceneObject* object = static_cast<SceneObject*>(objects.get(i));
				CreatureObject* creature = object != nullptr ? object->asCreatureObject() : nullptr;

				if (creature == nullptr || !creature->isAiAgent() || creature->getFaction() != faction)
					continue;

				if (creature->getObjectNameStringIdName().contains("recruiter") && player->isInRange(creature, RECRUITER_RANGE))
					recruiterNear = true;
			}
		}

		if (!recruiterNear) {
			player->sendSystemMessage("Stand next to a recruiter of your faction to trade the holocron.");
			return;
		}

		bool sith = isSithHolocron(holocron);
		int points = ((imperial && !sith) || (!imperial && sith)) ? FACTION_POINTS_OPPOSITE : FACTION_POINTS;

		ghost->increaseFactionStanding(factionName, points);

		player->sendSystemMessage("The recruiter takes the " + holocronName(holocron) + " for the cause.");

		consumeHolocron(player, holocron);
	}

	inline void makeDisplay(CreatureObject* player, SceneObject* holocron) {
		TangibleObject* tano = holocron->asTangibleObject();

		if (tano == nullptr)
			return;

		bool sith = isSithHolocron(holocron);
		String spirit = holocronSpirit(sith);
		String name = sith ? "Sith Holocron of " + spirit : "Holocron of " + spirit;

		Locker locker(tano, player);

		tano->setLuaStringData(displayKey(), spirit);
		tano->setCustomObjectName(name, true);

		player->sendSystemMessage("The holocron's light settles into a quiet glow. It is now a display piece: " + name + ".");
	}

	inline void handleChoice(CreatureObject* player, SceneObject* holocron, int stage, uint64 choice, const UnicodeString& text, uint64 extra) {
		if (isDisplayHolocron(holocron))
			return;

		// Choices open to everyone.
		if (stage == STAGE_CATEGORY && (choice == CATEGORY_PROFESSION || choice == FACTION_TRADE || choice == MAKE_DISPLAY)) {
			if (choice == CATEGORY_PROFESSION && !isJediUser(player))
				openProfessionList(player, holocron);
			else if (choice == FACTION_TRADE && !isJediUser(player))
				factionTrade(player, holocron);
			else if (choice == MAKE_DISPLAY)
				makeDisplay(player, holocron);

			return;
		}

		if (stage == STAGE_MAIN && choice >= PROF_BOUNTY_HUNTER && choice <= PROF_FS_REFLEX) {
			professionStudy(player, holocron, choice);
			return;
		}

		// Everything else is for Jedi and Grey Jedi only.
		if (!isJediUser(player))
			return;

		bool sith = isSithHolocron(holocron);
		bool grey = isGreyJedi(player);

		switch (stage) {
		case STAGE_CRYSTAL:
			attuneCrystal(player, holocron, choice);
			return;
		case STAGE_CATEGORY:
			openCategory(player, holocron, choice);
			return;
		case STAGE_SABER:
			nameBlade(player, holocron, choice);
			return;
		case STAGE_BRANCH:
			branchInsight(player, holocron, choice);
			return;
		default:
			break;
		}

		switch (choice) {
		case REFILL_FORCE:
			refillForce(player, holocron);
			break;
		case CRYSTAL_ATTUNEMENT:
			openCrystalList(player, holocron);
			break;
		case KATA_DEFENSE:
			if (grey || !sith)
				startKata(player, holocron, true);
			break;
		case KATA_DAMAGE:
			if (grey || sith)
				startKata(player, holocron, false);
			break;
		case NAME_THE_BLADE:
			openSaberList(player, holocron);
			break;
		case FORCE_MASTERY:
			startForceMastery(player, holocron);
			break;
		case FORCE_POOL:
			expandForcePool(player, holocron);
			break;
		case BRANCH_INSIGHT:
			openBranchList(player, holocron);
			break;
		case SHROUD:
			shroud(player, holocron);
			break;
		case FALSE_TRAIL:
			falseTrail(player, holocron);
			break;
		default:
			break;
		}
	}
}

#endif /* HOLOCRONSTUDY_H_ */
