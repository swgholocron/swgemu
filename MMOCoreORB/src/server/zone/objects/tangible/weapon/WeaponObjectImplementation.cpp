/*
 * WeaponObjectImplementation.cpp
 *
 *  Created on: 30/07/2009
 *      Author: victor
 */

#include "server/zone/objects/tangible/weapon/LightsaberAttunement.h"
#include "server/zone/objects/tangible/AccountBinding.h"
#include "server/zone/objects/tangible/weapon/WeaponObject.h"
#include "server/zone/objects/player/GreyJedi.h"
#include "server/zone/packets/tangible/WeaponObjectMessage3.h"
#include "server/zone/packets/tangible/WeaponObjectMessage6.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/packets/scene/AttributeListMessage.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "templates/tangible/SharedWeaponObjectTemplate.h"
#include "templates/manager/TemplateManager.h"
#include "server/zone/objects/manufactureschematic/craftingvalues/CraftingValues.h"
#include "server/zone/objects/tangible/powerup/PowerupObject.h"
#include "server/zone/objects/tangible/component/lightsaber/LightsaberCrystalComponent.h"
#include "server/zone/packets/object/WeaponRanges.h"
#include "server/zone/ZoneProcessServer.h"
#include "server/zone/managers/player/PlayerMap.h"
#include "server/chat/ChatManager.h"
#include "conf/ConfigManager.h"
#include "server/zone/objects/tangible/attachment/Attachment.h"
#include "server/zone/objects/manufactureschematic/ManufactureSchematic.h"
#include "server/zone/objects/draftschematic/DraftSchematic.h"
#include "server/zone/objects/tangible/wearables/ModSortingHelper.h"
#include "server/zone/objects/transaction/TransactionLog.h"


void WeaponObjectImplementation::initializeTransientMembers() {
	TangibleObjectImplementation::initializeTransientMembers();

	weaponTemplate = dynamic_cast<SharedWeaponObjectTemplate*>(TemplateManager::instance()->getTemplate(serverObjectCRC));

	setLoggingName("WeaponObject");

	if(damageSlice > 1.5 || damageSlice < 1) {
		damageSlice = 1;
	}

	if(speedSlice > 1.0 || speedSlice < .5) {
		speedSlice = 1;
	}
}

void WeaponObjectImplementation::notifyLoadFromDatabase() {
	if (forceCost != 0) {
		saberForceCost = forceCost;
		forceCost = 0;
	}

	TangibleObjectImplementation::notifyLoadFromDatabase();

	// One time reroll of every Gen 5 crafted saber into the Gen 5 damage ranges (crystal damage stays on top)
	if (!gen5Rerolled) {
		gen5Rerolled = true;

		SharedObjectTemplate* tmpl = getObjectTemplate();

		if (tmpl != nullptr && isJediWeapon()) {
			String path = tmpl->getFullTemplateString();

			if (path.contains("_gen5") || path.contains("pvp_bf")) {
				float crystalDamage = 0;

				for (int i = 0; i < getContainerObjectsSize(); ++i) {
					ManagedReference<LightsaberCrystalComponent*> crystal = getContainerObject(i).castTo<LightsaberCrystalComponent*>();

					if (crystal != nullptr && crystal->getDamage() > 0)
						crystalDamage += crystal->getDamage();
				}

				setMinDamage(281 + System::random(294 - 281) + crystalDamage);
				setMaxDamage(381 + System::random(406 - 381) + crystalDamage);
			}
		}
	}

	// Umakk's and Adeen's sabers were missed by the first reroll: same one time reroll into the Gen 5 ranges
	if (!umakkRerolled) {
		umakkRerolled = true;

		SharedObjectTemplate* tmpl = getObjectTemplate();

		if (tmpl != nullptr && isJediWeapon()) {
			String path = tmpl->getFullTemplateString();

			if (path.contains("lightsaber_umakk") || path.contains("lightsaber_adeen")) {
				float crystalDamage = 0;

				for (int i = 0; i < getContainerObjectsSize(); ++i) {
					ManagedReference<LightsaberCrystalComponent*> crystal = getContainerObject(i).castTo<LightsaberCrystalComponent*>();

					if (crystal != nullptr && crystal->getDamage() > 0)
						crystalDamage += crystal->getDamage();
				}

				setMinDamage(281 + System::random(294 - 281) + crystalDamage);
				setMaxDamage(381 + System::random(406 - 381) + crystalDamage);
			}
		}
	}

	if (isJediWeapon()) {
		// A color crystal that rolled its tuning damage on load never reached the blade
		for (int i = 0; i < getContainerObjectsSize(); ++i) {
			ManagedReference<LightsaberCrystalComponent*> crystal = getContainerObject(i).castTo<LightsaberCrystalComponent*>();

			if (crystal != nullptr && crystal->hasPendingTuningDamage()) {
				setMinDamage(getMinDamage() + crystal->getDamage());
				setMaxDamage(getMaxDamage() + crystal->getDamage());
				crystal->setTuningDamagePending(false);
			}
		}
	}
}

