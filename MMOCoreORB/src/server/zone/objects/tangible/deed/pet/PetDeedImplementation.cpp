/*
 * PetDeedImplementation.cpp
 *
 *  Created on: Aug 17, 2013
 *      Author: washu
 */

#include "server/zone/objects/tangible/deed/pet/PetDeed.h"
#include "server/zone/ZoneServer.h"
#include "server/zone/packets/object/ObjectMenuResponse.h"
#include "server/zone/objects/manufactureschematic/ManufactureSchematic.h"
#include "server/zone/objects/manufactureschematic/ingredientslots/IngredientSlot.h"
#include "server/zone/objects/manufactureschematic/ingredientslots/ComponentSlot.h"
#include "templates/tangible/PetDeedTemplate.h"
#include "server/zone/objects/creature/ai/CreatureTemplate.h"
#include "server/zone/managers/player/PlayerManager.h"
#include "server/zone/managers/creature/CreatureTemplateManager.h"
#include "server/zone/objects/intangible/PetControlDevice.h"
#include "server/zone/managers/creature/PetManager.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/objects/creature/ai/AiAgent.h"
#include "server/zone/objects/creature/ai/Creature.h"
#include "server/zone/objects/tangible/component/genetic/GeneticComponent.h"
#include "server/zone/objects/tangible/component/genetic/EliteGenome.h"
#include "server/zone/managers/creature/CreatureManager.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "templates/customization/CustomizationIdManager.h"
#include "server/zone/objects/scene/variables/CustomizationVariables.h"
#include "server/zone/managers/stringid/StringIdManager.h"
#include "server/zone/managers/creature/DnaManager.h"
#include "server/zone/objects/creature/events/SampleDeedTask.h"
#include "conf/ConfigManager.h"
#include "server/zone/objects/player/sui/listbox/SuiListBox.h"
#include "server/zone/objects/player/sui/callbacks/BreedPetDeedSuiCallback.h"
#include "server/zone/managers/crafting/labratories/Genetics.h"

void PetDeedImplementation::loadTemplateData(SharedObjectTemplate* templateData) {
	DeedImplementation::loadTemplateData(templateData);
	PetDeedTemplate* deedData = dynamic_cast<PetDeedTemplate*>(templateData);

	if (deedData == nullptr)
		return;

	controlDeviceObjectTemplate = deedData->getControlDeviceObjectTemplate();
	mobileTemplate = deedData->getMobileTemplate();

	// Frostfang Pup (Life Day festival): a ready-made level 60 pet. Its stats are the average for its level, so the game
	// does not flag it as an invalid pet when it is called.
	if (mobileTemplate == "frostfang_pup") {
		const int petLevel = 60;

		level = petLevel;

		int ham = DnaManager::instance()->valueForLevel(DnaManager::HAM_LEVEL, petLevel);
		health = ham;
		action = ham;
		mind = ham;

		regen = DnaManager::instance()->valueForLevel(DnaManager::REG_LEVEL, petLevel);
		float dps = DnaManager::instance()->valueForLevel(DnaManager::DPS_LEVEL, petLevel);

		damageMin = round((dps * 2.0) * 0.5);
		attackSpeed = 2.0;
		damageMax = round((dps * 2.0) * 1.5);
		chanceHit = DnaManager::instance()->valueForLevel(DnaManager::HIT_LEVEL, petLevel);

		fortitude = DnaManager::instance()->valueForLevel(DnaManager::ARM_LEVEL, petLevel);
		armor = fortitude / 500;

		// A young ice wampa: thick fur turns away blows and cold, lighter against energy, heat and stun.
		kinResist = 60;
		coldResist = 80;
		energyResist = 40;
		blastResist = 40;
		elecResist = 40;
		acidResist = 30;
		heatResist = 0;
		stunResist = 20;
		saberResist = 0;
	}
}

