/*
 * HolocronMenuComponent.cpp
 *
 *  Created on: 01/23/2012
 *      Author: xyborn
 */

#include "HolocronMenuComponent.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/scene/SceneObject.h"
#include "server/zone/objects/player/HolocronStudy.h"
#include "server/zone/packets/object/ObjectMenuResponse.h"

// The holocron's first radial entry (20, normally "Use") is renamed to what it does here (see HolocronStudy.h).
void HolocronMenuComponent::fillObjectMenuResponse(SceneObject* sceneObject, ObjectMenuResponse* menuResponse, CreatureObject* player) const {
	TangibleObjectMenuComponent::fillObjectMenuResponse(sceneObject, menuResponse, player);

	if (player == nullptr || !sceneObject->isASubChildOf(player))
		return;

	if (!HolocronStudy::isDisplayHolocron(sceneObject))
		menuResponse->addRadialMenuItem(20, 3, "Study Holocron");
}

int HolocronMenuComponent::handleObjectMenuSelect(SceneObject* sceneObject, CreatureObject* creature, byte selectedID) const {
	if (selectedID != 20)
		return TangibleObjectMenuComponent::handleObjectMenuSelect(sceneObject, creature, selectedID);

	if (!sceneObject->isASubChildOf(creature))
		return 0;

	HolocronStudy::openMenu(creature, sceneObject);

	return 0;
}

