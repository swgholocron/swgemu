/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.*/

#include "Features.h"
#include "engine/lua/Lua.h"

using namespace server::features;

namespace {
	// The features.lua being loaded; the Lua function feature() below stores into it.
	Features* loadingFeatures = nullptr;

	// feature("key", "value")
	int luaFeature(lua_State* L) {
		if (lua_gettop(L) != 2 || loadingFeatures == nullptr)
			return 0;

		String value = Lua::getStringParameter(L);
		String key = Lua::getStringParameter(L);

		loadingFeatures->setFeature(key, value);

		return 0;
	}
}

Features::Features() {
}

bool Features::loadFeatures() {
	Lua lua;

	lua.init();
	lua.registerFunction("feature", luaFeature);

	loadingFeatures = this;

	bool loaded = lua.runFile("conf/features.lua");

	loadingFeatures = nullptr;

	return loaded;
}

String Features::getFeature(const String& key, const String& defaultValue) const {
	if (!options.containsKey(key))
		return defaultValue;

	return options.get(key);
}

void Features::setFeature(const String& key, const String& value) {
	options.put(key, value);
}

Features* Features::instance() {
	static Features* features = [] {
		Features* loaded = new Features();
		loaded->loadFeatures();

		return loaded;
	}();

	return features;
}