void PetDeedImplementation::fillAttributeList(AttributeListMessage* alm, CreatureObject* object) {
	DeedImplementation::fillAttributeList(alm, object);

	alm->insertAttribute("challenge_level", level);

	if (mobileTemplate == "frostfang_pup")
		alm->insertAttribute("description", "Calls a Frostfang pup as your pet (Life Day festival reward)");

	int eliteSlots = EliteGenome::eliteSlots(_this.getReferenceUnsafeStaticCast());

	if (eliteSlots > 0)
		alm->insertAttribute("Elite Genome", String::valueOf(eliteSlots) + " of " + String::valueOf(EliteGenome::SLOTS) + " (Master Creature Handler or Grey Jedi Grand Master)");
	int lineageGeneration = EliteGenome::generation(_this.getReferenceUnsafeStaticCast());

	if (lineageGeneration > 0) {
		int mutations = EliteGenome::numberData(_this.getReferenceUnsafeStaticCast(), EliteGenome::mutationsKey());
		String breeder = getLuaStringData(EliteGenome::breederKey());
		String lineage = "Generation " + String::valueOf(lineageGeneration);

		if (mutations > 0)
			lineage += ", " + String::valueOf(mutations) + (mutations == 1 ? " mutation" : " mutations");

		if (!breeder.isEmpty())
			lineage += ", bred by " + breeder;

		alm->insertAttribute("Lineage", lineage);
	}

	alm->insertAttribute("creature_health", health);
	alm->insertAttribute("creature_action", action);
	alm->insertAttribute("creature_mind", mind);

	// Armor Rating
	if (armor == 0)
		alm->insertAttribute("armor_rating", "None");
	else if (armor == 1)
		alm->insertAttribute("armor_rating", "Light");
	else if (armor == 2)
		alm->insertAttribute("armor_rating", "Medium");
	else if (armor == 3)
		alm->insertAttribute("armor_rating", "Heavy");

	// Resistances
	if (kinResist < 0)
		alm->insertAttribute("dna_comp_armor_kinetic", "Vulnerable");
	else
		alm->insertAttribute("dna_comp_armor_kinetic", kinResist);

	if (energyResist < 0)
		alm->insertAttribute("dna_comp_armor_energy", "Vulnerable");
	else
		alm->insertAttribute("dna_comp_armor_energy", energyResist);

	if (blastResist < 0)
		alm->insertAttribute("dna_comp_armor_blast", "Vulnerable");
	else
		alm->insertAttribute("dna_comp_armor_blast", blastResist);

	if (heatResist < 0)
		alm->insertAttribute("dna_comp_armor_heat", "Vulnerable");
	else
		alm->insertAttribute("dna_comp_armor_heat", heatResist);

	if (coldResist < 0)
		alm->insertAttribute("dna_comp_armor_cold", "Vulnerable");
	else
		alm->insertAttribute("dna_comp_armor_cold", coldResist);

	if (elecResist < 0)
		alm->insertAttribute("dna_comp_armor_electric", "Vulnerable");
	else
		alm->insertAttribute("dna_comp_armor_electric", elecResist);

	if (acidResist < 0)
		alm->insertAttribute("dna_comp_armor_acid", "Vulnerable");
	else
		alm->insertAttribute("dna_comp_armor_acid", acidResist);

	if (stunResist < 0)
		alm->insertAttribute("dna_comp_armor_stun", "Vulnerable");
	else
		alm->insertAttribute("dna_comp_armor_stun", stunResist);

	/*
	if (saberResist < 0)
		alm->insertAttribute("dna_comp_armor_saber", "Vulnerable");
	else
		alm->insertAttribute("dna_comp_armor_saber", saberResist);
	*/

	StringBuffer attdisplayValue;
	attdisplayValue << Math::getPrecision(attackSpeed, 2);

	StringBuffer hitdisplayValue;
	hitdisplayValue << Math::getPrecision(chanceHit, 2);
	alm->insertAttribute("creature_attack", attdisplayValue);
	alm->insertAttribute("creature_tohit", hitdisplayValue);

	int eliteHitSlots = EliteGenome::eliteSlots(_this.getReferenceUnsafeStaticCast());

	if (eliteHitSlots > 0) {
		StringBuffer eliteHit;
		eliteHit << Math::getPrecision(EliteGenome::eliteHitChance(eliteHitSlots, chanceHit), 2);
		alm->insertAttribute("Elite Accuracy", eliteHit.toString());
	}
	alm->insertAttribute("creature_damage", String::valueOf(damageMin) + " - " + String::valueOf(damageMax));

	if (special1 != "none" && special1 != "defaultattack") {
		String str = StringIdManager::instance()->getStringId(("@combat_effects:" + special1).hashCode()).toString();
		alm->insertAttribute("spec_atk_1", str);
	} else
		alm->insertAttribute("spec_atk_1", "---");

	if (special2 != "none" && special2 != "defaultattack") {
		String str = StringIdManager::instance()->getStringId(("@combat_effects:" + special2).hashCode()).toString();
		alm->insertAttribute("spec_atk_2", str);
	} else
		alm->insertAttribute("spec_atk_2", "---");

	CreatureTemplateManager* creatureTemplateManager = CreatureTemplateManager::instance();
	Reference<CreatureTemplate*> petTemplate = creatureTemplateManager->getTemplate(mobileTemplate.hashCode());

	bool allowRanged = false;
	if (petTemplate != nullptr) {
		if (petTemplate->getPrimaryWeapon() != petTemplate->getDefaultWeapon()) {
			allowRanged = true;
		}
	}

	if (ranged && allowRanged)
		alm->insertAttribute("dna_comp_ranged_attack", "Yes");
	else
		alm->insertAttribute("dna_comp_ranged_attack", "No");
}

void PetDeedImplementation::initializeTransientMembers() {
	DeedImplementation::initializeTransientMembers();
	setupAttacks();
	setLoggingName("PetDeed");

	// Elite genome deeds crafted before the resistance floors existed get them when they load.
	int eliteSlots = EliteGenome::eliteSlots(_this.getReferenceUnsafeStaticCast());

	if (eliteSlots > 0 && !generated) {
		float floor = EliteGenome::resistFloor(armor, eliteSlots);

		if (kinResist < floor) kinResist = floor;
		if (energyResist < floor) energyResist = floor;
		if (blastResist < floor) blastResist = floor;
		if (heatResist < floor) heatResist = floor;
		if (coldResist < floor) coldResist = floor;
		if (elecResist < floor) elecResist = floor;
		if (acidResist < floor) acidResist = floor;
		if (stunResist < floor) stunResist = floor;
	}
}

