#!/usr/bin/env python3
"""Builds the starport list for the Hydian Crossroads shuttle pilots (custom_scripts/screenplays/hydian_crossroads/).

  hydian_starports.py     write custom_scripts/screenplays/hydian_crossroads/starports.lua

Every interplanetary travel point in managers/planet/planet_manager.lua that belongs to a starport building in its
planet's world snapshot becomes one entry:
  - where the station's pilot lands players: the travel point itself (where the game's own shuttles set down)
  - where the pilot who flies players up stands: inside the starport, beside one of its ticket terminals

The ticket terminals are child objects of the starport building templates (object/building/*/starport_*.lua and
friends), so the pilot's spot is a fixed offset in the same cell for each kind of building (PILOT_SPOTS below). Snapshots
come from the TREs in the server's load order. Rerun after changing the travel points; do not hand-edit the output.
"""
import math
import os
import re
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import profession_calculator as P  # noqa: E402  (TRE file access in load order)

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SCRIPTS = os.path.join(ROOT, "MMOCoreORB/bin/scripts")
PLANET_MANAGER = os.path.join(SCRIPTS, "managers/planet/planet_manager.lua")
OUT = os.path.join(SCRIPTS, "custom_scripts/screenplays/hydian_crossroads/starports.lua")

# Starport buildings (client template name in the snapshot) -> where the pilot stands, in building space:
# (cell, x, z, y, heading). Each spot is beside the ticket terminals the building template places in that cell.
PILOT_SPOTS = {
    # The two middle terminals of the main hall stand side by side at x -2.7 and 2.5, y 48.2, facing +y: the pilot
    # stands between them, facing the same way.
    "shared_starport_tatooine.iff": (4, 0.0, 0.639421, 48.17, 0),
    "shared_starport_corellia.iff": (4, 0.0, 0.639421, 48.17, 0),
    "shared_starport_naboo.iff": (4, 0.0, 0.639421, 48.17, 0),
    # Theed: the upper hall's terminals are at x -9.5 and 9.5, y -45.2, facing +y; the pilot is beside the west one.
    "shared_hangar_naboo_theed.iff": (5, -7.0, 7.97928, -45.24, 0),
    # Outpost starports have one terminal at x -3.1, y -17.6 facing west; the pilot stands beside it, facing the same way.
    # Moved 0.5 m toward the terminal and 0.5 m forward (the way it faces) at the owner's request.
    "shared_outpost_starport.iff": (1, -3.62, 0.146595, -16.1, 270),
}

PLANET_NAMES = {
    "corellia": "Corellia", "coruscant": "Coruscant", "dantooine": "Dantooine", "dathomir": "Dathomir",
    "endor": "Endor", "hoth": "Hoth", "kashyyyk": "Kashyyyk", "lok": "Lok", "naboo": "Naboo", "nalhutta": "Nal Hutta",
    "rori": "Rori", "taanab": "Taanab", "talus": "Talus", "tatooine": "Tatooine", "yavin4": "Yavin IV",
}

# How far a travel point may be from its starport building.
MATCH_RANGE = 250.0


def chunks(d, off, end):
    while off < end:
        tag = d[off:off + 4]
        size = struct.unpack(">I", d[off + 4:off + 8])[0]
        if tag == b"FORM":
            yield d[off + 8:off + 12].decode("latin1"), True, off + 12, off + 8 + size
        else:
            yield tag.decode("latin1"), False, off + 8, off + 8 + size
        off += 8 + size


def parse_snapshot(d):
    """World snapshot (.ws) nodes: id, parent, cell index, template and position (x, height, y)."""
    nodes, names = [], []

    def walk_node(s, e):
        for tag, form, a, b in chunks(d, s, e):
            if form and tag == "0000":
                for t2, f2, a2, b2 in chunks(d, a, b):
                    if t2 == "DATA":
                        v = struct.unpack("<iiii4f3ffI", d[a2:a2 + 52])
                        nodes.append({"id": v[0], "parent": v[1], "name": v[2], "cell": v[3], "pos": v[8:11]})
                    elif f2 and t2 == "NODE":
                        walk_node(a2, b2)
            elif form and tag == "NODE":
                walk_node(a, b)

    def walk(s, e):
        for tag, form, a, b in chunks(d, s, e):
            if form and tag == "NODE":
                walk_node(a, b)
            elif form:
                walk(a, b)
            elif tag == "OTNL":
                n = struct.unpack("<i", d[a:a + 4])[0]
                names.extend(x.decode("latin1") for x in d[a + 4:b].split(b"\0")[:n])

    walk(0, len(d))

    for n in nodes:
        n["template"] = names[n["name"]].split("/")[-1] if 0 <= n["name"] < len(names) else "?"

    return nodes


def travel_points():
    planet, points = None, []

    for line in open(PLANET_MANAGER):
        m = re.match(r"^([a-z0-9_]+) = \{", line)
        if m:
            planet = m.group(1)
        m = re.search(r'name = "([^"]+)", x = ([-\d.]+), z = ([-\d.]+), y = ([-\d.]+), interplanetaryTravelAllowed = 1', line)
        if m:
            points.append((planet, m.group(1), float(m.group(2)), float(m.group(3)), float(m.group(4))))

    return points


def main():
    files = P.Files(P.tre_order(None))
    snapshots = {}
    entries = []

    for planet, name, x, z, y in travel_points():
        if planet not in snapshots:
            data = files.get("snapshot/%s.ws" % planet)
            snapshots[planet] = parse_snapshot(data) if data else []

        nodes = snapshots[planet]
        best = None

        for n in nodes:
            if n["parent"] == 0 and n["template"] in PILOT_SPOTS:
                dist = math.hypot(n["pos"][0] - x, n["pos"][2] - y)
                if dist < MATCH_RANGE and (best is None or dist < best[0]):
                    best = (dist, n)

        if best is None:
            print("skipped %s: %s (no starport building)" % (planet, name))
            continue

        building = best[1]
        cell, px, pz, py, heading = PILOT_SPOTS[building["template"]]
        cells = [n for n in nodes if n["parent"] == building["id"] and n["cell"] == cell]

        if not cells:
            print("skipped %s: %s (starport has no cell %d)" % (planet, name, cell))
            continue

        # A shuttle stop beside a starport matches the same building: keep only the travel point closest to it.
        same = [e for e in entries if e[6] == cells[0]["id"]]

        if same and same[0][-1] <= best[0]:
            print("skipped %s: %s (same starport as %s)" % (planet, name, same[0][2]))
            continue

        entries = [e for e in entries if e[6] != cells[0]["id"]]
        entries.append((PLANET_NAMES.get(planet, planet.capitalize()), planet, name, x, z, y, cells[0]["id"], px, pz, py, heading, best[0]))

    entries = [e[:-1] for e in entries]

    entries.sort(key=lambda e: (e[0], e[2]))

    lines = ["-- Generated by tools/hydian_starports.py: the starports the Hydian Crossroads shuttle pilots serve.",
             "-- { planet label, planet, starport, landing x, z, y (the travel point), pilot cell id, pilot x, z, y, heading }",
             "-- The pilot stands beside the starport's ticket terminals.", "",
             "HydianStarports = {"]

    for e in entries:
        lines.append('\t{ "%s", "%s", "%s", %.2f, %.2f, %.2f, %d, %.2f, %.2f, %.2f, %d },' % e)

    lines.append("}")
    open(OUT, "w").write("\n".join(lines) + "\n")
    print("wrote %d starports to %s" % (len(entries), OUT))


if __name__ == "__main__":
    main()
