/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.*/

#ifndef FESTIVETOKENSCOMMAND_H_
#define FESTIVETOKENSCOMMAND_H_

#include "server/zone/managers/director/DirectorManager.h"

// /festiveTokens: tells the player how many Festive Tokens they hold. The Life Day festival keeps the count in
// the screenplay (no inventory item), and the Lua side builds the message.
class FestiveTokensCommand : public QueueCommand {
public:
	FestiveTokensCommand(const String& name, ZoneProcessServer* server)
		: QueueCommand(name, server) {
	}

	int doQueueCommand(CreatureObject* creature, const uint64& target, const UnicodeString& arguments) const {
		if (!creature->isPlayerCreature())
			return GENERALERROR;

		Lua* lua = DirectorManager::instance()->getLuaInstance();

		Reference<LuaFunction*> luaShowTokens = lua->createFunction("LifeDayFestival", "showTokens", 0);
		*luaShowTokens << creature;

		luaShowTokens->callFunction();

		return SUCCESS;
	}
};

#endif // FESTIVETOKENSCOMMAND_H_