void PetDeedImplementation::setupAttacks() {
	attacks.removeAll();

	if (special1 != "none" && special1 != "defaultattack") {
		String args = "";
		if (special1.contains("creature") || special1.contains("poison") || special1.contains("disease")) {
			attacks.addAttack(special1, args);
		} else if (special1.contains("blind")) {
			attacks.addAttack(special1, "blindChance=50");
		} else if (special1.contains("dizzy")) {
			attacks.addAttack(special1, "dizzyChance=50");
		} else if (special1.contains("intimidation")) {
			attacks.addAttack(special1, "intimidationChance=50");
		} else if (special1.contains("stun")) {
			attacks.addAttack(special1, "stunChance=50");
		} else if (special1.contains("knockdown")) {
			attacks.addAttack(special1, "knockdownChance=50");
		} else if (special1.contains("posturedown")) {
			attacks.addAttack(special1, "postureDownChance=50");
		} else if (special1.contains("postureup")) {
			attacks.addAttack(special1, "postureUpChance=50");
		}
	}

	if (special2 != "none" && special2 != "defaultattack") {
		String args = "";
		if (special2.contains("creature") || special2.contains("poison") || special2.contains("disease")) {
			attacks.addAttack(special2, args);
		} else if (special2.contains("blind")) {
			attacks.addAttack(special2, "blindChance=50");
		} else if (special2.contains("dizzy")) {
			attacks.addAttack(special2, "dizzyChance=50");
		} else if (special2.contains("intimidation")) {
			attacks.addAttack(special2, "intimidationChance=50");
		} else if (special2.contains("stun")) {
			attacks.addAttack(special2, "stunChance=50");
		} else if (special2.contains("knockdown")) {
			attacks.addAttack(special2, "knockdownChance=50");
		} else if (special2.contains("posturedown")) {
			attacks.addAttack(special2, "postureDownChance=50");
		} else if (special2.contains("postureup")) {
			attacks.addAttack(special2, "postureUpChance=50");
		}
	}
}

const CreatureAttackMap* PetDeedImplementation::getAttacks() const {
	return &attacks;
}

String PetDeedImplementation::getTemplateName() const {
	CreatureTemplateManager* creatureTemplateManager = CreatureTemplateManager::instance();
	Reference<CreatureTemplate*> petTemplate = creatureTemplateManager->getTemplate(mobileTemplate.hashCode());

	if (petTemplate == nullptr) {
		return "";
	}

	String name = petTemplate->getObjectName();
	return name;
}

CreatureTemplate* PetDeedImplementation::getCreatureTemplate() const {
	CreatureTemplateManager* creatureTemplateManager = CreatureTemplateManager::instance();

	if (creatureTemplateManager == nullptr)
		return nullptr;

	Reference<CreatureTemplate*> petTemplate = creatureTemplateManager->getTemplate(mobileTemplate.hashCode());

	return petTemplate;
}

int PetDeedImplementation::calculatePetLevel() {
	// Regenerate the LEvel
	int effective = (int)(((fortitude - (armor * 500)) / 50) * 5);
	int dps = ((damageMax + damageMin) / 2.0f) / attackSpeed;
	int avgHam = (health + action + mind) / 3;

	if (regen == 0) {
		regen = avgHam / 10;
	}
	return Genetics::calculateAgentLevel(avgHam, dps, chanceHit, regen, armor, effective, kinResist, energyResist, blastResist, heatResist, coldResist, elecResist, acidResist, stunResist);
}

