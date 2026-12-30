/*
 * PlaceStructureComponent.cpp
 *
 *  Created on: Feb 5, 2012
 *      Author: xyborn
 */

#include "PlaceStructureComponent.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/managers/structure/StructureManager.h"
#include "server/zone/objects/structure/StructureObject.h"
#include "server/zone/objects/installation/InstallationObject.h"
#include "server/zone/objects/tangible/deed/structure/StructureDeed.h"
#include "server/zone/Zone.h"

int PlaceStructureComponent::placeStructure(StructureDeed* deed, CreatureObject* creature, float x, float y, int angle) const {
	Zone* zone = creature->getZone();

	if (zone != nullptr)
		StructureManager::instance()->placeStructureFromDeed(creature, deed, x, y, angle);

	return 0;
}

int PlaceStructureComponent::notifyStructurePlaced(StructureDeed* deed, CreatureObject* creature, StructureObject* structureObject) const {
	structureObject->setSurplusMaintenance(deed->getSurplusMaintenance());
	structureObject->setSurplusPower(deed->getSurplusPower());

	if (structureObject->isInstallationObject()) {
		InstallationObject* installationObject = cast<InstallationObject*>(structureObject);
		float rate = deed->getExtractionRate();
		float hopper = deed->getHopperSize();

		// A deed with no crafted values (rate -999999, or none) would make a harvester that cannot run: use the elite defaults
		if (installationObject->isHarvesterObject() || installationObject->isGeneratorObject()) {
			if (rate <= 0)
				rate = 44;

			if (hopper <= 0)
				hopper = installationObject->isGeneratorObject() ? 175000 : 350000;
		}

		installationObject->setExtractionRate(rate);
		installationObject->setHopperSizeMax(hopper);
	}

	return 0;
}
