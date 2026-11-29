/*
* VendorMenuComponent.cpp
*
*  Created on: 5/27/2012
*      Author: kyle
*/

#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "VendorMenuComponent.h"
#include "server/zone/objects/scene/components/DataObjectComponentReference.h"
#include "server/zone/objects/tangible/components/vendor/VendorDataComponent.h"
#include "server/zone/packets/object/ObjectMenuResponse.h"
#include "server/zone/objects/player/sessions/vendor/VendorAdBarkingSession.h"
#include "server/zone/managers/vendor/VendorManager.h"
#include "server/zone/ZoneProcessServer.h"
#include "server/zone/objects/player/CraftersGuild.h"

void VendorMenuComponent::fillObjectMenuResponse(SceneObject* sceneObject, ObjectMenuResponse* menuResponse, CreatureObject* player) const {
	if (sceneObject == nullptr || !sceneObject->isVendor() || player == nullptr) {
		return;
	}

	if (sceneObject->isASubChildOf(player)) {
		// A packed vendor holds its owner's items, so it can only be dropped and set up again, never destroyed here.
		DataObjectComponentReference* packedData = sceneObject->getDataObjectComponent();

		if (packedData != nullptr && packedData->get() != nullptr && packedData->get()->isVendorData()) {
			VendorDataComponent* packedVendorData = cast<VendorDataComponent*>(packedData->get());

			if (packedVendorData != nullptr && packedVendorData->isPacked())
				return;
		}

		menuResponse->addRadialMenuItem(14, 3, "@ui:destroy");

		return;
	}

	auto ghost = player->getPlayerObject();

	if (ghost == nullptr) {
		return;
	}

	DataObjectComponentReference* data = sceneObject->getDataObjectComponent();

	if (data == nullptr || data->get() == nullptr || !data->get()->isVendorData()) {
		return;
	}

	VendorDataComponent* vendorData = cast<VendorDataComponent*>(data->get());

	if (vendorData == nullptr) {
		return;
	}

	// Vendor Control is only for the owner character: not for other characters on the owner's account, not for
	// characters on other accounts and not for staff.
	if (vendorData->getOwnerId() != player->getObjectID()) {
		return;
	}

	menuResponse->addRadialMenuItem(70, 3, "@player_structure:vendor_control");

	// Vendor owner control
	if (!vendorData->isInitialized()) {
		menuResponse->addRadialMenuItemToRadialID(70, 79, 3, "@player_structure:vendor_init");

		menuResponse->addRadialMenuItem(10, 3, "@ui_radial:item_pickup");

		menuResponse->addRadialMenuItem(51, 1, "@ui_radial:item_rotate");					  // Rotate
		menuResponse->addRadialMenuItemToRadialID(51, 52, 3, "@ui_radial:item_rotate_left");  // Rotate Left
		menuResponse->addRadialMenuItemToRadialID(51, 53, 3, "@ui_radial:item_rotate_right"); // Rotate Right

	} else {
		menuResponse->addRadialMenuItemToRadialID(70, 71, 3, "@player_structure:vendor_status");

		menuResponse->addRadialMenuItemToRadialID(70, 73, 3, "@player_structure:pay_vendor_t");
		menuResponse->addRadialMenuItemToRadialID(70, 74, 3, "@player_structure:withdraw_vendor_t");

		if (vendorData->isVendorSearchEnabled()) {
			menuResponse->addRadialMenuItemToRadialID(70, 75, 3, "@player_structure:disable_vendor_search");
		} else if (!vendorData->isOnStrike()) {
			menuResponse->addRadialMenuItemToRadialID(70, 75, 3, "@player_structure:enable_vendor_search");
		}

		if (CraftersGuild::hasSkill(player, "crafting_merchant_advertising_03")) {
			if (vendorData->isRegistered()) {
				menuResponse->addRadialMenuItemToRadialID(70, 76, 3, "@player_structure:unregister_vendor");
			} else if (!vendorData->isOnStrike()) {
				menuResponse->addRadialMenuItemToRadialID(70, 76, 3, "@player_structure:register_vendor");
			}
		}

		if (CraftersGuild::hasSkill(player, "crafting_merchant_advertising_01") && sceneObject->isCreatureObject()) {
			if (!vendorData->isAdBarkingEnabled()) {
				menuResponse->addRadialMenuItemToRadialID(70, 77, 3, "@player_structure:vendor_areabarks_on");
			} else {
				menuResponse->addRadialMenuItemToRadialID(70, 77, 3, "@player_structure:vendor_areabarks_off");
			}
		}
	}

	if (vendorData->isInitialized())
		menuResponse->addRadialMenuItemToRadialID(70, 80, 3, "@ui_radial:item_pickup"); // Pack the vendor up with its items

	// A packed vendor holds its owner's items; it has to be set up again before it can be removed.
	if (!vendorData->isPacked())
		menuResponse->addRadialMenuItemToRadialID(70, 78, 3, "@player_structure:remove_vendor");
}

