/*
 * MarketStation.h
 *
 * The Hydian Crossroads market station (custom_scripts/screenplays/hydian_crossroads/merchants.lua) is a server-owned
 * snapshot building with no permission lists. Vendor rights there follow the station's merchant list instead:
 *  - staff (any admin level) may always place, move and pick up vendors
 *  - players banned by staff may not
 *  - Jack of All Trades novices and players voted onto the merchant list may
 * A vendor in the station can only be moved or picked up by its owner (or staff).
 *
 * Everyone inside the station also gets the city specialization bonuses a player city can buy (addCityBonuses), and
 * a clone bound at the station can be used from any ground planet (PlayerManager cloning).
 *
 * The lists live in the persistent quest status store, which both this file and the screenplay read:
 *   HydianMerchants:station        object id of the station building (set by the screenplay at startup)
 *   HydianMerchants:allow:<id>     player is a sponsored merchant
 *   HydianMerchants:ban:<id>       player is banned from vending in the station
 */

#ifndef MARKETSTATION_H_
#define MARKETSTATION_H_

#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/objects/scene/variables/ContainerPermissions.h"
#include "server/zone/objects/tangible/components/vendor/VendorDataComponent.h"
#include "server/zone/managers/director/DirectorManager.h"
#include "server/zone/managers/city/CityManager.h"
#include "server/zone/managers/city/CitySpecialization.h"
#include "server/zone/managers/skill/SkillModManager.h"
#include "server/zone/ZoneServer.h"

namespace MarketStation {
	static const char* const JOAT_NOVICE = "crafting_guild_joat_novice";
	static const char* const STATION_NAME = "Hydian Crossroads";

	// City specializations whose bonuses the station gives, by their names in city_manager.lua (CitySpecializations).
	static const char* const CITY_BONUSES[] = {
		"@city/city:city_spec_entertainer",
		"@city/city:city_spec_doctor",
		"@city/city:city_spec_research",
		"@city/city:city_spec_industry",
		"@city/city:city_spec_cloning",
	};

	static const char* const NO_PERMISSION = "Only registered merchants may set up vendors on this station. Speak to the Merchant Registrar in the hangar about a sponsorship.";

	inline bool isStation(SceneObject* building) {
		if (building == nullptr || !building->isBuildingObject())
			return false;

		const String stationId = DirectorManager::instance()->getQuestStatus("HydianMerchants:station");

		return !stationId.isEmpty() && stationId == String::valueOf(building->getObjectID());
	}

	inline bool isStationId(uint64 objectID) {
		const String stationId = DirectorManager::instance()->getQuestStatus("HydianMerchants:station");

		return objectID != 0 && !stationId.isEmpty() && stationId == String::valueOf(objectID);
	}

	inline bool isStationCell(SceneObject* container) {
		if (container == nullptr || !container->isCellObject())
			return false;

		ManagedReference<SceneObject*> building = container->getParent().get();

		return isStation(building);
	}

	inline bool isStaff(CreatureObject* player) {
		PlayerObject* ghost = player == nullptr ? nullptr : player->getPlayerObject();

		return ghost != nullptr && ghost->isPrivileged();
	}

	inline bool isBanned(CreatureObject* player) {
		return !DirectorManager::instance()->getQuestStatus("HydianMerchants:ban:" + String::valueOf(player->getObjectID())).isEmpty();
	}

	inline bool canVend(CreatureObject* player) {
		if (player == nullptr || !player->isPlayerCreature())
			return false;

		if (isStaff(player))
			return true;

		if (isBanned(player))
			return false;

		return player->hasSkill(JOAT_NOVICE) || !DirectorManager::instance()->getQuestStatus("HydianMerchants:allow:" + String::valueOf(player->getObjectID())).isEmpty();
	}

	inline uint64 getVendorOwner(SceneObject* vendor) {
		DataObjectComponentReference* data = vendor == nullptr ? nullptr : vendor->getDataObjectComponent();

		if (data == nullptr || data->get() == nullptr || !data->get()->isVendorData())
			return 0;

		VendorDataComponent* vendorData = cast<VendorDataComponent*>(data->get());

		return vendorData == nullptr ? 0 : vendorData->getOwnerId();
	}

	// A merchant may handle their own vendors in the station; staff may handle any.
	inline bool canHandleVendor(CreatureObject* player, SceneObject* vendor) {
		if (!canVend(player))
			return false;

		return isStaff(player) || getVendorOwner(vendor) == player->getObjectID();
	}

	// Given as CITY skill mods, as a player city gives them, so the medical and entertainer code treats them as the
	// city bonus. The station's own cantina and hospital powers come from its building template.
	// pre: player locked
	inline void addCityBonuses(CreatureObject* player) {
		if (player == nullptr || !player->isPlayerCreature())
			return;

		ZoneServer* zoneServer = player->getZoneServer();
		CityManager* cityManager = zoneServer == nullptr ? nullptr : zoneServer->getCityManager();

		if (cityManager == nullptr)
			return;

		player->removeAllSkillModsOfType(SkillModManager::CITY);

		for (const char* name : CITY_BONUSES) {
			const CitySpecialization* spec = cityManager->getCitySpecialization(name);

			if (spec == nullptr)
				continue;

			const VectorMap<String, int>* mods = spec->getSkillMods();

			for (int i = 0; i < mods->size(); ++i)
				player->addSkillMod(SkillModManager::CITY, mods->elementAt(i).getKey(), mods->elementAt(i).getValue());
		}
	}

	// pre: player locked
	inline void removeCityBonuses(CreatureObject* player) {
		if (player != nullptr && player->isPlayerCreature())
			player->removeAllSkillModsOfType(SkillModManager::CITY);
	}

	// MOVEVENDOR check for dropping a vendor into, or picking it up from, a container. Station cells use the merchant
	// list; everything else keeps its normal container permission.
	inline bool checkMoveVendor(CreatureObject* player, SceneObject* container, SceneObject* vendor) {
		if (!isStationCell(container))
			return container->checkContainerPermission(player, ContainerPermissions::MOVEVENDOR);

		if (canHandleVendor(player, vendor))
			return true;

		player->sendSystemMessage(canVend(player) ? "You can only move your own vendors." : NO_PERMISSION);

		return false;
	}
}

#endif /* MARKETSTATION_H_ */