void WeaponObjectImplementation::loadTemplateData(SharedObjectTemplate* templateData) {
	TangibleObjectImplementation::loadTemplateData(templateData);

	weaponTemplate = dynamic_cast<SharedWeaponObjectTemplate*>(templateData);

	certified = false;

	// Newly made weapons already use the current stats; only weapons saved before get the one time Gen 5 reroll
	gen5Rerolled = true;
	umakkRerolled = true;

	attackType = weaponTemplate->getAttackType();
	weaponEffect =  weaponTemplate->getWeaponEffect();
	weaponEffectIndex = weaponTemplate->getWeaponEffectIndex();

	damageType = weaponTemplate->getDamageType();

	armorPiercing = weaponTemplate->getArmorPiercing();

	healthAttackCost = weaponTemplate->getHealthAttackCost();
	actionAttackCost = weaponTemplate->getActionAttackCost();
	mindAttackCost = weaponTemplate->getMindAttackCost();
	saberForceCost = weaponTemplate->getForceCost();

	pointBlankAccuracy = weaponTemplate->getPointBlankAccuracy();
	pointBlankRange = weaponTemplate->getPointBlankRange();

	idealRange = weaponTemplate->getIdealRange();
	idealAccuracy = weaponTemplate->getIdealAccuracy();

	int templateMaxRange = weaponTemplate->getMaxRange();

	if (templateMaxRange > 5 )
		maxRange = templateMaxRange;

	maxRangeAccuracy = weaponTemplate->getMaxRangeAccuracy();

	minDamage = weaponTemplate->getMinDamage();
	maxDamage = weaponTemplate->getMaxDamage();

	woundsRatio = weaponTemplate->getWoundsRatio();

	damageRadius = weaponTemplate->getArea();

	float templateAttackSpeed = weaponTemplate->getAttackSpeed();

	if (templateAttackSpeed > 1)
		attackSpeed = templateAttackSpeed;

	if (!isJediWeapon()) {
		setSliceable(true);
	} else if (isJediWeapon()) {
		setSliceable(false);
	}
}

void WeaponObjectImplementation::sendContainerTo(CreatureObject* player) {
	if (isJediWeapon()) {

		ManagedReference<SceneObject*> saberInv = getSlottedObject("saber_inv");

		// Sabers made before their template had a crystal container (e.g. the Bloodfin sabers, or any saber whose
		// container failed to attach) have no saber_inv. Build it now from the template so they can be opened.
		if (saberInv == nullptr && templateObject != nullptr && templateObject->getChildObjectsSize() > 0) {
			createChildObjects();

			saberInv = getSlottedObject("saber_inv");

			if (saberInv == nullptr) {
				error() << "sendContainerTo: could not create saber_inv for " << getObjectID() << " (" << templateObject->getFullTemplateString() << ")";
			}
		}

		if (saberInv == nullptr) {
			player->sendSystemMessage("This lightsaber has no crystal container.");
		} else {
			// A saber whose template now gives it a bigger crystal container (Gen 5: 6 slots, Gen 6: 7) still holds its old,
			// smaller one. An empty one is swapped for the new one; one holding crystals must be emptied first.
			if (templateObject != nullptr && templateObject->getChildObjectsSize() > 0) {
				const ChildObject* wanted = templateObject->getChildObject(0);

				if (wanted != nullptr && saberInv->getServerObjectCRC() != wanted->getTemplateFile().hashCode()) {
					if (saberInv->getContainerObjectsSize() > 0) {
						player->sendSystemMessage("This lightsaber has a bigger crystal container available: take out its crystals and pearls, then open it again to upgrade it.");
					} else {
						Locker locker(_this.getReferenceUnsafeStaticCast());

						saberInv->sendDestroyTo(player);
						removeObject(saberInv, nullptr, false);
						removeChildObject(saberInv);
						saberInv->destroyObjectFromDatabase(true);

						createChildObjects();

						saberInv = getSlottedObject("saber_inv");

						if (saberInv == nullptr) {
							player->sendSystemMessage("This lightsaber has no crystal container.");
							return;
						}
					}
				}
			}

			saberInv->sendDestroyTo(player);
			//saberInv->closeContainerTo(player, true);

			saberInv->sendWithoutContainerObjectsTo(player);
			saberInv->openContainerTo(player);
		}

	}
}

