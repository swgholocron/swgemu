/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.*/

#include "engine/engine.h"

#include "server/zone/objects/tangible/tool/CraftingStation.h"
#include "server/zone/ZoneProcessServer.h"
#include "server/zone/ZoneServer.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/packets/object/ObjectMenuResponse.h"
#include "templates/tangible/tool/CraftingStationTemplate.h"
#include "server/zone/objects/tangible/tool/CraftingTool.h"
#include "server/zone/objects/manufactureschematic/craftingvalues/CraftingValues.h"
#include "server/zone/packets/scene/AttributeListMessage.h"
#include "server/zone/objects/building/BuildingObject.h"
#include "server/zone/objects/cell/CellObject.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/objects/scene/TransferErrorCode.h"
#include "server/zone/objects/guild/GuildObject.h"

void CraftingStationImplementation::loadTemplateData(SharedObjectTemplate* templateData) {
	TangibleObjectImplementation::loadTemplateData(templateData);

	if (!templateData->isCraftingStationTemplate()) {
		return;
	}

	CraftingStationTemplate* craftingStationData = dynamic_cast<CraftingStationTemplate*>(templateData);

	if (craftingStationData == nullptr) {
		return;
	}

	type = craftingStationData->getStationType();
	complexityLevel = craftingStationData->getComplexityLevel();
}

void CraftingStationImplementation::notifyLoadFromDatabase() {
	TangibleObjectImplementation::notifyLoadFromDatabase();

	setLoggingName("CraftingStationObject");

	ManagedReference<SceneObject*> inputHopper = getSlottedObject("ingredient_hopper");

	if (inputHopper != nullptr) {
		ContainerPermissions* permissions = inputHopper->getContainerPermissionsForUpdate();
		permissions->setOwner(getObjectID());
		permissions->setInheritPermissionsFromParent(true);
		permissions->setDefaultDenyPermission(ContainerPermissions::MOVECONTAINER);
		permissions->setDenyPermission("owner", ContainerPermissions::MOVECONTAINER);
	}
}

void CraftingStationImplementation::createChildObjects() {
	ZoneServer* zoneServer = server->getZoneServer();

	if (zoneServer == nullptr) {
		return;
	}

	for (int i = 0; i < templateObject->getChildObjectsSize(); ++i) {
		const ChildObject* child = templateObject->getChildObject(i);

		if (child == nullptr) {
			continue;
		}

		ManagedReference<SceneObject*> hopper = zoneServer->createObject(child->getTemplateFile().hashCode(), 1);

		if (hopper == nullptr) {
			continue;
		}

		if (!transferObject(hopper, child->getContainmentType())) {
			hopper->destroyObjectFromDatabase(true);
			continue;
		}

		ContainerPermissions* permissions = hopper->getContainerPermissionsForUpdate();
		permissions->setOwner(getObjectID());
		permissions->setInheritPermissionsFromParent(true);
		permissions->setDefaultDenyPermission(ContainerPermissions::MOVECONTAINER);
		permissions->setDenyPermission("owner", ContainerPermissions::MOVECONTAINER);

		childObjects.put(hopper);

		hopper->initializeChildObject(_this.getReferenceUnsafeStaticCast());
	}
}

// A public station (one in a city or other building nobody owns) has no owner to answer to, so server staff may open its
// hopper. A player's own station answers to the structure's admin list only (the owner and whoever they listed, or a listed
// guild): staff do not get the hopper entries in other players' houses.
static bool isPublicStation(const CraftingStation* station, BuildingObject* building) {
	return station->getObjectNameStringIdName().contains("public") || building->getOwnerObjectID() == 0;
}

static bool canUseStationHopper(const CraftingStation* station, CreatureObject* player, BuildingObject* building) {
	PlayerObject* ghost = player->getPlayerObject();

	if (isPublicStation(station, building)) {
		return ghost != nullptr && ghost->isPrivileged();
	}

	if (building->isOnAdminList(player->getObjectID())) {
		return true;
	}

	ManagedReference<GuildObject*> guild = player->getGuildObject().get();

	return guild != nullptr && building->isOnAdminList(guild->getObjectID());
}

