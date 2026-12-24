/*
 * Frostfang's Horn (Life Day festival): the examine window shows the looker's own cooldown. The Lua screenplay
 * (life_day_festival.lua) stores the time the horn can next be sounded on the player ("LifeDayFestival" / "hornReady",
 * seconds since 1970); this only reads it.
 */

#ifndef HORNCOOLDOWN_H_
#define HORNCOOLDOWN_H_

#include "engine/engine.h"
#include "server/zone/objects/tangible/TangibleObject.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/packets/scene/AttributeListMessage.h"

namespace HornCooldown {

	inline void fillAttributes(AttributeListMessage* alm, TangibleObject* horn, CreatureObject* looker) {
		if (horn == nullptr || looker == nullptr || horn->getObjectTemplate() == nullptr)
			return;

		if (!horn->getObjectTemplate()->getFullTemplateString().contains("life_day_horn"))
			return;

		PlayerObject* ghost = looker->getPlayerObject();

		if (ghost == nullptr)
			return;

		String value = ghost->getScreenPlayData("LifeDayFestival", "hornReady");

		Time now;
		int64 left = (value.isEmpty() ? 0 : (int64)UnsignedLong::valueOf(value)) - (int64)now.getTime();

		if (left <= 0) {
			alm->insertAttribute("@frostfang_n:horn_cooldown", "Ready");
			return;
		}

		StringBuffer text;
		text << (left / 60) << " min " << (left % 60) << " sec remaining";

		alm->insertAttribute("@frostfang_n:horn_cooldown", text.toString());
	}
}

#endif
