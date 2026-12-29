#!/usr/bin/env python3
"""Adds Frostfang's Horn client files (made by frostfang_horn_templates.py) to an existing holocron3.tre without touching
anything else in it: overlay_horn.py IN.tre OUT.tre. Used for both the Live-matching holocron3 and the local dev client one."""
import os
import shutil
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import tre_tool as T
import frostfang_horn_templates as H
import frostfang_pup_templates as P

src, dst = sys.argv[1], sys.argv[2]
TERRAIN = {"crafting_guild_joat_novice": 5, "crafting_guild_joat_master": 10}
tmp = tempfile.mkdtemp(prefix="h3_")
for r in T.open_tre(src):
    out = os.path.join(tmp, r.name)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    T.extract(src, r, out)
files = [H.NEW, H.MODIFIERS, H.OBJ_ATTR, H.BARC, H.MON_NAME, *H.missing_files(), H.ATAT_SKT, "string/en/frostfang_n.stf", "string/en/frostfang_d.stf", *H.vehicle_files(), H.JEDI_SPAM, H.EXAR_POLE, *H.GEN4_BLADES, *H.JETPACK_HOVER, H.STATION_HOPPER, H.WHITE_PALETTE, H.CORUSCANT_MAP, *H.INVENTORIES]
files = list(dict.fromkeys(files))
for f in files:
    s = os.path.join(H.STAGE, f)
    d = os.path.join(tmp, f)
    os.makedirs(os.path.dirname(d), exist_ok=True)
    shutil.copy(s, d)
import lock_fs_skill_points as L
sk = os.path.join(tmp, L.SKILLS)
data = bytearray(open(sk, "rb").read())
print("halved force_sensitive XP on", L.halve_force_sensitive_xp(data), "rows")
# Terrain negotiation (the slope_move skill mod): the Jack of All Trades novice box grants 5 and its master box 10
import skills_table as ST
table = ST.Table(bytes(data))
mods = table.cols.index("SKILL_MODS")
for row in table.rows:
    want = TERRAIN.get(row[0])
    if want is not None:
        kept = [m for m in row[mods].split(",") if m and not m.startswith("slope_move=")]
        row[mods] = ",".join(kept + ["slope_move=%d" % want])
        print("terrain negotiation", row[0], "->", row[mods])
import melee_bounty_hunter as MBH
print("melee bounty hunter rows", MBH.add_rows(table))
data = table.serialize()
open(sk, "wb").write(data)
MBH.add_strings(tmp, os.path.expanduser("~/Games/SWGemu/SWGEmu"))
P.CRC_SRC = os.path.join(tmp, "misc", "object_template_crc_string_table.iff")
P.STAGE = tmp
P.add_crc_entries([H.NEW, *H.INVENTORIES])
T.build_tre(T.collect_from_dir(tmp), dst)
print("built", dst)