void PetDeedImplementation::updateCraftingValues(CraftingValues* values, bool firstUpdate) {
	ManagedReference<ManufactureSchematic*> manufact = values->getManufactureSchematic();
	float clFactor = 0;

	if (manufact == nullptr) {
		String templateName;
		SharedObjectTemplate* templ = getObjectTemplate();

		if (templ != nullptr) {
			templateName = templ->getFullTemplateString();
		}

		error("null manufacture schematic in PetDeedImplementation::updateCraftingValues for " + templateName);

		return;
	}

	// info(true) << "PetDeedImplementation::updateCraftingValues with Ingedient Slot Count: " << manufact->getSlotCount();

	for (int i = 0; i < manufact->getSlotCount(); ++i) {
		// Dna Component Slots
		Reference<IngredientSlot*> ingredSlot = manufact->getSlot(i);

		if (!ingredSlot->isComponentSlot())
			continue;

		ComponentSlot* componentSlot = cast<ComponentSlot*>(ingredSlot.get());

		if (componentSlot == nullptr)
			continue;

		ManagedReference<TangibleObject*> tanO = componentSlot->getPrototype();

		if (tanO == nullptr || tanO->getGameObjectType() != SceneObjectType::GENETICCOMPONENT)
			continue;

		ManagedReference<GeneticComponent*> component = cast<GeneticComponent*>(tanO.get());

		if (component == nullptr)
			continue;

		// Now we can input the values from the Genetic Component
		clFactor = component->getLevel();

		if (EliteGenome::isElite(component))
			setLuaStringData(EliteGenome::key(), String::valueOf(EliteGenome::eliteSlots(component)));
		else
			deleteLuaStringData(EliteGenome::key());

		quality = component->getQuality();
		chanceHit = component->getHit();
		attackSpeed = component->getSpeed();

		damageMin = component->getMinDamage();
		damageMax = component->getMaxDamage();

		// Armor
		armor = component->getArmor();

		// Resistances
		kinResist = round(component->getKinetic());
		energyResist = round(component->getEnergy());
		blastResist = round(component->getBlast());
		coldResist = round(component->getCold());
		heatResist = round(component->getHeat());
		elecResist = round(component->getElectrical());
		acidResist = round(component->getAcid());
		stunResist = round(component->getStun());
		saberResist = round(component->getSaber());

		// HAM
		health = component->getHealth();
		action = component->getAction();
		mind = component->getMind();

		// Special Attacks
		special1 = component->getSpecial1();
		special2 = component->getSpecial2();
		ranged = component->getRanged();

		// Attributes
		cleverness = component->getCleverness();
		endurance = component->getEndurance();
		fierceness = component->getFierceness();
		power = component->getPower();
		intellect = component->getIntellect();
		courage = component->getCourage();
		dependability = component->getDependability();
		dexterity = component->getDexterity();
		fortitude = component->getFortitude();
		hardiness = component->getHardiness();

		if (component->isSpecialResist(SharedWeaponObjectTemplate::STUN)) {
			setSpecialResist(SharedWeaponObjectTemplate::STUN);
			// info(true) << "setting special resist STUN";
		}

		if (component->isSpecialResist(SharedWeaponObjectTemplate::KINETIC)) {
			setSpecialResist(SharedWeaponObjectTemplate::KINETIC);
			// info(true) << "setting special resist KINETIC";
		}

		if (component->isSpecialResist(SharedWeaponObjectTemplate::ENERGY)) {
			setSpecialResist(SharedWeaponObjectTemplate::ENERGY);
			//info(true) << "setting special resist ENERGY";
		}

		if (component->isSpecialResist(SharedWeaponObjectTemplate::BLAST)) {
			setSpecialResist(SharedWeaponObjectTemplate::BLAST);
			// info(true) << "setting special resist BLAST";
		}

		if (component->isSpecialResist(SharedWeaponObjectTemplate::HEAT)) {
			setSpecialResist(SharedWeaponObjectTemplate::HEAT);
			// info(true) << "setting special resist HEAT";
		}

		if (component->isSpecialResist(SharedWeaponObjectTemplate::COLD)) {
			setSpecialResist(SharedWeaponObjectTemplate::COLD);
			// info(true) << "setting special resist COLD";
		}

		if (component->isSpecialResist(SharedWeaponObjectTemplate::ELECTRICITY)) {
			setSpecialResist(SharedWeaponObjectTemplate::ELECTRICITY);
			// info(true) << "setting special resist ELECTRICITY";
		}

		if (component->isSpecialResist(SharedWeaponObjectTemplate::ACID)) {
			setSpecialResist(SharedWeaponObjectTemplate::ACID);
			// info(true) << "setting special resist ACID";
		}

		// Calculate and set level
		level = Genetics::calculatePetLevel(component);
	}

	CreatureTemplateManager* creatureTemplateManager = CreatureTemplateManager::instance();
	Reference<CreatureTemplate*> petTemplate = creatureTemplateManager->getTemplate(mobileTemplate.hashCode());

	if (petTemplate != nullptr) {
		// get min CL from the template
		int skinFactor = petTemplate->getLevel();

		if (level < skinFactor) {
			level = skinFactor;
		}
	}

	// setup attack map
	setupAttacks();
}

void PetDeedImplementation::fillObjectMenuResponse(ObjectMenuResponse* menuResponse, CreatureObject* player) {
	DeedImplementation::fillObjectMenuResponse(menuResponse, player);

	if (isASubChildOf(player))
		menuResponse->addRadialMenuItem(20, 3, "@pet/pet_menu:menu_tame");
	// Bio engineers can sample a deed
	if (player->hasSkill("outdoors_bio_engineer_novice") && isASubChildOf(player))
		menuResponse->addRadialMenuItem(21, 3, "@sui:harvest_dna");

	// Master Bio-Engineers can breed an elite deed with another one
	if (!generated && EliteGenome::isElite(_this.getReferenceUnsafeStaticCast()) && EliteGenome::canBreed(player) && isASubChildOf(player)
		&& ConfigManager::instance()->getBool("Core3.CustomEliteBreeding", false) && ConfigManager::instance()->getBool("Core3.CustomContentEnabled", true))
		menuResponse->addRadialMenuItem(22, 3, "Breed");
}

