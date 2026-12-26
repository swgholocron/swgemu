#ifndef SERVERTOKENSCOMMAND_H_
#define SERVERTOKENSCOMMAND_H_

#include "server/zone/managers/director/DirectorManager.h"
#include "server/zone/managers/player/PlayerManager.h"

// /server tokens <first name> <amount>: gives (or with a negative amount takes back) Life Day Festive Tokens, for an admin
// (level 15 and up) putting right a purchase. The tokens are not counted as earned, so they cannot open the winter vault.
class ServerTokensCommand {
	const static int GENERALERROR = 0;
	const static int SUCCESS = 1;

public:
	static int executeCommand(CreatureObject* creature, uint64 target, const UnicodeString& arguments) {
		PlayerObject* ghost = creature->getPlayerObject().get();

		if (ghost == nullptr || ghost->getAdminLevel() < 15) {
			return GENERALERROR;
		}

		StringTokenizer tokenizer(arguments.toString());

		String name = tokenizer.hasMoreTokens() ? tokenizer.getStringToken() : "";
		int amount = tokenizer.hasMoreTokens() ? tokenizer.getIntToken() : 0;

		if (name.isEmpty() || amount == 0) {
			creature->sendSystemMessage("Usage: /server tokens <first name> <amount>");
			return GENERALERROR;
		}

		ManagedReference<CreatureObject*> targetPlayer = creature->getZoneServer()->getPlayerManager()->getPlayer(name);

		if (targetPlayer == nullptr) {
			creature->sendSystemMessage("No player named " + name + ".");
			return GENERALERROR;
		}

		Lua* lua = DirectorManager::instance()->getLuaInstance();

		Reference<LuaFunction*> luaGrant = lua->createFunction("LifeDayFestival", "adminGrant", 0);
		*luaGrant << creature;
		*luaGrant << targetPlayer.get();
		*luaGrant << amount;

		luaGrant->callFunction();

		return SUCCESS;
	}
};

#endif // SERVERTOKENSCOMMAND_H_
