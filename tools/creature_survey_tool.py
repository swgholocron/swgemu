#!/usr/bin/env python3
"""Client and datatable files for the craftable Creature Survey Tool (the organic survey tool, which finds creature resources).

Stages into TRE_src/holocron3/:
  object/draft_schematic/item/shared_item_survey_tool_creature.iff   the flora survey tool draft schematic, pointing at shared_survey_tool_organic.iff
  datatables/crafting/schematic_group.iff                            holocron.tre's table plus a craftArtisanSurveyGroupA row for the new schematic
plus the object template CRC table entry. Then overlays them on an existing holocron3.tre:
  creature_survey_tool.py IN.tre OUT.tre
"""
import os
import shutil
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import tre_tool as T
import saber_schematics as S
import skills_table as ST
import frostfang_pup_templates as P

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
STAGE = P.STAGE
CLIENT = os.path.expanduser("~/Games/SWGemu/SWGEmu")
FLORA = "object/draft_schematic/item/shared_item_survey_tool_flora.iff"
DRAFT = "object/draft_schematic/item/shared_item_survey_tool_creature.iff"
OLD = b"object/tangible/survey_tool/shared_survey_tool_lumber.iff"
NEW = b"object/tangible/survey_tool/shared_survey_tool_organic.iff"
GROUP = "craftArtisanSurveyGroupA"
SERVER_DRAFT = "object/draft_schematic/item/item_survey_tool_creature.iff"
GROUP_TABLE = "datatables/crafting/schematic_group.iff"
GROUP_SRC = os.path.join(ROOT, "TRE_src/holocron", GROUP_TABLE)


def stage():
    src = os.path.join(CLIENT, "mtg_patch_010_object_01.tre")
    tmp = os.path.join(tempfile.mkdtemp(prefix="cst_"), "flora.iff")
    for r in T.open_tre(src):
        if r.name == FLORA:
            T.extract(src, r, tmp)
    root = S.parse(open(tmp, "rb").read())
    hit = []

    def walk(nodes):
        for x in nodes:
            if x.children is not None:
                walk(x.children)
            elif x.tag == b"XXXX" and x.data.startswith(b"craftedSharedTemplate\x00") and OLD in x.data:
                x.data = x.data.replace(OLD, NEW)
                hit.append(1)

    walk(root)
    assert len(hit) == 1, "crafted template not found in the draft schematic"
    out = os.path.join(STAGE, DRAFT)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    open(out, "wb").write(S.dump(root))

    t = ST.Table(open(GROUP_SRC, "rb").read())
    if not any(g == GROUP and i == SERVER_DRAFT for g, i in t.rows):
        last = max(k for k, (g, i) in enumerate(t.rows) if g == GROUP)
        t.rows.insert(last + 1, [GROUP, SERVER_DRAFT])
    out = os.path.join(STAGE, GROUP_TABLE)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    open(out, "wb").write(t.serialize())
    return [DRAFT, GROUP_TABLE]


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
        P.add_crc_entries([DRAFT])
        T.build_tre(T.collect_from_dir(tmp), dst)
        print("built", dst)