void WeaponObjectImplementation::createChildObjects() {
	// Create any child objects in a weapon.
	ZoneServer* zoneServer = server->getZoneServer();

	for (int i = 0; i < templateObject->getChildObjectsSize(); ++i) {
		const ChildObject* child = templateObject->getChildObject(i);

		if (child == nullptr)
			continue;

		ManagedReference<SceneObject*> obj = zoneServer->createObject(
				child->getTemplateFile().hashCode(), getPersistenceLevel());

		if (obj == nullptr)
			continue;

		ContainerPermissions* permissions = obj->getContainerPermissionsForUpdate();
		permissions->setOwner(getObjectID());
		permissions->setInheritPermissionsFromParent(true);
		permissions->setDefaultDenyPermission(ContainerPermissions::MOVECONTAINER);
		permissions->setDenyPermission("owner", ContainerPermissions::MOVECONTAINER);

		if (!transferObject(obj, child->getContainmentType())) {
			obj->destroyObjectFromDatabase(true);
			continue;
		}

		childObjects.put(obj);

		obj->initializeChildObject(_this.getReferenceUnsafeStaticCast());
	}

}

void WeaponObjectImplementation::sendBaselinesTo(SceneObject* player) {
	BaseMessage* weao3 = new WeaponObjectMessage3(_this.getReferenceUnsafeStaticCast());
	player->sendMessage(weao3);

	BaseMessage* weao6 = new WeaponObjectMessage6(_this.getReferenceUnsafeStaticCast());
	player->sendMessage(weao6);

	if (player->isCreatureObject()) {
		BaseMessage* ranges = new WeaponRanges(cast<CreatureObject*>(player), _this.getReferenceUnsafeStaticCast());
		player->sendMessage(ranges);
	}
}

String WeaponObjectImplementation::getWeaponType() const {
	int weaponObjectType = getGameObjectType();

	String weaponType;

	switch (weaponObjectType) {
	case SceneObjectType::ONEHANDMELEEWEAPON:
		weaponType = "onehandmelee";
		break;
	case SceneObjectType::TWOHANDMELEEWEAPON:
		weaponType = "twohandmelee";
		break;
	case SceneObjectType::WEAPON:
	case SceneObjectType::MELEEWEAPON:
		weaponType = "unarmed";
		break;
	case SceneObjectType::RIFLE:
		weaponType = "rifle";
		break;
	case SceneObjectType::PISTOL:
		weaponType = "pistol";
		break;
	case SceneObjectType::CARBINE:
		weaponType = "carbine";
		break;
	case SceneObjectType::POLEARM:
		weaponType = "polearm";
		break;
	case SceneObjectType::THROWNWEAPON:
		weaponType = "thrownweapon";
		break;
	case SceneObjectType::MINE:
	case SceneObjectType::SPECIALHEAVYWEAPON:
	case SceneObjectType::HEAVYWEAPON:
		weaponType = "heavyweapon";
		break;
	default:
		weaponType = "unarmed";
		break;
	}

	if (isJediOneHandedWeapon()) weaponType = "onehandlightsaber";
	if (isJediTwoHandedWeapon()) weaponType = "twohandlightsaber";
	if (isJediPolearmWeapon()) weaponType = "polearmlightsaber";

	return weaponType;
}

