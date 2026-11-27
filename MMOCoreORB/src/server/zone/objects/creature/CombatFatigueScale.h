/*
 * Battle fatigue gained in combat is scaled down server-wide.
 */

#ifndef COMBATFATIGUESCALE_H_
#define COMBATFATIGUESCALE_H_

#include "system/lang.h"

namespace CombatFatigueScale {
	// Share of the stock battle fatigue a creature gains from combat (wounds and damage-over-time). 0.25 = 75% less.
	static constexpr float GAIN = 0.25f;

	// Scales an amount of battle fatigue. The fractional part is rounded up with that probability, so a single
	// point of fatigue is still gained about 25% of the time and the average comes out at exactly GAIN.
	inline int scale(int amount) {
		if (amount <= 0)
			return amount;

		float scaled = (float)amount * GAIN;
		int whole = (int)scaled;
		float remainder = scaled - (float)whole;

		if (remainder > 0.f && (float)System::random(9999) < remainder * 10000.f)
			whole++;

		return whole;
	}
}

#endif /* COMBATFATIGUESCALE_H_ */
