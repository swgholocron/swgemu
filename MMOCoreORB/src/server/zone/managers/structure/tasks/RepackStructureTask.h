/*
 * RepackStructureTask.h
 *
 * Takes a house out of the world without deleting it. The building, its cells and everything inside stay in the
 * database, and the deed the house was packed into points at it (StructureDeed::packedStructureID).
 * Placing that deed again puts the same house back (StructureManager::placePackedStructure).
 */

#ifndef REPACKSTRUCTURETASK_H_
#define REPACKSTRUCTURETASK_H_

#include "server/zone/Zone.h"
#include "server/zone/objects/structure/StructureObject.h"
#include "server/zone/objects/cell/CellObject.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/objects/building/BuildingObject.h"
#include "server/zone/objects/structure/PackingStructures.h"
#include "server/zone/managers/vendor/VendorManager.h"

class RepackStructureTask : public Task {
protected:
	ManagedReference<StructureObject*> structureObject;

public:
	RepackStructureTask(StructureObject* structure) {
		structureObject = structure;

		setCustomTaskQueue("slowQueue");
	}

	void run() {
		Locker locker(structureObject);

		ManagedReference<Zone*> zone = structureObject->getZone();

		if (zone == nullptr)
			return;

		ZoneServer* zoneServer = structureObject->getZoneServer();

		if (zoneServer != nullptr && zoneServer->isServerLoading()) {
			schedule(1000);

			return;
		}

		float x = structureObject->getPositionX();
		float y = structureObject->getPositionY();
		float z = zone->getHeight(x, y);

		// Anyone still inside is moved outside.
		if (structureObject->isBuildingObject()) {
			ManagedReference<BuildingObject*> buildingObject = cast<BuildingObject*>(structureObject.get());

			for (uint32 i = 1; i <= buildingObject->getTotalCellNumber(); ++i) {
				ManagedReference<CellObject*> cellObject = buildingObject->getCell(i);

				if (cellObject == nullptr)
					continue;

				int childObjects = cellObject->getContainerObjectsSize();

				for (int j = childObjects - 1; j >= 0; --j) {
					ManagedReference<SceneObject*> obj = cellObject->getContainerObject(j);

					if (obj != nullptr && (obj->isPlayerCreature() || obj->isPet())) {
						CreatureObject* playerCreature = cast<CreatureObject*>(obj.get());

						structureObject->unlock();

						try {
							Locker plocker(playerCreature);

							playerCreature->teleport(x, z, y, 0);
						} catch (...) {
							playerCreature->error("unreported exception caught while teleporting");
						}

						structureObject->wlock();
					}
				}
			}
		}

		// Vendors stay inside the house. They stop selling while it is packed (items hidden from search, maintenance
		// paused) and start again when the house is placed.
		if (structureObject->isBuildingObject()) {
			ManagedReference<BuildingObject*> vendorBuilding = cast<BuildingObject*>(structureObject.get());

			for (uint32 i = 1; i <= vendorBuilding->getTotalCellNumber(); ++i) {
				ManagedReference<CellObject*> cell = vendorBuilding->getCell(i);

				if (cell == nullptr)
					continue;

				for (int j = 0; j < cell->getContainerObjectsSize(); ++j) {
					ManagedReference<SceneObject*> obj = cell->getContainerObject(j);

					if (obj == nullptr || !obj->isVendor())
						continue;

					TangibleObject* vendor = obj->asTangibleObject();

					if (vendor == nullptr)
						continue;

					Locker vendorLocker(vendor, structureObject);

					VendorManager::instance()->suspendVendor(vendor);
				}
			}
		}

		// The owner no longer owns it (frees the lot) and loses the waypoint.
		ManagedReference<SceneObject*> owner = zone->getZoneServer()->getObject(structureObject->getOwnerObjectID());

		if (owner != nullptr) {
			ManagedReference<SceneObject*> ghost = owner->getSlottedObject("ghost");

			if (ghost != nullptr && ghost->isPlayerObject()) {
				PlayerObject* playerObject = cast<PlayerObject*>(ghost.get());
				playerObject->removeOwnedStructure(structureObject);

				uint64 waypointID = structureObject->getWaypointID();

				if (waypointID != 0)
					playerObject->removeWaypoint(waypointID, true, true);
			}
		}

		structureObject->setWaypointID(0);

		// The sign and terminals are placed in the world and are rebuilt when the house is placed again. The access
		// lists (admin, entry, ban, ...) stay as they are and apply again when it is placed.
		if (structureObject->isBuildingObject()) {
			BuildingObject* buildingObject = cast<BuildingObject*>(structureObject.get());
			buildingObject->destroyChildObjects();
			buildingObject->setSignObject(nullptr);
		}

		{
			// Removing the building from the zone must leave the rooms and everything in them alone.
			PackingStructures::Scope packing(structureObject->getObjectID());

			structureObject->destroyObjectFromWorld(true);
		}

		// Save it with no zone, so the server does not put it back into the world the next time it starts.
		structureObject->updateToDatabase();

		structureObject->info(true) << "packed with its contents into a deed";
	}
};

#endif /* REPACKSTRUCTURETASK_H_ */