void WeaponObjectImplementation::fillAttributeList(AttributeListMessage* alm, CreatureObject* object) {
	TangibleObjectImplementation::fillAttributeList(alm, object);

	LightsaberAttunement::fillAttributes(alm, _this.getReferenceUnsafeStaticCast());
	AccountBinding::fillAttributes(alm, _this.getReferenceUnsafeStaticCast());

	if (object != nullptr) {
		bool res = isCertifiedFor(object);

		if (res) {
			alm->insertAttribute("weapon_cert_status", "Yes");
		} else {
			alm->insertAttribute("weapon_cert_status", "No");
		}
	}

	/*if (usesRemaining > 0)
		alm->insertAttribute("count", usesRemaining);*/

	// Named through a holocron (Name the blade), by a fallen Jedi Master or a Sith Lord.
	String holocronNamer = getLuaStringData("holocronForged");

	if (!holocronNamer.isEmpty())
		alm->insertAttribute("Holocron-forged", "named by " + holocronNamer);

	for(int i = 0; i < wearableSkillMods.size(); ++i) {
		const String& key = wearableSkillMods.elementAt(i).getKey();
		String statname = "cat_skill_mod_bonus.@stat_n:" + key;
		int value = wearableSkillMods.get(key);

		if (value > 0)
			alm->insertAttribute(statname, value);
	}

	if (getRemainingSockets() > 0)
		alm->insertAttribute("sockets", getRemainingSockets());

	String ap;

	switch (armorPiercing) {
	case SharedWeaponObjectTemplate::NONE:
		ap = "None";
		break;
	case SharedWeaponObjectTemplate::LIGHT:
		ap = "Light";
		break;
	case SharedWeaponObjectTemplate::MEDIUM:
		ap = "Medium";
		break;
	case SharedWeaponObjectTemplate::HEAVY:
		ap = "Heavy";
		break;
	default:
		ap = "Unknown";
		break;
	}

	alm->insertAttribute("wpn_armor_pierce_rating", ap);

	alm->insertAttribute("wpn_attack_speed", Math::getPrecision(getAttackSpeed(), 1));

	if (getDamageRadius() != 0.0f)
		alm->insertAttribute("area", Math::getPrecision(getDamageRadius(), 0));

	//Damage Information
	StringBuffer dmgtxt;

	switch (damageType) {
	case SharedWeaponObjectTemplate::KINETIC:
		dmgtxt << "Kinetic";
		break;
	case SharedWeaponObjectTemplate::ENERGY:
		dmgtxt << "Energy";
		break;
	case SharedWeaponObjectTemplate::ELECTRICITY:
		dmgtxt << "Electricity";
		break;
	case SharedWeaponObjectTemplate::STUN:
		dmgtxt << "Stun";
		break;
	case SharedWeaponObjectTemplate::BLAST:
		dmgtxt << "Blast";
		break;
	case SharedWeaponObjectTemplate::HEAT:
		dmgtxt << "Heat";
		break;
	case SharedWeaponObjectTemplate::COLD:
		dmgtxt << "Cold";
		break;
	case SharedWeaponObjectTemplate::ACID:
		dmgtxt << "Acid";
		break;
	case SharedWeaponObjectTemplate::LIGHTSABER:
		dmgtxt << "Lightsaber";
		break;
	default:
		dmgtxt << "Unknown";
		break;
	}

	alm->insertAttribute("damage.wpn_damage_type", dmgtxt);

	float minDmg = round(getMinDamage());
	float maxDmg = round(getMaxDamage());

	alm->insertAttribute("damage.wpn_damage_min", minDmg);

	alm->insertAttribute("damage.wpn_damage_max", maxDmg);

	StringBuffer woundsratio;

	float wnd = round(10 * getWoundsRatio()) / 10.0f;

	woundsratio << wnd << "%";

	alm->insertAttribute("damage.wpn_wound_chance", woundsratio);

	//Accuracy Modifiers
	StringBuffer pblank;
	if (getPointBlankAccuracy() >= 0)
		pblank << "+";

	pblank << getPointBlankAccuracy() << " @ " << getPointBlankRange() << "m";
	alm->insertAttribute("cat_wpn_rangemods.wpn_range_zero", pblank);

	StringBuffer ideal;
	if (getIdealAccuracy() >= 0)
		ideal << "+";

	ideal << getIdealAccuracy() << " @ " << getIdealRange() << "m";
	alm->insertAttribute("cat_wpn_rangemods.wpn_range_mid", ideal);

	StringBuffer maxrange;
	if (getMaxRangeAccuracy() >= 0)
		maxrange << "+";

	maxrange << getMaxRangeAccuracy() << " @ " << getMaxRange() << "m";
	alm->insertAttribute("cat_wpn_rangemods.wpn_range_max", maxrange);

	// Show special attack cost for all weapons except mines
	if (getGameObjectType() != SceneObjectType::MINE) {
		//Special Attack Costs
		alm->insertAttribute("cat_wpn_attack_cost.health", getHealthAttackCost());

		alm->insertAttribute("cat_wpn_attack_cost.action", getActionAttackCost());

		alm->insertAttribute("cat_wpn_attack_cost.mind", getMindAttackCost());
	}

	//Anti Decay Kit
	if(hasAntiDecayKit()){
		alm->insertAttribute("@veteran_new:antidecay_examine_title", "@veteran_new:antidecay_examine_text");
	}

	// Force Cost
	// Lightsabers never cost less than 8 Force per attack (see CombatManager::applySpecialAttackCost)
	if (isJediWeapon())
		alm->insertAttribute("forcecost", (int)Math::max(getForceCost(), 8.f));
	else if (getForceCost() > 0)
		alm->insertAttribute("forcecost", (int)getForceCost());

	for (int i = 0; i < getNumberOfDots(); i++) {

			String dt;

			switch (getDotType(i)) {
			case 1:
				dt = "Poison";
				break;
			case 2:
				dt = "Disease";
				break;
			case 3:
				dt = "Fire";
				break;
			case 4:
				dt = "Bleeding";
				break;
			default:
				dt = "Unknown";
				break;
			}

			StringBuffer type;
			type << "cat_wpn_dot_0" << i << ".wpn_dot_type";
			alm->insertAttribute(type.toString(), dt);

			String da;

			switch (getDotAttribute(i)) {
			case 0:
				da = "Health";
				break;
			case 1:
				da = "Strength";
				break;
			case 2:
				da = "Constitution";
				break;
			case 3:
				da = "Action";
				break;
			case 4:
				da = "Quickness";
				break;
			case 5:
				da = "Stamina";
				break;
			case 6:
				da = "Mind";
				break;
			case 7:
				da = "Focus";
				break;
			case 8:
				da = "Willpower";
				break;
			default:
				da = "Unknown";
				break;
			}

			StringBuffer attrib;
			attrib << "cat_wpn_dot_0" << i << ".wpn_dot_attrib";
			alm->insertAttribute(attrib.toString(), da);

			StringBuffer str;
			str << "cat_wpn_dot_0" << i << ".wpn_dot_strength";
			alm->insertAttribute(str.toString(), getDotStrength(i));

			StringBuffer dotDur;
			dotDur << getDotDuration(i) << "s";
			StringBuffer dur;
			dur << "cat_wpn_dot_0" << i << ".wpn_dot_duration";
			alm->insertAttribute(dur.toString(), dotDur);

			StringBuffer dotPot;
			dotPot << getDotPotency(i) << "%";
			StringBuffer pot;
			pot << "cat_wpn_dot_0" << i << ".wpn_dot_potency";
			alm->insertAttribute(pot.toString(), dotPot);

			StringBuffer use;
			use << "cat_wpn_dot_0" << i << ".wpn_dot_uses";
			alm->insertAttribute(use.toString(), getDotUses(i));
		}

	if (hasPowerup())
		powerupObject->fillWeaponAttributeList(alm, _this.getReferenceUnsafeStaticCast());

	if (sliced == 1)
		alm->insertAttribute("wpn_attr", "@obj_attr_n:hacked1");

	if (isJediWeapon() && getCraftersID() == 0) {
		ZoneServer* zoneServer = getZoneServer();

		if (zoneServer != nullptr) {
			ChatManager* chatMan = zoneServer->getChatManager();

			if (chatMan != nullptr) {
				PlayerMap* playerMap = chatMan->getPlayerMap();

				if (playerMap != nullptr) {
					CreatureObject* crafterCreo = playerMap->get(getCraftersName());

					if (crafterCreo != nullptr)
						setCraftersID(crafterCreo->getObjectID());
				}
			}
		}
	}
}