int PetDeedImplementation::handleObjectMenuSelect(CreatureObject* player, byte selectedID) {
	if (selectedID == 22) {
		sendBreedList(player);
		return 0;
	}

	if (selectedID == 21) {
		if (generated || !player->hasSkill("outdoors_bio_engineer_novice") || !isASubChildOf(player))
			return 1;

		if (player->isRidingMount()) {
			player->sendSystemMessage("You cannot sample DNA while mounted");
			return 1;
		}

		if (player->getPendingTask("sampledeed") != nullptr) {
			player->sendSystemMessage("@bio_engineer:harvest_dna_already_harvesting");
			return 1;
		}
		int skillMod = player->getSkillMod("dna_harvesting");
		bool eliteSample = EliteGenome::isElite(_this.getReferenceUnsafeStaticCast()) && EliteGenome::canSampleDeed(player, level);

		if (skillMod < 1 || (!eliteSample && level > skillMod + 15)) {
			player->sendSystemMessage("@bio_engineer:harvest_dna_skill_too_low");
			return 1;
		}

		Locker clocker(_this.getReferenceUnsafeStaticCast());

		Reference<SampleDeedTask*> task = new SampleDeedTask(_this.getReferenceUnsafeStaticCast(), player);

		player->addPendingTask("sampledeed", task, 0);
		return 0;
	} else if (selectedID == 20) {
		if (generated || !isASubChildOf(player))
			return 1;

		auto zone = player->getZone();

		if (zone == nullptr)
			return 1;

		if (player->isInCombat() || player->getParentRecursively(SceneObjectType::BUILDING) != nullptr) {
			player->sendSystemMessage("@pet/pet_menu:cant_call"); // You can only unpack vehicles while Outside and not in Combat.
			return 1;
		}

		ManagedReference<SceneObject*> datapad = player->getSlottedObject("datapad");

		if (datapad == nullptr) {
			player->sendSystemMessage("Datapad doesn't exist when trying to call pet");
			return 1;
		}
		if (datapad->getContainerObjectsSize() >= datapad->getContainerVolumeLimit()) {
			player->sendSystemMessage("@faction_recruiter:datapad_full"); // Your datapad is full. You must first free some space.
			return 1;
		}
		// Does the player have room
		ManagedReference<PlayerManager*> playerManager = player->getZoneServer()->getPlayerManager();

		int numberStored = 0;
		int maxStoredPets = playerManager->getBaseStoredCreaturePets() + player->getSkillMod("stored_pets");

		for (int i = 0; i < datapad->getContainerObjectsSize(); ++i) {
			ManagedReference<SceneObject*> object = datapad->getContainerObject(i);

			if (object != nullptr && object->isPetControlDevice()) {
				PetControlDevice* device = cast<PetControlDevice*>(object.get());

				if (device->getPetType() == PetManager::CREATUREPET) {
					if (++numberStored >= maxStoredPets) {
						player->sendSystemMessage("@pet/pet_menu:sys_too_many_stored"); // There are too many pets stored in this container. Release some of them to make room for more.
						return 1;
					}
				}
			}
		}

		// Can the player control it
		ManagedReference<PlayerObject*> ghost = player->getPlayerObject();

		// Elite genome pets answer only to Master Creature Handlers and Grey Jedi Grand Masters, and skip the control
		// level and aggressive creature checks.
		bool elite = EliteGenome::isElite(_this.getReferenceUnsafeStaticCast());

		if (elite && !EliteGenome::canControl(player)) {
			player->sendSystemMessage(EliteGenome::cannotControlMessage());
			return 1;
		}

		int currentlySpawned = 0;
		int spawnedLevel = 0;
		// The Frostfang Pup (Life Day festival) can be used by anyone: no creature handling skill or control level.
		bool openPet = (mobileTemplate == "frostfang_pup");
		int cLevel = (elite || openPet) ? 0 : level;
		int maxPets = player->getSkillMod("keep_creature");
		int maxLevelofPets = player->getSkillMod("tame_level");

		if (maxPets < 1 && (elite || openPet))
			maxPets = 1;

		for (int i = 0; i < ghost->getActivePetsSize(); ++i) {
			ManagedReference<AiAgent*> object = ghost->getActivePet(i);

			if (object != nullptr && object->isCreature()) {
				if (++currentlySpawned >= maxPets) {
					player->sendSystemMessage("@pet/pet_menu:too_many"); // You can't control any more pets. Store one first
					return 1;
				}

				if (!EliteGenome::isElitePet(object))
					spawnedLevel += object->getLevel();

				if (!elite && !openPet && (spawnedLevel + cLevel) > maxLevelofPets) {
					player->sendSystemMessage("Taming this pet would exceed your control level ability.");
					return 1;
				}
			}
		}

		Reference<CreatureManager*> creatureManager = zone->getCreatureManager();

		if (creatureManager == nullptr) {
			player->sendSystemMessage("Internal Pet Deed Error #307");
			return 1;
		}

		CreatureTemplateManager* creatureTemplateManager = CreatureTemplateManager::instance();
		Reference<CreatureTemplate*> petTemplate = creatureTemplateManager->getTemplate(mobileTemplate.hashCode());

		if (petTemplate == nullptr) {
			player->sendSystemMessage("wrong pet template;mobileTemplate=[" + mobileTemplate + "]");
			return 1;
		}

		bool isVicious = petTemplate->getPvpBitmask() & ObjectFlag::AGGRESSIVE;

		if (!elite && !openPet && (level > 10 || isVicious)) {
			if (!player->hasSkill("outdoors_creaturehandler_novice") || (level > maxLevelofPets)) {
				player->sendSystemMessage("@pet/pet_menu:sys_lack_skill"); // You lack the skill to be able to tame that creature.
				return 1;
			}

			if (isVicious && player->getSkillMod("tame_aggro") < 1) {
				player->sendSystemMessage("@pet/pet_menu:sys_lack_skill"); // You lack the skill to be able to tame that creature.
				return 1;
			}
		}

		// All checks complete, lets setup the control device and do it.
		ManagedReference<PetControlDevice*> controlDevice = (server->getZoneServer()->createObject(controlDeviceObjectTemplate.hashCode(), 1)).castTo<PetControlDevice*>();

		if (controlDevice == nullptr) {
			player->sendSystemMessage("wrong pet control device;controlDevice=[" + controlDeviceObjectTemplate + "]");
			return 1;
		}

		Locker locker(controlDevice);

		String templateToSpawn = creatureManager->getTemplateToSpawn(mobileTemplate.hashCode());
		ManagedReference<CreatureObject*> creatureObject = creatureManager->createCreature(templateToSpawn.hashCode(), true, 0);

		if (creatureObject == nullptr) {
			controlDevice->destroyObjectFromDatabase(true);
			player->sendSystemMessage("wrong pet template;mobileTemplate=[" + mobileTemplate + "]");
			return 1;
		}

		Locker clocker(creatureObject, player);

		ManagedReference<Creature*> pet = creatureObject.castTo<Creature*>();

		if (pet == nullptr) {
			controlDevice->destroyObjectFromDatabase(true);
			creatureObject->destroyObjectFromDatabase(true);
			player->sendSystemMessage("Internal Pet Deed Error #348");
			return 1;
		}

		pet->setPetDeed(_this.getReferenceUnsafeStaticCast());
		pet->loadTemplateData(petTemplate);
		// a pet template with its own name (the Frostfang Pup) keeps it; the others are named from their creature string
		if (petTemplate->getCustomName().isEmpty())
			pet->setCustomObjectName(StringIdManager::instance()->getStringId(*pet->getObjectName()), true);
		pet->createChildObjects();
		pet->setBaby(false);

		// Equip the pets primary weapon in order to show their attacks on the control device
		pet->equipPrimaryWeapon();

		// update base stats on the pet now
		// We will store the deed pointer to the aiagent before serialization

		// then this is complete
		StringId s;
		s.setStringId(pet->getObjectName()->getFullPath());
		controlDevice->setControlledObject(pet);
		controlDevice->setObjectName(s, false);

		// a pet with its own name (the Frostfang Pup) names its control device too; the creature string it has none of
		// would leave the datapad showing the template path
		if (!petTemplate->getCustomName().isEmpty())
			controlDevice->setCustomObjectName(UnicodeString(petTemplate->getCustomName()), false);
		controlDevice->setPetType(PetManager::CREATUREPET);
		controlDevice->setMaxVitality(100);
		controlDevice->setVitality(100);
		controlDevice->setGrowthStage(1);
		controlDevice->updateStatus(1);

		if (!datapad->transferObject(controlDevice, -1)) {
			controlDevice->destroyObjectFromDatabase(true);
			return 1;
		}

		datapad->broadcastObject(controlDevice, true);
		controlDevice->growPet(player, true);
		controlDevice->callObject(player);

		// Remove the deed from it's container.
		ManagedReference<SceneObject*> deedContainer = getParent().get();

		if (deedContainer != nullptr) {
			destroyObjectFromWorld(true);
		}

		// Copy color customization from deed to pet for pet hue
		CustomizationVariables* customVars = getCustomizationVariables();

		if (customVars != nullptr) {
			int hueVal = 0;

			for (int i = 0; i < customVars->size(); ++i) {
				uint8 id = customVars->elementAt(i).getKey();
				String name = CustomizationIdManager::instance()->getCustomizationVariable(id);

				if (!name.contains("index_color"))
					continue;

				int16 val = customVars->elementAt(i).getValue();

				if (val <= hueVal)
					continue;

				hueVal = val;
			}

			pet->setHue(hueVal);
		}

		generated = true;
		player->sendSystemMessage("@pet/pet_menu:device_added"); // "A control device has been added to your datapad."
		return 0;
	}

	return DeedImplementation::handleObjectMenuSelect(player, selectedID);
}

