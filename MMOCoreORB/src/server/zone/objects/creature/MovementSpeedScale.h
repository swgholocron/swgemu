/*
 * Server-wide movement speed multipliers, applied on top of each template's own speed.
 */

#ifndef MOVEMENTSPEEDSCALE_H_
#define MOVEMENTSPEEDSCALE_H_

namespace MovementSpeedScale {
	// Players on foot (run and walk).
	static constexpr float PLAYER = 2.f;

	// Run speed of the elite pod racers (their client templates say 76).
	static constexpr float POD_RACER_RUN_SPEED = 76.f;

	// The stock (non-custom) vehicles all run halfway between half a pod racer's speed (the previous setting, 38) and a
	// full pod racer (76), whatever their own template says.
	static constexpr float ORIGINAL_VEHICLE_RUN_SPEED = (POD_RACER_RUN_SPEED * 0.5f + POD_RACER_RUN_SPEED) * 0.5f;

	// Every custom (non-stock) vehicle runs 25% faster than the stock ones, or at its own template speed if that is
	// faster still (the pod racers and the other 76s).
	static constexpr float CUSTOM_VEHICLE_RUN_SPEED = ORIGINAL_VEHICLE_RUN_SPEED * 1.25f;

	// Every creature mount (bantha, dewback, kaadu, ...) runs 15% slower than a stock vehicle such as a swoop, whatever the
	// mount speed table says.
	static constexpr float MOUNT_RUN_SPEED = ORIGINAL_VEHICLE_RUN_SPEED * 0.85f;

	// Run acceleration of the stock vehicles (pod racers use 11, the stock templates 7 to 10).
	static constexpr float ORIGINAL_VEHICLE_RUN_ACCELERATION = 8.f;
}

#endif /* MOVEMENTSPEEDSCALE_H_ */