int WeaponObjectImplementation::getPointBlankAccuracy(bool withPup) const {
	if (powerupObject != nullptr && withPup)
		return pointBlankAccuracy + (abs(pointBlankAccuracy) * powerupObject->getPowerupStat("pointBlankAccuracy"));

	return pointBlankAccuracy;
}

int WeaponObjectImplementation::getPointBlankRange(bool withPup) const {
	if (powerupObject != nullptr && withPup)
		return pointBlankRange + (abs(pointBlankRange) * powerupObject->getPowerupStat("pointBlankRange"));

	return pointBlankRange;
}

int WeaponObjectImplementation::getIdealRange(bool withPup) const {
	if (powerupObject != nullptr && withPup)
		return idealRange + (abs(idealRange) * powerupObject->getPowerupStat("idealRange"));

	return idealRange;
}

int WeaponObjectImplementation::getMaxRange(bool withPup) const {
	if (powerupObject != nullptr && withPup)
		return maxRange + (abs(maxRange) * powerupObject->getPowerupStat("maxRange"));

	return maxRange;
}

int WeaponObjectImplementation::getIdealAccuracy(bool withPup) const {
	if (powerupObject != nullptr && withPup)
		return idealAccuracy + (abs(idealAccuracy) * powerupObject->getPowerupStat("idealAccuracy"));

	return idealAccuracy;
}


int WeaponObjectImplementation::getMaxRangeAccuracy(bool withPup) const {
	if (powerupObject != nullptr && withPup)
		return maxRangeAccuracy + (abs(maxRangeAccuracy) * powerupObject->getPowerupStat("maxRangeAccuracy"));

	return maxRangeAccuracy;
}

float WeaponObjectImplementation::getAttackSpeed(bool withPup) const {
	float speed = attackSpeed;

	if (sliced)
		speed *= speedSlice;

	if (powerupObject != nullptr && withPup)
		speed -= (speed * powerupObject->getPowerupStat("attackSpeed"));

	float calcSpeed = speed + getConditionReduction(speed);

	if (calcSpeed < 0.1f)
		calcSpeed = 0.1f;

	return calcSpeed;
}


float WeaponObjectImplementation::getMaxDamage(bool withPup) const {
	float damage = maxDamage;

	if (sliced)
		damage *= damageSlice;

	if (powerupObject != nullptr && withPup) {
		damage += (damage * powerupObject->getPowerupStat("maxDamage"));
		return damage - getConditionReduction(damage);
	}

	return damage - getConditionReduction(damage);
}

float WeaponObjectImplementation::getMinDamage(bool withPup) const {
	float damage = minDamage;

	if (sliced)
		damage *= damageSlice;

	if (powerupObject != nullptr && withPup) {
		damage += (damage * powerupObject->getPowerupStat("minDamage"));
		return damage - getConditionReduction(damage);
	}

	return damage - getConditionReduction(damage);
}

float WeaponObjectImplementation::getWoundsRatio(bool withPup) const {
	if (powerupObject != nullptr && withPup)
		return woundsRatio + (woundsRatio * powerupObject->getPowerupStat("woundsRatio"));

	return woundsRatio;
}