bool PetDeedImplementation::isSpecialResist(unsigned int type) const {
	return specialResists & type;
}

void PetDeedImplementation::setSpecialResist(unsigned int type) {
	if (!(specialResists & type))
		specialResists |= type;
}

void PetDeedImplementation::adjustPetLevel(CreatureObject* player, CreatureObject* pet) {
	int newLevel = calculatePetLevel();

	if (newLevel < 1 || newLevel > 75) {
		player->sendSystemMessage("@bio_engineer:pet_sui_fix_error");
		return;
	}

	level = newLevel;
	pet->reloadTemplate();
	player->sendSystemMessage("@bio_engineer:pet_sui_level_fixed");
}

bool PetDeedImplementation::adjustPetStats(CreatureObject* player, CreatureObject* pet) {
	int oldLevel = level;
	if (oldLevel < 1) {
		player->sendSystemMessage("@bio_engineer:pet_sui_fix_error");
		return false;
	}

	if (oldLevel > 75) {
		oldLevel = 75;
	}

	int ham = DnaManager::instance()->valueForLevel(DnaManager::HAM_LEVEL, oldLevel);
	health = ham;
	action = ham;
	mind = ham;

	regen = DnaManager::instance()->valueForLevel(DnaManager::REG_LEVEL, oldLevel);
	float dps = DnaManager::instance()->valueForLevel(DnaManager::DPS_LEVEL, oldLevel);

	damageMin = round((dps * 2.0) * 0.5);
	attackSpeed = 2.0;
	damageMax = round((dps * 2.0) * 1.5);
	chanceHit = DnaManager::instance()->valueForLevel(DnaManager::HIT_LEVEL, oldLevel);

	// Adjust Armor Now
	fortitude = DnaManager::instance()->valueForLevel(DnaManager::ARM_LEVEL, oldLevel);
	armor = fortitude / 500;
	float effectiveness = (int)(((fortitude - (armor * 500)) / 50) * 5);
	if (!isSpecialResist(SharedWeaponObjectTemplate::KINETIC) && kinResist > 0)
		kinResist = effectiveness;
	if (!isSpecialResist(SharedWeaponObjectTemplate::ACID) && acidResist > 0)
		acidResist = effectiveness;
	if (!isSpecialResist(SharedWeaponObjectTemplate::BLAST) && blastResist > 0)
		blastResist = effectiveness;
	if (!isSpecialResist(SharedWeaponObjectTemplate::COLD) && coldResist > 0)
		coldResist = effectiveness;
	if (!isSpecialResist(SharedWeaponObjectTemplate::ELECTRICITY) && elecResist > 0)
		elecResist = effectiveness;
	if (!isSpecialResist(SharedWeaponObjectTemplate::ENERGY) && energyResist > 0)
		energyResist = effectiveness;
	if (!isSpecialResist(SharedWeaponObjectTemplate::HEAT) && heatResist > 0)
		heatResist = effectiveness;
	if (!isSpecialResist(SharedWeaponObjectTemplate::LIGHTSABER) && saberResist > 0)
		saberResist = effectiveness;
	if (!isSpecialResist(SharedWeaponObjectTemplate::STUN) && stunResist > 0)
		stunResist = effectiveness;

	// ensure the stats are set
	pet->reloadTemplate();

	player->sendSystemMessage("@bio_engineer:pet_sui_stats_fixed");
	return true;
}