void CraftingStationImplementation::fillObjectMenuResponse(ObjectMenuResponse* menuResponse, CreatureObject* player) {
	TangibleObjectImplementation::fillObjectMenuResponse(menuResponse, player);
	SceneObject* parent = getParent().get();

		if (parent != nullptr && parent->isCellObject()) {
			SceneObject* rootParent = getRootParent();

			if (rootParent != nullptr && rootParent->isBuildingObject()) {
				ManagedReference<BuildingObject*> building = cast<BuildingObject*>(rootParent);

				if (building != nullptr && !isASubChildOf(player)) {
					if (canUseStationHopper(_this.getReferenceUnsafeStaticCast(), player, building)) {
						menuResponse->addRadialMenuItem(68, 3, "@ui_radial:craft_hopper_input"); // Input Hopper

						if (!isPublicStation(_this.getReferenceUnsafeStaticCast(), building)) {
							menuResponse->addRadialMenuItem(69, 3, "Pull All Hoppers");
						}
					}
				}
			}
		}
}

int CraftingStationImplementation::handleObjectMenuSelect(CreatureObject* player, byte selectedID) {
	if (selectedID == 69) {
		SceneObject* root = getRootParent();
		BuildingObject* building = (root != nullptr && root->isBuildingObject()) ? root->asBuildingObject() : nullptr;

		if (building == nullptr || isASubChildOf(player) || isPublicStation(_this.getReferenceUnsafeStaticCast(), building)
				|| !canUseStationHopper(_this.getReferenceUnsafeStaticCast(), player, building)) {
			return 0;
		}

		if (getSlottedObject("ingredient_hopper") == nullptr) {
			createChildObjects();
		}

		gatherFromOwnedStations(player);

		return 0;
	}

	if (selectedID == 68) {
		SceneObject* parent = getParent().get();

		if (parent != nullptr && parent->isCellObject()) {
			SceneObject* rootParent = getRootParent();

			if (rootParent != nullptr && rootParent->isBuildingObject()) {
				ManagedReference<BuildingObject*> building = cast<BuildingObject*>(rootParent);

				if (building != nullptr && !isASubChildOf(player) && canUseStationHopper(_this.getReferenceUnsafeStaticCast(), player, building)) {
					// Staff looking at a public station get its hopper made on the spot
					if (getSlottedObject("ingredient_hopper") == nullptr && (!getObjectNameStringIdName().contains("public") || isPublicStation(_this.getReferenceUnsafeStaticCast(), building))) {
						createChildObjects();
					}

					sendInputHopper(player);
				}
			}
		}
	}

	return TangibleObjectImplementation::handleObjectMenuSelect(player, selectedID);
}

void CraftingStationImplementation::fillAttributeList(AttributeListMessage* alm, CreatureObject* object) {
	TangibleObjectImplementation::fillAttributeList(alm, object);

	alm->insertAttribute("stationmod", Math::getPrecision(effectiveness, 2));
}

void CraftingStationImplementation::sendInputHopper(CreatureObject* player) {
	ManagedReference<SceneObject*> ingredientHopper = getSlottedObject("ingredient_hopper");

	if (ingredientHopper == nullptr || player == nullptr) {
		return;
	}

	// One-stop shop: everything the player keeps in their other stations' hoppers is here when it opens
	gatherFromOwnedStations(player);

	player->executeObjectControllerAction(STRING_HASHCODE("opencontainer"), ingredientHopper->getObjectID(), "");
}

SceneObject* CraftingStationImplementation::findCraftingTool(CreatureObject* player) {
	ManagedReference<SceneObject*> inventory = player->getSlottedObject("inventory");

	Locker inventoryLocker(inventory);

	SceneObject* craftingTool = nullptr;

	for (int i = 0; i < inventory->getContainerObjectsSize(); ++i) {
		SceneObject* object = inventory->getContainerObject(i);

		if (object != nullptr && object->isCraftingTool()) {
			CraftingTool* tool = cast<CraftingTool*>( object);

			if (!tool->isReady()) {
				continue;
			}

			int toolType = tool->getToolType();

			if (toolType == type) {
				return object;
			}

			if (toolType == CraftingTool::JEDI && type == CraftingTool::WEAPON) {
				craftingTool = object;
			}
		}
	}
	return craftingTool;
}

