#!/usr/bin/env python3
"""Adds the missing camp schematic ingredient slot names to craft_item_ingredients_n/_d (TRE_src/holocron3).

The camp kit and camp module schematics name their slots with keys the stock client has no string for, so the
crafting window showed 'craft_item_ingredients_n:[battery_module]'. Run, then rebuild holocron3.tre:
  python3 tools/camp_ingredient_strings.py [client_dir]
"""
import glob
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build_client_tre as B
import crafters_guild as C
import tre_tool as T

ROOT = C.ROOT
SCHEMATICS = os.path.join(ROOT, "MMOCoreORB/bin/scripts/object/draft_schematic")

NAMES = {"crafting_station": "Crafting Station", "field_supplies": "Field Supplies"}


def title(key):
    return NAMES.get(key) or key.replace("_", " ").title()


def main():
    client_dir = sys.argv[1] if len(sys.argv) > 1 else C.DEFAULT_CLIENT
    keys = set()
    for f in glob.glob(SCHEMATICS + "/camp/**/*.lua", recursive=True) + glob.glob(SCHEMATICS + "/scout/item_camp*.lua"):
        m = re.search(r"ingredientTitleNames\s*=\s*\{([^}]*)\}", open(f).read())
        if m:
            keys.update(re.findall(r'"([^"]+)"', m.group(1)))

    for table in ("craft_item_ingredients_n", "craft_item_ingredients_d"):
        name = "string/en/%s.stf" % table
        ours_path = os.path.join(C.SRC, name)
        ours = open(ours_path, "rb").read() if os.path.exists(ours_path) else None
        client = C.client_effective(client_dir, name)
        base = client or ours
        if client is not None and ours is not None:
            base, _ = B.stf_merge(client, ours)
        have = set(B.stf_parse(base)[3].values())
        add = {k: title(k) for k in sorted(keys) if k not in have}
        C.write(os.path.join(C.STAGE, name), C.stf_with(base, add))
        print("wrote %s (+%d keys)" % (name, len(add)))

    os.makedirs(os.path.dirname(C.OUT_TRE), exist_ok=True)
    n, size = T.build_tre(T.collect_from_dir(C.STAGE), C.OUT_TRE)
    print("wrote %s: %d records, %d bytes" % (C.OUT_TRE, n, size))


if __name__ == "__main__":
    main()