// ---- Elite breeding ----

static bool breedingAllowed(CreatureObject* player, PetDeed* deed) {
	auto config = ConfigManager::instance();

	if (!config->getBool("Core3.CustomContentEnabled", true) || !config->getBool("Core3.CustomEliteBreeding", false))
		return false;

	if (player == nullptr || !EliteGenome::canBreed(player)) {
		if (player != nullptr)
			player->sendSystemMessage("Only a Master Bio-Engineer can breed elite pets.");

		return false;
	}

	return deed != nullptr && EliteGenome::isElite(deed) && !deed->isGenerated() && deed->isASubChildOf(player);
}

static String deedLabel(PetDeed* deed) {
	String label = deed->getDisplayedName() + " - level " + String::valueOf(deed->getLevel()) + ", "
		+ String::valueOf(deed->getHealth()) + " health, " + String::valueOf(deed->getMinDamage()) + " to " + String::valueOf(deed->getMaxDamage()) + " damage";

	int generation = EliteGenome::generation(deed);

	if (generation > 0)
		label += ", generation " + String::valueOf(generation);

	return label;
}

void PetDeedImplementation::sendBreedList(CreatureObject* player) {
	if (!breedingAllowed(player, _this.getReferenceUnsafeStaticCast()))
		return;

	ManagedReference<SceneObject*> inventory = player->getSlottedObject("inventory");
	ManagedReference<PlayerObject*> ghost = player->getPlayerObject();
	ZoneServer* server = player->getZoneServer();

	if (inventory == nullptr || ghost == nullptr || server == nullptr)
		return;

	ManagedReference<SuiListBox*> box = new SuiListBox(player, 0);
	box->setCallback(new BreedPetDeedSuiCallback(server));
	box->setPromptTitle("Breed Elite Pets");
	box->setPromptText("Choose the partner for " + deedLabel(_this.getReferenceUnsafeStaticCast()) + ".\n\n"
		"BOTH deeds are used up. This deed becomes the offspring (its species), taking the better of each parent's stats plus "
		+ String::valueOf(EliteGenome::GENERATION_BONUS_PERCENT) + "% for the new generation, with a "
		+ String::valueOf(EliteGenome::MUTATION_CHANCE_PERCENT) + "% chance of a mutation (a further "
		+ String::valueOf(EliteGenome::MUTATION_BONUS_PERCENT) + "%). It costs " + String::valueOf(EliteGenome::BREED_COST_CREDITS) + " credits.");
	box->setUsingObject(_this.getReferenceUnsafeStaticCast());
	box->setCancelButton(true, "@cancel");
	box->setOkButton(true, "@ok");

	int listed = 0;

	for (int i = 0; i < inventory->getContainerObjectsSize(); ++i) {
		ManagedReference<SceneObject*> object = inventory->getContainerObject(i);

		if (object == nullptr || object == _this.getReferenceUnsafeStaticCast() || object->getGameObjectType() != SceneObjectType::PETDEED)
			continue;

		PetDeed* other = cast<PetDeed*>(object.get());

		if (other == nullptr || other->isGenerated() || !EliteGenome::isElite(other))
			continue;

		box->addMenuItem(deedLabel(other), other->getObjectID());
		listed++;
	}

	if (listed == 0) {
		player->sendSystemMessage("You need another elite pet deed in your inventory to breed with.");
		return;
	}

	ghost->addSuiBox(box);
	player->sendMessage(box->generateMessage());
}

