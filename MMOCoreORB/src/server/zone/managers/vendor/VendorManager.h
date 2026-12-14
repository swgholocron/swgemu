/*
 * VendorManager.h
 *
 *  Created on: Mar 23, 2011
 *      Author: polonel
 */

#ifndef VENDORMANAGER_H_
#define VENDORMANAGER_H_

#include "VendorSelectionNode.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/managers/name/NameManager.h"
#include "VendorOutfitManager.h"
#include "templates/creature/VendorCreatureTemplate.h"

namespace server {
namespace zone {
namespace managers {
namespace vendor {

class VendorManager : public Singleton<VendorManager>, public Mutex, public Logger, public Object {
protected:
	Reference<VendorSelectionNode*> rootNode;

	ManagedReference<ZoneProcessServer*> server;
	Reference<NameManager*> nameManager;

public:

	VendorManager();

	~VendorManager() {

	}

	void initialize(ZoneProcessServer* zserv);

	void loadLuaVendors();

	inline void loadVendorOutfits() {
		VendorOutfitManager::instance()->initialize();
	}

	bool isValidVendorName(const String& name);

	void handleDisplayStatus(CreatureObject* player, TangibleObject* vendor);

	String getTimeString(uint32 timestamp);

	void promptDestroyVendor(CreatureObject* player, TangibleObject* vendor);

	void promptRenameVendorTo(CreatureObject* player, TangibleObject* vendor);

	void destroyVendor(TangibleObject* vendor, const String& reason);

	/**
	 * Packs an initialized vendor into its owner's inventory together with its items, so it can be moved to another
	 * building without taking the items off first. The items are hidden from search and maintenance is paused.
	 * pre: player and vendor locked
	 */
	void packVendor(CreatureObject* player, TangibleObject* vendor);

	/**
	 * Takes an initialized vendor out of operation where it stands: its items leave the auction map (they stay in the
	 * database and are remembered on the vendor), search and the planet map are switched off and maintenance is paused.
	 * Used for a vendor that is packed into the owner's inventory and for vendors left inside a packed house.
	 * pre: vendor locked, vendor in the world
	 * @return false if the vendor was not running (nothing to do)
	 */
	bool suspendVendor(TangibleObject* vendor);

	/**
	 * Brings a suspended vendor back where it now stands: items listed again under its current location.
	 * pre: vendor locked, vendor in the world
	 * @return false if the vendor was not suspended
	 */
	bool resumeVendor(TangibleObject* vendor);

	/**
	 * Sets a packed vendor (dropped in a building) up again: its items are listed again at the new location.
	 * pre: player and vendor locked, the vendor is in the world
	 */
	void unpackVendor(CreatureObject* player, TangibleObject* vendor);

	/**
	 * Packs a vendor on staff's say (the market station registrar) and sends it to its owner with its items: into the
	 * owner's inventory when they are online with room, otherwise it is held out of the world until
	 * deliverHeldVendor is called for them.
	 * pre: vendor locked, vendor in the world
	 * @return 1 delivered to the inventory, 2 held, 0 failed
	 */
	int packVendorForOwner(TangibleObject* vendor);

	/**
	 * Puts a vendor held by packVendorForOwner into its owner's inventory.
	 * pre: player locked
	 * @return false if it is not theirs, not held, or the inventory is full
	 */
	bool deliverHeldVendor(CreatureObject* player, TangibleObject* vendor);

	void sendRegisterVendorTo(CreatureObject* player, TangibleObject* vendor);

	void handleRegisterVendorCallback(CreatureObject* player, TangibleObject* vendor, const String& planetMapCategoryName);

	void handleUnregisterVendor(CreatureObject* player, TangibleObject* vendor);

	void handleRenameVendor(CreatureObject* player, TangibleObject* vendor, String& name);

	// Vendor is locked coming in
	void randomizeVendorLooks(CreatureObject* vendor);

	void randomizeVendorClothing(CreatureObject* vendor, VendorCreatureTemplate* vendorTempl);

	void randomizeVendorHair(CreatureObject* vendor, VendorCreatureTemplate* vendorTempl);

	void randomizeVendorFeatures(CreatureObject* vendor, VendorCreatureTemplate* vendorTempl);

	void randomizeVendorHeight(CreatureObject* vendor, VendorCreatureTemplate* vendorTempl);

	inline VendorSelectionNode* getRootNode() {
		return rootNode;
	}
};

}
}
}
}

using namespace server::zone::managers::vendor;

#endif /* VENDORMANAGER_H_ */