int VendorMenuComponent::handleObjectMenuSelect(SceneObject* sceneObject,
		CreatureObject* player, byte selectedID) const {

	if (!sceneObject->isVendor())
		return 0;

	DataObjectComponentReference* data = sceneObject->getDataObjectComponent();
	if(data == nullptr || data->get() == nullptr || !data->get()->isVendorData()) {
		return 0;
	}

	VendorDataComponent* vendorData = cast<VendorDataComponent*>(data->get());
	if(vendorData == nullptr) {
		return 0;
	}

	ManagedReference<TangibleObject*> vendor = cast<TangibleObject*>(sceneObject);
	if(vendor == nullptr)
		return 0;

	bool owner = vendorData->getOwnerId() == player->getObjectID();

	if(!owner) {
		return TangibleObjectMenuComponent::handleObjectMenuSelect(sceneObject, player, selectedID);
	}

	switch (selectedID) {
	case 71: {
		VendorManager::instance()->handleDisplayStatus(player, vendor);
		return 0;
	}

	case 73: {
		vendorData->payMaintanence();
		return 0;
	}

	case 74: {
		vendorData->withdrawMaintanence();
		return 0;
	}

	case 75: {
		if (vendorData->isVendorSearchEnabled()) {
			vendorData->setVendorSearchEnabled(false);
			player->sendSystemMessage("@player_structure:vendor_search_disabled");
		} else if (!vendorData->isOnStrike()) {
			vendorData->setVendorSearchEnabled(true);
			player->sendSystemMessage("@player_structure:vendor_search_enabled");
		}

		return 0;
	}

	case 76: {
		if(CraftersGuild::hasSkill(player, "crafting_merchant_advertising_03")) {
			if (vendorData->isRegistered())
				VendorManager::instance()->handleUnregisterVendor(player, vendor);
			else if (!vendorData->isOnStrike())
				VendorManager::instance()->sendRegisterVendorTo(player, vendor);
		}
		return 0;
	}

	case 77: {
		if(CraftersGuild::hasSkill(player, "crafting_merchant_advertising_01") && vendor->isCreatureObject()) {
			if (!vendorData->isAdBarkingEnabled()) {

				if (player->containsActiveSession(SessionFacadeType::VENDORADBARKING)) {
					return 0;
				}

				ManagedReference<VendorAdBarkingSession*> session = new VendorAdBarkingSession(player, sceneObject->asTangibleObject());
				session->initializeSession();

			} else {
				vendorData->setAdBarking(false);
				player->sendSystemMessage("@player_structure:areabarks_disabled");
			}
		}
		return 0;
	}

	case 78: {
		if (vendorData->isPacked()) {
			player->sendSystemMessage("Set this vendor up again before removing it, so its items are not lost.");
			return 0;
		}

		VendorManager::instance()->promptDestroyVendor(player, vendor);
		return 0;
	}

	case 80: {
		VendorManager::instance()->packVendor(player, vendor);
		return 0;
	}


	case 79: {
		if (player->getRootParent() != vendor->getRootParent()) {
			player->sendSystemMessage("@player_structure:vendor_not_in_same_building");
			return 0;
		}

		if (vendorData->isInitialized()) {
			player->sendSystemMessage("@player_structure:vendor_already_initialized");
			return 0;
		}

		// A packed vendor gets its items listed again instead of starting out empty.
		if (vendorData->isPacked()) {
			VendorManager::instance()->unpackVendor(player, vendor);
			return 0;
		}

		player->sendSystemMessage("@player_structure:vendor_initialized");
		vendorData->setInitialized(true);
		vendorData->setEmpty();
		vendorData->scheduleVendorCheckTask(VendorDataComponent::VENDORCHECKINTERVAL);
		return 0;
	}

	default:
		return 0;
	};

	return 0;
}
