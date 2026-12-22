#!/usr/bin/env python3
"""Lets backpacks be worn with Jedi robes and cloaks (TRE_src/holocron3).

A wearable's arrangement file lists every equipment slot it occupies. The Jedi robe arrangements (jedi_jumpsuit,
jedi_jumpsuit_02, jedi_robe) and the "noback" robe and cloak arrangements all include the back slot, which is where a
backpack goes, so the backpack could not be worn with them. This writes copies of those arrangement files without the
back slot into the holocron3 staging folder and rebuilds TRE/pending/holocron3.tre (server and client both load it).

Already-worn robes keep the back slot until they are taken off and put on again.

  python3 tools/robe_slots.py [client_dir]
"""
import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import crafters_guild as C
import tre_tool as T

PREFIX = "abstract/slot/arrangement/wearables/"
NAMES = ["jedi_jumpsuit", "jedi_jumpsuit_02", "jedi_robe", "cloak_noback", "robe_longsleeve_noback", "robe_shortsleeve_noback"]
REMOVE = "back"


def parse(data):
    """FORM ARGD / FORM 000x / ARG  <slot names, NUL-terminated> -> (version tag, [slot names])."""
    assert data[:4] == b"FORM" and data[8:12] == b"ARGD" and data[12:16] == b"FORM", "unexpected arrangement layout"
    version = data[20:24]
    assert data[24:28] == b"ARG ", "unexpected arrangement layout"
    size = struct.unpack(">I", data[28:32])[0]
    names = [n.decode() for n in data[32:32 + size].split(b"\0") if n]
    return version, names


def build(version, names):
    body = b"".join(n.encode() + b"\0" for n in names)
    arg = b"ARG " + struct.pack(">I", len(body)) + body
    inner = b"FORM" + struct.pack(">I", 4 + len(arg)) + version + arg
    return b"FORM" + struct.pack(">I", 4 + len(inner)) + b"ARGD" + inner


def main():
    client_dir = sys.argv[1] if len(sys.argv) > 1 else C.DEFAULT_CLIENT
    for name in NAMES:
        path = PREFIX + name + ".iff"
        data = C.client_effective(client_dir, path)

        if data is None:
            print("skip", path, "(not in the client)")
            continue

        version, names = parse(data)
        kept = [n for n in names if n != REMOVE]
        assert build(version, names) == data, "re-serialising %s does not match the original" % path
        out = os.path.join(C.STAGE, path)
        C.write(out, build(version, kept))
        print("%-26s %2d slots -> %2d%s" % (name, len(names), len(kept), "" if len(kept) != len(names) else "  (no back slot)"))

    os.makedirs(os.path.dirname(C.OUT_TRE), exist_ok=True)
    n, size = T.build_tre(T.collect_from_dir(C.STAGE), C.OUT_TRE)
    print("wrote %s: %d records, %d bytes" % (C.OUT_TRE, n, size))


if __name__ == "__main__":
    main()
