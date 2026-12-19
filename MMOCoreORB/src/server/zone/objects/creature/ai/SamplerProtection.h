#ifndef SAMPLERPROTECTION_H_
#define SAMPLERPROTECTION_H_

#include <chrono>
#include <mutex>
#include <unordered_map>

#include "system/lang.h"

// An Artisan who stops sampling (stands up, sits or lies down, which cancels the sample run) keeps the sampling
// protection for a grace period so they can get back to sampling before mobs can see them again.
namespace SamplerProtection {
	static const int GRACE_SECONDS = 60;

	typedef std::chrono::steady_clock Clock;

	inline std::mutex& graceMutex() {
		static std::mutex m;
		return m;
	}

	inline std::unordered_map<uint64, Clock::time_point>& graceMap() {
		static std::unordered_map<uint64, Clock::time_point> map;
		return map;
	}

	inline void startGrace(uint64 playerID) {
		std::lock_guard<std::mutex> guard(graceMutex());
		graceMap()[playerID] = Clock::now() + std::chrono::seconds(GRACE_SECONDS);
	}

	inline void endGrace(uint64 playerID) {
		std::lock_guard<std::mutex> guard(graceMutex());
		graceMap().erase(playerID);
	}

	inline bool hasGrace(uint64 playerID) {
		std::lock_guard<std::mutex> guard(graceMutex());
		auto& map = graceMap();
		auto it = map.find(playerID);

		if (it == map.end())
			return false;

		if (Clock::now() >= it->second) {
			map.erase(it);
			return false;
		}

		return true;
	}
}

#endif /* SAMPLERPROTECTION_H_ */