float WeaponObjectImplementation::getDamageRadius(bool withPup) const {
	if (powerupObject != nullptr && withPup)
		return damageRadius + (damageRadius * powerupObject->getPowerupStat("damageRadius"));

	return damageRadius;
}


int WeaponObjectImplementation::getHealthAttackCost(bool withPup) const {
	if (powerupObject != nullptr && withPup)
		return healthAttackCost - (abs(healthAttackCost) * powerupObject->getPowerupStat("healthAttackCost"));

	return healthAttackCost;
}

int WeaponObjectImplementation::getActionAttackCost(bool withPup) const {
	if (powerupObject != nullptr && withPup)
		return actionAttackCost - (abs(actionAttackCost) * powerupObject->getPowerupStat("actionAttackCost"));

	return actionAttackCost;
}

int WeaponObjectImplementation::getMindAttackCost(bool withPup) const {
	if (powerupObject != nullptr && withPup)
		return mindAttackCost - (abs(mindAttackCost) * powerupObject->getPowerupStat("mindAttackCost"));

	return mindAttackCost;
}

void WeaponObjectImplementation::updateCraftingValues(CraftingValues* values, bool firstUpdate) {
	/*
	 * Incoming Values:					Ranges:
	 * mindamage						Differs between weapons
	 * maxdamage
	 * attackspeed
	 * woundchance
	 * roundsused
	 * hitpoints
	 * zerorangemod
	 * maxrange
	 * maxrangemod
	 * midrange
	 * midrangemod
	 * charges
	 * attackhealthcost
	 * attackactioncost
	 * attackmindcost
	 */
	float value = 0.f;
	setMinDamage(Math::max(values->getCurrentValue("mindamage"), 0.f));
	setMaxDamage(Math::max(values->getCurrentValue("maxdamage"), 0.f));

	setAttackSpeed(values->getCurrentValue("attackspeed"));
	setHealthAttackCost((int)values->getCurrentValue("attackhealthcost"));
	setActionAttackCost((int)values->getCurrentValue("attackactioncost"));
	setMindAttackCost((int)values->getCurrentValue("attackmindcost"));

	if (isJediWeapon()) {
		setForceCost(Math::getPrecision(values->getCurrentValue("forcecost"), 1));
		setBladeColor(31);
	}

	value = values->getCurrentValue("woundchance");
	if (value != AttributesMap::VALUENOTFOUND)
		setWoundsRatio(value);

	//value = craftingValues->getCurrentValue("roundsused");
	//if(value != DraftSchematicValuesImplementation::VALUENOTFOUND)
		//_this.getReferenceUnsafeStaticCast()->set_______(value);

	value = values->getCurrentValue("zerorangemod");
	if (value != AttributesMap::VALUENOTFOUND)
		setPointBlankAccuracy((int)value);

	value = values->getCurrentValue("maxrange");
	if (value != AttributesMap::VALUENOTFOUND)
		setMaxRange((int)value);

	value = values->getCurrentValue("maxrangemod");
	if (value != AttributesMap::VALUENOTFOUND)
		setMaxRangeAccuracy((int)value);

	value = values->getCurrentValue("midrange");
	if (value != AttributesMap::VALUENOTFOUND)
		setIdealRange((int)value);

	value = values->getCurrentValue("midrangemod");
	if (value != AttributesMap::VALUENOTFOUND)
		setIdealAccuracy((int)value);

	//value = craftingValues->getCurrentValue("charges");
	//if(value != CraftingValues::VALUENOTFOUND)
	//	setUsesRemaining((int)value);

	value = values->getCurrentValue("hitpoints");
	if (value != AttributesMap::VALUENOTFOUND)
		setMaxCondition((int)value);

	setConditionDamage(0);

	if (firstUpdate)
		generateSockets(values);
}

// Same socket roll armor and clothing use (WearableObjectImplementation::generateSockets): returns 0-MAXSOCKETS.
// `skill` is the assembly skill (nothing is generated below MIN_SOCKET_MOD), `luck` the already-rolled luck value.
static int rollSocketCount(int skill, int luck) {
	const int minSocketMod = 60;
	const int maxSockets = 4;

	if (skill < minSocketMod)
		return 0;

	skill -= minSocketMod;
	int bonusMod = 65 - skill;

	if (bonusMod <= 0) {
		bonusMod = 0;
	} else {
		bonusMod = System::random(bonusMod);
	}

	int skillAdjust = skill + System::random(luck) + bonusMod;
	int maxMod = 65 + System::random(skill);

	float randomSkill = System::random(skillAdjust) * 10;
	float roll = randomSkill / (400.f + maxMod);

	float generatedCount = roll * maxSockets;

	if (generatedCount > maxSockets)
		generatedCount = maxSockets;
	else if (generatedCount > 3 && generatedCount <= 3.75f)
		generatedCount = floor(generatedCount);

	return (int)generatedCount;
}