static int better(int a, int b) {
	return a > b ? a : b;
}

static float betterFloat(float a, float b) {
	return a > b ? a : b;
}

bool PetDeedImplementation::breedWith(CreatureObject* player, PetDeed* partner) {
	PetDeed* self = _this.getReferenceUnsafeStaticCast();

	if (partner == nullptr || partner == self || !breedingAllowed(player, self))
		return false;

	if (!partner->isASubChildOf(player) || partner->isGenerated() || !EliteGenome::isElite(partner)) {
		player->sendSystemMessage("That deed can't be bred.");
		return false;
	}

	if (player->getCashCredits() + player->getBankCredits() < EliteGenome::BREED_COST_CREDITS) {
		player->sendSystemMessage("Breeding costs " + String::valueOf(EliteGenome::BREED_COST_CREDITS) + " credits (cash and bank together).");
		return false;
	}

	Locker locker(self, player);
	Locker crossLocker(partner, self);

	int newGeneration = better(EliteGenome::generation(self), EliteGenome::generation(partner)) + 1;

	if (newGeneration > EliteGenome::MAX_GENERATION) {
		player->sendSystemMessage("These bloodlines can't be taken any further.");
		return false;
	}

	// pay: cash first, the rest from the bank
	int cost = EliteGenome::BREED_COST_CREDITS;
	int cash = player->getCashCredits();

	if (cash >= cost) {
		player->subtractCashCredits(cost);
	} else {
		player->subtractCashCredits(cash);
		player->subtractBankCredits(cost - cash);
	}

	bool mutation = System::random(99) < EliteGenome::MUTATION_CHANCE_PERCENT;
	float scale = 1.0f + (EliteGenome::GENERATION_BONUS_PERCENT + (mutation ? EliteGenome::MUTATION_BONUS_PERCENT : 0)) / 100.0f;

	level = better(level, partner->getLevel());
	health = better(health, partner->getHealth()) * scale;
	action = better(action, partner->getAction()) * scale;
	mind = better(mind, partner->getMind()) * scale;
	damageMin = better(damageMin, partner->getMinDamage()) * scale;
	damageMax = better(damageMax, partner->getMaxDamage()) * scale;
	armor = better(armor, partner->getArmor());
	kinResist = betterFloat(kinResist, partner->getKinetic());
	energyResist = betterFloat(energyResist, partner->getEnergy());
	blastResist = betterFloat(blastResist, partner->getBlast());
	coldResist = betterFloat(coldResist, partner->getCold());
	heatResist = betterFloat(heatResist, partner->getHeat());
	elecResist = betterFloat(elecResist, partner->getElectric());
	acidResist = betterFloat(acidResist, partner->getAcid());
	stunResist = betterFloat(stunResist, partner->getStun());

	int slots = better(EliteGenome::eliteSlots(self), EliteGenome::eliteSlots(partner));
	int mutations = better(EliteGenome::numberData(self, EliteGenome::mutationsKey()), EliteGenome::numberData(partner, EliteGenome::mutationsKey())) + (mutation ? 1 : 0);

	setLuaStringData(EliteGenome::key(), String::valueOf(slots));
	setLuaStringData(EliteGenome::generationKey(), String::valueOf(newGeneration));
	setLuaStringData(EliteGenome::mutationsKey(), String::valueOf(mutations));
	setLuaStringData(EliteGenome::breederKey(), player->getFirstName());

	partner->destroyObjectFromWorld(true);
	partner->destroyObjectFromDatabase(true);

	player->sendSystemMessage(mutation ? "The offspring is a mutation, stronger than either parent! It is generation " + String::valueOf(newGeneration) + "."
		: "The offspring is generation " + String::valueOf(newGeneration) + ".");

	// refresh the deed's name/attributes for the client
	sendAttributeListTo(player);

	return true;
}
