#!/usr/bin/env python3
"""Client files for the craftable Umakk and Adeen lightsaber schematics.

For each saber this stages into TRE_src/holocron3/:
  object/draft_schematic/weapon/lightsaber/shared_sword_lightsaber_<name>.iff     the Bloodfin Gen 5 one-handed draft schematic
                                                                                  (stats 281-294 / 381-406) pointing at the crafted saber
  object/weapon/melee/sword/crafted_saber/shared_sword_lightsaber_<name>_crafted.iff   a copy of the saber's client template
plus their object template CRC table entries. Then overlays them on an existing holocron3.tre:
  umakk_adeen_schematics.py IN.tre OUT.tre
"""
import os
import shutil
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import tre_tool as T
import saber_schematics as S
import frostfang_pup_templates as P

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
STAGE = P.STAGE
DRAFT_SRC = os.path.join(ROOT, "TRE_src/holocron/object/draft_schematic/weapon/lightsaber/shared_sword_lightsaber_one_handed_gen5.iff")
OLD = b"object/weapon/melee/sword/crafted_saber/shared_sword_lightsaber_one_handed_pvp_bf.iff"
NAMES = ["umakk", "adeen"]
DRAFT = "object/draft_schematic/weapon/lightsaber/shared_sword_lightsaber_%s.iff"
CRAFTED = "object/weapon/melee/sword/crafted_saber/shared_sword_lightsaber_%s_crafted.iff"
SABER = "object/weapon/melee/shared_sword_lightsaber_%s.iff"


def stage():
    files = []
    src = open(DRAFT_SRC, "rb").read()
    for n in NAMES:
        new = (CRAFTED % n).encode()
        root = S.parse(src)
        hit = []

        def walk(nodes):
            for x in nodes:
                if x.children is not None:
                    walk(x.children)
                elif x.tag == b"XXXX" and x.data.startswith(b"craftedSharedTemplate\x00") and OLD in x.data:
                    x.data = x.data.replace(OLD, new)
                    hit.append(1)

        walk(root)
        assert len(hit) == 1, "crafted template not found in the draft schematic"
        out = os.path.join(STAGE, DRAFT % n)
        os.makedirs(os.path.dirname(out), exist_ok=True)
        open(out, "wb").write(S.dump(root))
        files.append(DRAFT % n)

        saber = os.path.join(STAGE, SABER % n)
        out = os.path.join(STAGE, CRAFTED % n)
        os.makedirs(os.path.dirname(out), exist_ok=True)
        shutil.copy(saber, out)
        files.append(CRAFTED % n)
    return files


if __name__ == "__main__":
    files = stage()
    for f in files:
        print("staged", f)
    if len(sys.argv) == 3:
        src, dst = sys.argv[1:]
        tmp = tempfile.mkdtemp(prefix="h3_")
        for r in T.open_tre(src):
            out = os.path.join(tmp, r.name)
            os.makedirs(os.path.dirname(out), exist_ok=True)
            T.extract(src, r, out)
        for f in files:
            d = os.path.join(tmp, f)
            os.makedirs(os.path.dirname(d), exist_ok=True)
            shutil.copy(os.path.join(STAGE, f), d)
        P.CRC_SRC = os.path.join(tmp, "misc", "object_template_crc_string_table.iff")
        P.STAGE = tmp
        P.add_crc_entries(files)
        T.build_tre(T.collect_from_dir(tmp), dst)
        print("built", dst)