void CraftingStationImplementation::updateCraftingValues(CraftingValues* values, bool firstUpdate) {
	// usemodifier is the effectiveness
	effectiveness = values->getCurrentValue("usemodifier");
}

void CraftingStationImplementation::gatherFromOwnedStations(CreatureObject* player) {
	if (player == nullptr) {
		return;
	}

	ManagedReference<SceneObject*> myHopper = getSlottedObject("ingredient_hopper");
	ManagedReference<PlayerObject*> ghost = player->getPlayerObject();
	auto zoneServer = getZoneServer();

	if (myHopper == nullptr || ghost == nullptr || zoneServer == nullptr) {
		return;
	}

	// Only a station in a house the player is an admin of collects, like the hopper menu entry itself
	ManagedReference<SceneObject*> myRoot = getRootParent();

	if (myRoot == nullptr || !myRoot->isBuildingObject() || isPublicStation(_this.getReferenceUnsafeStaticCast(), myRoot->asBuildingObject())
			|| !canUseStationHopper(_this.getReferenceUnsafeStaticCast(), player, myRoot->asBuildingObject())) {
		return;
	}

	Locker hopperLocker(myHopper);

	int moved = 0;
	bool full = false;

	for (int s = 0; s < ghost->getTotalOwnedStructureCount() && !full; ++s) {
		ManagedReference<SceneObject*> structure = zoneServer->getObject(ghost->getOwnedStructure(s));

		if (structure == nullptr || !structure->isBuildingObject()) {
			continue;
		}

		BuildingObject* building = structure->asBuildingObject();

		for (uint32 c = 1; c <= (uint32)building->getTotalCellNumber() && !full; ++c) {
			ManagedReference<CellObject*> cell = building->getCell(c);

			if (cell == nullptr) {
				continue;
			}

			for (int o = 0; o < cell->getContainerObjectsSize() && !full; ++o) {
				ManagedReference<SceneObject*> other = cell->getContainerObject(o);

				if (other == nullptr || other == _this.getReferenceUnsafeStaticCast() || !other->isCraftingStation()) {
					continue;
				}

				if (other->getObjectID() == getObjectID()) {
					continue;
				}

				ManagedReference<SceneObject*> otherHopper = other->getSlottedObject("ingredient_hopper");

				if (otherHopper == nullptr || otherHopper->getContainerObjectsSize() == 0) {
					continue;
				}

				Locker otherLocker(otherHopper, myHopper);

				Vector<ManagedReference<SceneObject*> > items;

				for (int i = 0; i < otherHopper->getContainerObjectsSize(); ++i) {
					items.add(otherHopper->getContainerObject(i));
				}

				for (int i = 0; i < items.size(); ++i) {
					ManagedReference<SceneObject*> item = items.get(i);

					if (item == nullptr) {
						continue;
					}

					String error;
					int result = myHopper->canAddObject(item, -1, error);

					if (result == TransferErrorCode::CONTAINERFULL || result == TransferErrorCode::TOOMANYITEMSINHOUSE) {
						full = true;
						break;
					}

					if (result != TransferErrorCode::SUCCESS) {
						continue;
					}

					Locker itemLocker(item, otherHopper);

					if (myHopper->transferObject(item, -1, true)) {
						++moved;
					}
				}
			}
		}
	}

	if (moved > 0) {
		player->sendSystemMessage("You gathered " + String::valueOf(moved) + " item(s) from your other crafting stations into this hopper.");
	}

	if (full) {
		player->sendSystemMessage("This hopper (or the house item limit) is full, so some items stayed in your other crafting stations.");
	}
}