void WeaponObjectImplementation::generateSockets(CraftingValues* craftingValues) {
	// Lightsabers are excluded from attachment sockets for now
	if (socketsGenerated || isJediWeapon())
		return;

	socketsGenerated = true;
	usedSocketCount = 0;
	socketCount = 0;

	if (craftingValues == nullptr)
		return;

	ManagedReference<ManufactureSchematic*> manuSchematic = craftingValues->getManufactureSchematic();

	if (manuSchematic == nullptr)
		return;

	ManagedReference<DraftSchematic*> draftSchematic = manuSchematic->getDraftSchematic();
	ManagedReference<CreatureObject*> player = manuSchematic->getCrafter().get();

	if (player == nullptr || draftSchematic == nullptr)
		return;

	int skill = player->getSkillMod(draftSchematic->getAssemblySkill());
	int luck = System::random(player->getSkillMod("luck") + player->getSkillMod("force_luck"));

	socketCount = Math::min(rollSocketCount(skill, luck), (int)MAXSOCKETS);
}

void WeaponObjectImplementation::rollLootSockets(int level) {
	// Lightsabers are excluded from attachment sockets for now
	if (socketsGenerated || isJediWeapon())
		return;

	socketsGenerated = true;
	usedSocketCount = 0;

	// Dropped weapons have no crafter, so the level of the loot stands in for crafting skill and luck:
	// level 1 behaves like a barely-skilled crafter (60), level ~160+ like a master crafter with tools (125).
	int skill = Math::clamp(60, 60 + (int)(level * 0.4f), 125);
	int luck = System::random(Math::clamp(0, level / 5, 60));

	socketCount = Math::min(rollSocketCount(skill, luck), (int)MAXSOCKETS);
}

void WeaponObjectImplementation::applyAttachment(CreatureObject* player, Attachment* attachment) {
	if (attachment == nullptr || player == nullptr || !isASubChildOf(player)) {
		return;
	}

	if (getRemainingSockets() < 1 || wearableSkillMods.size() > 8) {
		return;
	}

	bool equipped = isEquipped();

	if (equipped) {
		removeSkillModsFrom(player);
	}

	Locker clocker(attachment, player);

	SortedVector<ModSortingHelper> sortedMods;
	VectorMap<String, int>* skillModifiers = attachment->getSkillMods();

	for (int i = 0; i < skillModifiers->size(); i++) {
		auto key = skillModifiers->elementAt(i).getKey();
		auto value = skillModifiers->elementAt(i).getValue();

		sortedMods.put(ModSortingHelper(key, value));
	}

	// Same rule as clothing/armor: apply the highest mod on the attachment that
	// beats what the weapon already has, then stop.
	for (int i = 0; i < sortedMods.size(); i++) {
		String modName = sortedMods.elementAt(i).getKey();
		int modValue = sortedMods.elementAt(i).getValue();

		int existingValue = -26;

		if (wearableSkillMods.contains(modName)) {
			existingValue = wearableSkillMods.get(modName);
		}

		if (modValue > existingValue) {
			wearableSkillMods.put(modName, modValue);
			break;
		}
	}

	usedSocketCount++;
	addMagicBit(true);

	TransactionLog trx(player, asSceneObject(), attachment, TrxCode::APPLYATTACHMENT);

	if (trx.isVerbose()) {
		trx.addRelatedObject(attachment, true);
		trx.setExportRelatedObjects(true);
		trx.exportRelated();
	}

	trx.addState("subjectSkillModMap", sortedMods);
	trx.addState("dstSkillModMap", wearableSkillMods);

	attachment->destroyObjectFromWorld(true);
	attachment->destroyObjectFromDatabase(true);

	if (equipped) {
		applySkillModsTo(player);
	}
}

bool WeaponObjectImplementation::isCertifiedFor(CreatureObject* object) const {
	ManagedReference<PlayerObject*> ghost = object->getPlayerObject();

	if (ghost == nullptr)
		return false;

	const auto certificationsRequired = weaponTemplate->getCertificationsRequired();

	for (int i = 0; i < certificationsRequired->size(); ++i) {
		const String& cert = certificationsRequired->get(i);

		if (ghost->hasAbility(cert) || object->hasSkill(cert))
			continue;

		// The training saber certification comes with the first Grey Jedi box, so a Grey Jedi wielding a training
		// lightsaber is certified even if their saved ability list predates it (GreyJedi::syncAbilities adds it on
		// login). Without this the saber is clamped to 5-10 damage and every swing prints "no proficiency".
		if (GreyJedi::hasGreyJediSkill(object) && cert == "cert_onehandlightsaber_training")
			continue;

		return false;
	}

	return true;
}

void WeaponObjectImplementation::decreasePowerupUses(CreatureObject* player) {
	if (hasPowerup()) {
		powerupObject->decreaseUses();

		if (powerupObject->getUses() < 1) {
			Locker locker(_this.getReferenceUnsafeStaticCast());
			StringIdChatParameter message("powerup", "prose_pup_expire"); //The powerup on your %TT has expired.
			message.setTT(getDisplayedName());

			player->sendSystemMessage(message);

			ManagedReference<PowerupObject*> pup = removePowerup();

			if (pup != nullptr) {
				Locker plocker(pup);

				pup->destroyObjectFromWorld( true );
				pup->destroyObjectFromDatabase( true );
			}
		}

		sendAttributeListTo(player);
	}
}

