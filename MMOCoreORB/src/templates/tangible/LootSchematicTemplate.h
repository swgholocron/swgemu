/*
 * LootSchematicTemplate.h
 *
 *  Created on: Dec 29, 2011
 *      Author: kyle
 */

#ifndef LOOTSCHEMATICTEMPLATE_H_
#define LOOTSCHEMATICTEMPLATE_H_

#include "templates/SharedTangibleObjectTemplate.h"

class LootSchematicTemplate: public SharedTangibleObjectTemplate {
protected:

	String targetDraftSchematic;
	int targetUseCount;
	// Optional: when targetUseCountMax > 0, each learn rolls targetUseCountMin..targetUseCountMax crafts instead.
	int targetUseCountMin;
	int targetUseCountMax;
	String requiredSkill;


public:
	LootSchematicTemplate() {
		targetDraftSchematic = "";
		targetUseCount = 1;
		targetUseCountMin = 0;
		targetUseCountMax = 0;
		requiredSkill = "";
	}

	~LootSchematicTemplate() {

	}

	void readObject(LuaObject* templateData) {
		SharedTangibleObjectTemplate::readObject(templateData);

		targetDraftSchematic = templateData->getStringField("targetDraftSchematic");
		targetUseCount = templateData->getIntField("targetUseCount");
		targetUseCountMin = templateData->getIntField("targetUseCountMin");
		targetUseCountMax = templateData->getIntField("targetUseCountMax");
		requiredSkill = templateData->getStringField("requiredSkill");

	}

	const String& getTargetDraftSchematic() {
		return targetDraftSchematic;
	}

	const String& getRequiredSkill() {
		return requiredSkill;
	}

	int getTargetUseCount() {
		return targetUseCount;
	}

	bool hasUseCountRange() {
		return targetUseCountMax > 0 && targetUseCountMax >= targetUseCountMin;
	}

	int getTargetUseCountMin() {
		return targetUseCountMin;
	}

	int getTargetUseCountMax() {
		return targetUseCountMax;
	}

	// Number of crafts a player gets when learning the schematic: the fixed count, or a fresh roll in the range.
	int rollTargetUseCount() {
		if (!hasUseCountRange())
			return targetUseCount;

		return targetUseCountMin + System::random(targetUseCountMax - targetUseCountMin);
	}

};


#endif /* LOOTSCHEMATICTEMPLATE_H_ */
