/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.*/

#ifndef FEATURES_H_
#define FEATURES_H_

#include "system/lang.h"
#include "system/util/HashTable.h"

namespace server {
 namespace features {

class Features {
protected:
	HashTable<String, String> options;

public:
	Features();

	bool loadFeatures();

	inline bool hasFeature(const String& key) {
		return options.containsKey(key);
	}

	// Value set for the feature in conf/features.lua, or defaultValue when it is not set there.
	String getFeature(const String& key, const String& defaultValue = "") const;

	void setFeature(const String& key, const String& value);

	// The features read from conf/features.lua, loaded the first time they are asked for.
	static Features* instance();
};

}
}

#endif /* FEATURES_H_ */
