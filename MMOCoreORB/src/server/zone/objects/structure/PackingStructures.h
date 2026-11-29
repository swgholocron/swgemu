/*
 * Marks structures that are being packed into a deed (see RepackStructureTask). While a building is marked, removing it
 * from the zone leaves everything inside it where it is, instead of emptying every room and destroying vendors, which is
 * what BuildingObject::notifyRemoveFromZone does for a building that is really being destroyed.
 */

#ifndef PACKINGSTRUCTURES_H_
#define PACKINGSTRUCTURES_H_

#include "system/lang.h"

namespace PackingStructures {
	inline Mutex& getMutex() {
		static Mutex mutex;

		return mutex;
	}

	inline SortedVector<uint64>& getIDs() {
		static SortedVector<uint64> ids;

		return ids;
	}

	inline bool isPacking(uint64 structureID) {
		Locker locker(&getMutex());

		return getIDs().contains(structureID);
	}

	// The structure counts as being packed while a Scope for it is alive.
	class Scope {
		uint64 structureID;

	public:
		Scope(uint64 id) : structureID(id) {
			Locker locker(&getMutex());

			getIDs().put(structureID);
		}

		~Scope() {
			Locker locker(&getMutex());

			getIDs().drop(structureID);
		}
	};
}

#endif /* PACKINGSTRUCTURES_H_ */