String WeaponObjectImplementation::repairAttempt(int repairChance) {
	String message = "@error_message:";

	// Condition loss on repair reduced by 50% across all outcome tiers.
	if(repairChance < 25) {
		message += "sys_repair_failed";
		setMaxCondition(getMaxCondition() * .50f, true);
		setConditionDamage(0, true);
	} else if(repairChance < 50) {
		message += "sys_repair_imperfect";
		setMaxCondition(getMaxCondition() * .825f, true);
		setConditionDamage(0, true);
	} else if(repairChance < 75) {
		setMaxCondition(getMaxCondition() * .90f, true);
		setConditionDamage(0, true);
		message += "sys_repair_slight";
	} else {
		setMaxCondition(getMaxCondition() * .975f, true);
		setConditionDamage(0, true);
		message += "sys_repair_perfect";
	}

	return message;
}

void WeaponObjectImplementation::decay(CreatureObject* user) {
	if (_this.getReferenceUnsafeStaticCast() == user->getSlottedObject("default_weapon") || user->isAiAgent() || hasAntiDecayKit()) {
		return;
	}

	int roll = System::random(100);
	int chance = 5;

	if (hasPowerup())
		chance += 10;

	if (roll < chance) {
		Locker locker(_this.getReferenceUnsafeStaticCast());

		if (isJediWeapon()) {
			ManagedReference<SceneObject*> saberInv = getSlottedObject("saber_inv");

			if (saberInv == nullptr)
				return;

			// TODO: is this supposed to be every crystal, or random crystal(s)?
			for (int i = 0; i < saberInv->getContainerObjectsSize(); i++) {
				ManagedReference<LightsaberCrystalComponent*> crystal = saberInv->getContainerObject(i).castTo<LightsaberCrystalComponent*>();

				if (crystal != nullptr) {
					crystal->inflictDamage(crystal, 0, 1, true, true);
				}
			}
		} else {
			inflictDamage(_this.getReferenceUnsafeStaticCast(), 0, 1, true, true);

			if (((float)conditionDamage - 1 / (float)maxCondition < 0.75) && ((float)conditionDamage / (float)maxCondition > 0.75))
				user->sendSystemMessage("@combat_effects:weapon_quarter");
			if (((float)conditionDamage - 1 / (float)maxCondition < 0.50) && ((float)conditionDamage / (float)maxCondition > 0.50))
				user->sendSystemMessage("@combat_effects:weapon_half");
		}
	}
}

bool WeaponObjectImplementation::isEquipped() {
	ManagedReference<SceneObject*> parent = getParent().get();
	if (parent != nullptr && parent->isPlayerCreature())
		return true;

	return false;
}

void WeaponObjectImplementation::applySkillModsTo(CreatureObject* creature) const {
	if (creature == nullptr) {
		return;
	}

	for (int i = 0; i < wearableSkillMods.size(); ++i) {
		const String& name = wearableSkillMods.elementAt(i).getKey();
		int value = wearableSkillMods.get(name);

		if (!SkillModManager::instance()->isWearableModDisabled(name)) {
			creature->addSkillMod(SkillModManager::WEARABLE, name, value, true);
			creature->updateSpeedAndAccelerationMods();
		}
	}

	SkillModManager::instance()->verifyWearableSkillMods(creature);
}

void WeaponObjectImplementation::removeSkillModsFrom(CreatureObject* creature) {
	if (creature == nullptr) {
		return;
	}

	for (int i = 0; i < wearableSkillMods.size(); ++i) {
		const String& name = wearableSkillMods.elementAt(i).getKey();
		int value = wearableSkillMods.get(name);

		if (!SkillModManager::instance()->isWearableModDisabled(name)) {
			creature->removeSkillMod(SkillModManager::WEARABLE, name, value, true);
			creature->updateSpeedAndAccelerationMods();
		}
	}

	SkillModManager::instance()->verifyWearableSkillMods(creature);
}

bool WeaponObjectImplementation::applyPowerup(CreatureObject* player, PowerupObject* pup) {
	if (hasPowerup())
		return false;

	addMagicBit(true);

	powerupObject = pup;

	if (pup->getParent() != nullptr) {
		Locker clocker(pup, player);
		pup->destroyObjectFromWorld(true);
	}

	sendAttributeListTo(player);

	return true;
}

Reference<PowerupObject*> WeaponObjectImplementation::removePowerup() {
	if (!hasPowerup())
		return nullptr;

	auto pup = powerupObject;
	powerupObject = nullptr;

	removeMagicBit(true);

	return pup;
}
