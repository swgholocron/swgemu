#!/usr/bin/env python3
"""Set run speed and run acceleration inside the client templates of the original vehicles.

The game client moves a rider at the speed in the vehicle's own client template, not at the speed the server sends,
so changing the server alone leaves the vehicles at their stock speed. This patches the two floats in each
TRE_src/holocron/object/mobile/vehicle/shared_<name>.iff (the speed and acceleration parameters hold {run, walk}).

Usage: vehicle_template_speeds.py <staging_dir> <run_speed> <run_accel>     (keep in step with MovementSpeedScale.h)
"""
import os
import re
import struct
import sys

VEHICLES = ["speederbike", "speederbike_flash", "speederbike_swoop", "landspeeder_av21",
            "landspeeder_x31", "landspeeder_x34", "landspeeder_xp38", "jetpack"]


def patch_param(data, name, run_value):
    key = name.encode() + b"\x00"
    i = data.find(key)
    if i < 0:
        raise ValueError("parameter %s not found" % name)
    start = i + len(key)
    # layout after the name: count (u32), then per value 0x01 0x20 <float32>
    count = struct.unpack("<I", data[start:start + 4])[0]
    if count < 1 or data[start + 4:start + 6] != b"\x01\x20":
        raise ValueError("unexpected layout for %s" % name)
    pos = start + 6
    old = struct.unpack("<f", data[pos:pos + 4])[0]
    return data[:pos] + struct.pack("<f", run_value) + data[pos + 4:], old


def main():
    staging, run_speed, run_accel = sys.argv[1], float(sys.argv[2]), float(sys.argv[3])
    for name in VEHICLES:
        path = os.path.join(staging, "object/mobile/vehicle/shared_%s.iff" % name)
        data = open(path, "rb").read()
        data, old_speed = patch_param(data, "speed", run_speed)
        data, old_accel = patch_param(data, "acceleration", run_accel)
        open(path, "wb").write(data)
        print("%-20s speed %s -> %s   accel %s -> %s" % (name, old_speed, run_speed, old_accel, run_accel))


if __name__ == "__main__":
    main()
