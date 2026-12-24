#!/usr/bin/env python3
"""Client template and strings for Frostfang's Horn (Life Day festival item).

The horn uses the model of the Kashyyyk bantha horn (a tusk). Its client template is a copy of the stock bantha horn template
with the name and description pointed at our own strings (frostfang_n / frostfang_d), so the examine window shows the name and
a description of what the horn does. Written into TRE_src/holocron3/ together with the client's object template CRC table
entry (the client only creates objects whose template is listed there). Overlay these files into the holocron3 archives
(see tools/overlay_holocron3.py) or rebuild holocron3.tre.
"""
import glob
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import tre_tool as T
import saber_schematics as S
import build_client_tre as B
import frostfang_pup_templates as P

STAGE = P.STAGE
NEW = "object/tangible/item/loot_crates/shared_life_day_horn.iff"
STOCK = "object/tangible/loot/creature_loot/kashyyyk_loot/shared_kashyyyk_bantha_horn_01.iff"
NAME = "Frostfang's Horn"
DESC = ("A carved Frostfangs horn with white wampa fur. "
        "Hold it outside during the Life Day festival and choose Sound the Horn: Frostfang answers the call and fights "
        "beside you for 60 seconds, and Frostfang's Blessing strengthens you for 15 minutes (+1000 to health, strength, "
        "constitution, action, quickness, stamina, mind, focus and willpower). The strength stacks with Doctor buffs and "
        "shows in your modifiers window. The horn then needs 30 minutes to cool before it can be sounded again; its "
        "examine window shows how long is left. It will not sound indoors or after the festival has ended, and it must be "
        "in your inventory to use.")
BUFF = "life_day_horn_buff"  # the server buff name; the client finds its icon and text by this name in modifiers.iff
BUFF_NAME = "Frostfang's Blessing"
BUFF_DESC = ("+1000 to health, strength, constitution, action, quickness, stamina, mind, focus and willpower. "
             "Stacks with Doctor buffs.")
MODIFIERS = "datatables/modifiers/modifiers.iff"


def find_latest(name):
    # the highest priority copy: the client lets later patch archives win
    for t in sorted(glob.glob(os.path.join(P.CLIENT, "*.tre")), reverse=True):
        recs = {r.name: r for r in T.open_tre(t)}
        if name in recs:
            T.extract(t, recs[name], "/tmp/_fh.bin")
            return open("/tmp/_fh.bin", "rb").read()
    raise KeyError(name)


def make_template():
    root = S.parse(find_latest(STOCK))
    hit = []

    def edit(n):
        if n.tag == b"XXXX" and n.data.startswith(b"objectName\x00"):
            n.data = b"objectName\x00\x01\x01frostfang_n\x00\x01frostfang_horn\x00"
            hit.append(1)
        elif n.tag == b"XXXX" and n.data.startswith(b"detailedDescription\x00"):
            n.data = b"detailedDescription\x00\x01\x01frostfang_d\x00\x01frostfang_horn\x00"
            hit.append(1)

    P.walk(root, edit)
    assert len(hit) == 2, "name/description not found in " + STOCK
    out = os.path.join(STAGE, NEW)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    open(out, "wb").write(S.dump(root))
    print("wrote", NEW)


def make_stf():
    for f, entries in (("frostfang_n", [("wampa", "Wampa"), ("frostfang_horn", NAME), ("horn_buff", BUFF_NAME), ("horn_cooldown", "Cooldown"), ("account_bound", "Binding")]),
                       ("frostfang_d", [("frostfang_horn", DESC), ("horn_buff", BUFF_DESC)])):
        ents = {i + 1: [0xFFFFFFFF, text] for i, (key, text) in enumerate(entries)}
        names = {i + 1: key for i, (key, text) in enumerate(entries)}
        order = list(ents)
        path = os.path.join(STAGE, "string", "en", f + ".stf")
        open(path, "wb").write(B.stf_build(1, len(order) + 1, ents, names, order, order))
        print("wrote", path)


def make_modifiers():
    """modifiers.iff is the client's table of what the modifiers (effects) window shows for each buff, by buff name: name
    and description strings and the icon style. Add a row for the horn buff to the highest priority copy."""
    data = find_latest(MODIFIERS)
    root = S.parse(data)
    rows = []

    def find_rows(n):
        if n.tag == b"ROWS":
            rows.append(n)

    P.walk(root, find_rows)
    assert len(rows) == 1
    n = rows[0]
    count = int.from_bytes(n.data[:4], "little")
    assert (BUFF + "\0").encode() not in n.data, "row already there"
    n.data = (count + 1).to_bytes(4, "little") + n.data[4:] + "\0".join(
        [BUFF, "@frostfang_n:horn_buff", "@frostfang_d:horn_buff", "/Styles.Icon.buffs.healthBuff"]).encode() + b"\0"
    out = os.path.join(STAGE, MODIFIERS)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    open(out, "wb").write(S.dump(root))
    print("wrote", MODIFIERS, count + 1, "rows")


if __name__ == "__main__":
    make_modifiers()
    make_template()
    make_stf()
    # the staged CRC table already holds the pup entries; add the horn to it
    P.CRC_SRC = os.path.join(STAGE, "misc", "object_template_crc_string_table.iff")
    P.add_crc_entries([NEW])
