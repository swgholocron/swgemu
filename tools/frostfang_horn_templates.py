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
    # our own archives win (holocron2, then holocron; holocron3 is the archive these files go into), then the stock patch
    # archives, the highest named (newest patch) first
    first = [os.path.join(P.CLIENT, n) for n in ("holocron2.tre", "holocron.tre")]
    rest = sorted((p for p in glob.glob(os.path.join(P.CLIENT, "*.tre"))
                   if os.path.basename(p) not in ("holocron.tre", "holocron2.tre", "holocron3.tre")), reverse=True)
    for t in first + rest:
        if not os.path.exists(t):
            continue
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


def stf_parse_safe(path):
    """stf_parse, but with the next free id past the highest id in use: some stock files list a next id below their highest
    one, and new keys given those ids replace existing strings (the server then fails to load the file)."""
    ver, nxt, ents, names, order, ent_order = B.stf_parse(path)
    return ver, max(nxt, max(ents) + 1), ents, names, order, ent_order


def make_stf():
    for f, entries in (("frostfang_n", [("wampa", "Wampa"), ("frostfang_horn", NAME), ("horn_buff", BUFF_NAME), ("horn_cooldown", "Cooldown"), ("account_bound", "Binding")]),
                       ("frostfang_d", [("frostfang_horn", DESC), ("horn_buff", BUFF_DESC)])):
        ents = {i + 1: [0xFFFFFFFF, text] for i, (key, text) in enumerate(entries)}
        names = {i + 1: key for i, (key, text) in enumerate(entries)}
        order = list(ents)
        path = os.path.join(STAGE, "string", "en", f + ".stf")
        open(path, "wb").write(B.stf_build(1, len(order) + 1, ents, names, order, order))
        print("wrote", path)


BARC = "object/mobile/vehicle/shared_light_bending_barc.iff"


def make_barc():
    # the stock Light Bending BARC mobile points at a skeletal appearance (.sat) that has no model of its own, so the vehicle is
    # invisible once called; the visible model is the .apt, which the zam speeders use the same way
    root = P.S.parse(find_latest(BARC))
    hit = []

    def edit(n):
        if n.tag == b"XXXX" and n.data.startswith(b"appearanceFilename\x00"):
            n.data = b"appearanceFilename\x00\x01appearance/light_bending_barc_speeder.apt\x00"
            hit.append(1)

    P.walk(root, edit)
    assert hit
    out = os.path.join(STAGE, BARC)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    open(out, "wb").write(P.S.dump(root))
    print("wrote", BARC)


ATAT_SKT = "appearance/skeleton/at_at.skt"


def make_atat_skeleton():
    # the AT-AT skeleton has no "player" joint, so a rider is drawn at the foot of the walker, standing in the open. Add one
    # (last in the list, so no mesh binding changes) inside the body: the rider is then hidden by the hull.
    d = find_latest(ATAT_SKT)
    import struct

    def parts(buf, pos, end):
        out = []
        while pos < end:
            tag = buf[pos:pos + 4]
            sz = struct.unpack(">I", buf[pos + 4:pos + 8])[0]
            if tag == b"FORM":
                out.append((b"FORM", buf[pos + 8:pos + 12], parts(buf, pos + 12, pos + 8 + sz)))
            else:
                out.append((tag, None, bytearray(buf[pos + 8:pos + 8 + sz])))
            pos += 8 + sz
        return out

    def dump(items):
        o = b""
        for tag, sub, body in items:
            if tag == b"FORM":
                inner = sub + dump(body)
                o += b"FORM" + struct.pack(">I", len(inner)) + inner
            else:
                o += tag + struct.pack(">I", len(body)) + bytes(body)
        return o

    root = parts(d, 0, len(d))
    skel = root[0][2][0][2]  # FORM SKTM > FORM 0002 > chunks
    ch = {tag: body for tag, _, body in skel}
    n = struct.unpack("<i", ch[b"INFO"])[0]
    ch[b"INFO"][:] = struct.pack("<i", n + 1)
    ch[b"NAME"].extend(b"player\x00")
    ch[b"PRNT"].extend(struct.pack("<i", 0))
    ident = struct.pack("<4f", 1, 0, 0, 0)
    ch[b"RPRE"].extend(ident)
    ch[b"RPST"].extend(ident)
    ch[b"BPTR"].extend(struct.pack("<3f", 0.0, 2.0, 0.0))
    ch[b"BPRO"].extend(ident)
    ch[b"JROR"].extend(struct.pack("<i", 0))
    out = os.path.join(STAGE, ATAT_SKT)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    open(out, "wb").write(dump(root))
    print("wrote", ATAT_SKT, "joints", n, "->", n + 1)


MISSING_JSON = os.path.join(os.path.dirname(os.path.abspath(__file__)), "missing_strings.json")


def missing_files():
    import json
    return ["string/en/%s.stf" % f for f in sorted(json.load(open(MISSING_JSON)))] if os.path.exists(MISSING_JSON) else []


def pretty(key):
    import re
    k = re.sub(r"(_deed_name)$", "_deed", key)
    k = re.sub(r"(_name|_n|_d)$", "", k)
    words = [w.upper() if w in ("at", "atat", "atst", "atpt", "atxt", "xj6", "tcg", "hk", "dlt20", "pvp", "gmf", "npe", "ric")
             else w.capitalize() for w in k.split("_") if w]
    return " ".join(words) or key


# lightsaber names (weapon and schematic) that the client has no string for
SABER_LABELS = {"sword_lightsaber_polearm_6gen": "Double-Bladed Sixth Generation Lightsaber",
                "sword_lightsaber_gen5_exar_kun": "Exar Kun's Lightsaber",
                "sword_lightsaber_polearm_gen5_exar_kun": "Exar Kun's Double-Bladed Lightsaber",
                "lightsaber_onehanded_gen5_exar_kun": "Exar Kun's Lightsaber",
                "lightsaber_polearm_gen5_exar_kun": "Exar Kun's Double-Bladed Lightsaber"}


def make_missing_strings():
    # every key the custom templates refer to that the client has no string for (see audit_client_strings.py): a readable name
    # made from the key, "A <name>." for descriptions; the names in MON_LABELS are written by hand
    import json
    for f, keys in json.load(open(MISSING_JSON)).items():
        path = "string/en/%s.stf" % f
        ver, nxt, ents, names, order, ent_order = stf_parse_safe(find_latest(path))
        have = set(names.values())
        detail = f.endswith("_detail") or f.endswith("_d") or f in ("deed_detail",)
        for key in keys:
            if key in have:
                continue
            text = pretty(key) if detail else (MON_LABELS.get(key) or SABER_LABELS.get(key) or pretty(key))
            if detail:
                base = MON_LABELS.get(key) or SABER_LABELS.get(key) or text.lower()
                text = ("An " if base[:1].lower() in "aeiou" else "A ") + base + "."
            ents[nxt] = [0xFFFFFFFF, text]
            names[nxt] = key
            order.append(nxt)
            ent_order.append(nxt)
            nxt += 1
        out = os.path.join(STAGE, path)
        os.makedirs(os.path.dirname(out), exist_ok=True)
        open(out, "wb").write(B.stf_build(ver, nxt, ents, names, order, ent_order))
        print("wrote", path, len(keys), "keys")


MON_NAME = "string/en/monster_name.stf"
# vehicle names the client has templates for but no name string (they show as "monster_name:[atat]")
MON_LABELS = {"lightsaber_resist": "Lightsaber Resistance", "atat": "AT-AT Walker", "atpt": "AT-PT Walker", "atst": "AT-ST Walker", "atxt": "AT-XT Walker",
              "temp_walker1_n": "AT-RT Walker", "swoopracer_black": "Black Swoop Racer", "swoopracer_blue": "Blue Swoop Racer",
              "swoopracer_gold": "Gold Swoop Racer", "swoopracer_green": "Green Swoop Racer",
              "swoopracer_purple": "Purple Swoop Racer", "swoopracer_red": "Red Swoop Racer",
              "swoopracer_silver": "Silver Swoop Racer"}


def make_monster_names():
    ver, nxt, ents, names, order, ent_order = stf_parse_safe(find_latest(MON_NAME))
    have = set(names.values())
    for key, text in MON_LABELS.items():
        if key in have:
            continue
        ents[nxt] = [0xFFFFFFFF, text]
        names[nxt] = key
        order.append(nxt)
        ent_order.append(nxt)
        nxt += 1
    out = os.path.join(STAGE, MON_NAME)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    open(out, "wb").write(B.stf_build(ver, nxt, ents, names, order, ent_order))
    print("wrote", MON_NAME)


OBJ_ATTR = "string/en/obj_attr_n.stf"
# attribute names the server sends as plain text (attunement, elite genome...): the client looks a plain name up in obj_attr_n
# under its lower case spelling and shows "obj_attr_n:[name]" when it is not there
ATTR_LABELS = {"attunement": "Attunement", "attune edge": "Attune Edge", "attune flow": "Attune Flow",
               "attune resolve": "Attune Resolve", "elite genome": "Elite Genome", "elite accuracy": "Elite Accuracy",
               "lineage": "Lineage", "holocron-forged": "Holocron-Forged"}


def make_obj_attr():
    ver, nxt, ents, names, order, ent_order = stf_parse_safe(find_latest(OBJ_ATTR))
    have = {v.lower() for v in names.values()}
    for key, text in ATTR_LABELS.items():
        if key in have:
            continue
        ents[nxt] = [0xFFFFFFFF, text]
        names[nxt] = key
        order.append(nxt)
        ent_order.append(nxt)
        nxt += 1
    out = os.path.join(STAGE, OBJ_ATTR)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    open(out, "wb").write(B.stf_build(ver, nxt, ents, names, order, ent_order))
    print("wrote", OBJ_ATTR, len(ents), "entries")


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


JEDI_SPAM = "string/en/jedi_spam.stf"


def make_resist_bleeding_text():
    """The Bloodfin-built holocron.tre relabels the Force Resist Bleeding buff "Fatigue: you are recovering from your last act
    of healing". Here that buff is only the 1 hour self-buff of /forceResistBleeding, so write the stock text back."""
    ver, nxt, ents, names, order, ent_order = stf_parse_safe(find_latest(JEDI_SPAM))
    text = {"force_resist_bleeding_n": "Force Resist Bleeding",
            "force_resist_bleeding_d": "Your body's natural protections against bleeding are bolstered by the Force.",
            "saber_color_13": "White"}
    for i, key in names.items():
        if key in text:
            ents[i][1] = text.pop(key)
    assert not text, "buff text keys not found"
    out = os.path.join(STAGE, JEDI_SPAM)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    open(out, "wb").write(B.stf_build(ver, nxt, ents, names, order, ent_order))
    print("wrote", JEDI_SPAM)


CORUSCANT_MAP = "texture/ui_map_coruscant.dds"
CORUSCANT_MAP_SRC = "texture/ui_map_imperial_center.dds"


def make_coruscant_map():
    """The client has no planet map image for Coruscant (the travel window tiles a fallback picture). The client does ship a
    Coruscant city map under the name imperial_center; use it under the planet's own name."""
    out = os.path.join(STAGE, CORUSCANT_MAP)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    open(out, "wb").write(find_latest(CORUSCANT_MAP_SRC))
    print("wrote", CORUSCANT_MAP)


WHITE_PALETTE = "palette/wp_lightsaber.pal"
WHITE_SRC = "mtg_patch_019.tre"


def make_white_blade():
    """Blade color 13 (no crystal used it) becomes white, for Ahsoka's Dedication. The palette is the one of mtg_patch_019.tre, the
    newest stock patch that holds it (48 entries); only entry 13 changes."""
    src = os.path.join(P.CLIENT, WHITE_SRC)
    rec = [r for r in T.open_tre(src) if r.name == WHITE_PALETTE][0]
    T.extract(src, rec, "/tmp/_pal.bin")
    d = bytearray(open("/tmp/_pal.bin", "rb").read())
    d[24 + 4 * 13:24 + 4 * 13 + 3] = b"\xff\xff\xff"
    out = os.path.join(STAGE, WHITE_PALETTE)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    open(out, "wb").write(bytes(d))
    print("wrote", WHITE_PALETTE)


EXAR_POLE = "object/weapon/melee/polearm/crafted_saber/shared_sword_lightsaber_polearm_gen5_exar_kun.iff"


def make_exar_polearm():
    # the Exar Kun double-bladed saber points at its own blade appearance, but the blade and hilt textures it needs
    # (lightsaberblade_*_exar.dds, wp_mle_sword_lightsaber_exar*.dds) are in no client archive: the hilt shows as a pale rod and the
    # blades as flat white bars. Use the Gen 4 polearm model (the Bloodfin lance blade rendered as flat white bars).
    root = P.S.parse(find_latest(EXAR_POLE))
    hit = []

    def edit(n):
        if n.tag == b"XXXX" and n.data.startswith(b"appearanceFilename\x00"):
            n.data = b"appearanceFilename\x00\x01appearance/wp_mle_lance_lightsaber_blade_s01.lsb\x00"
            hit.append(1)

    P.walk(root, edit)
    assert hit
    out = os.path.join(STAGE, EXAR_POLE)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    open(out, "wb").write(P.S.dump(root))
    print("wrote", EXAR_POLE)


# Gen 5 and Gen 6 sabers whose client template points at a blade model other than the Gen 4 one: the blade drew flat white and
# ignored the color crystal. Each gets the Gen 4 blade of its hilt type (polearm s01, one-handed anakin).
GEN4_BLADES = {
    "object/weapon/melee/polearm/crafted_saber/shared_sword_lightsaber_polearm_gen6.iff":
        b"appearance/wp_mle_lance_lightsaber_blade_s01.lsb",
    "object/weapon/melee/shared_sword_lightsaber_adeen.iff": b"appearance/wp_mle_sword_lightsaber_blade_anakin.lsb",
    "object/weapon/melee/shared_sword_lightsaber_umakk.iff": b"appearance/wp_mle_sword_lightsaber_blade_anakin.lsb",
    "object/weapon/melee/sword/crafted_saber/shared_sword_lightsaber_onehanded_gen5_exar_kun.iff":
        b"appearance/wp_mle_sword_lightsaber_blade_anakin.lsb",
    "object/weapon/melee/sword/crafted_saber/shared_sword_lightsaber_one_handed_pvp_bf.iff":
        b"appearance/wp_mle_sword_lightsaber_blade_anakin.lsb",
}


def make_gen4_blades():
    for name, blade in GEN4_BLADES.items():
        root = P.S.parse(find_latest(name))
        hit = []

        def edit(n):
            if n.tag == b"XXXX" and n.data.startswith(b"appearanceFilename\x00"):
                n.data = b"appearanceFilename\x00\x01" + blade + b"\x00"
                hit.append(1)

        P.walk(root, edit)
        assert hit, name
        out = os.path.join(STAGE, name)
        os.makedirs(os.path.dirname(out), exist_ok=True)
        open(out, "wb").write(P.S.dump(root))
        print("wrote", name, "->", blade.decode())

JETPACK_HOVER = ["object/mobile/vehicle/shared_tcg_merr_sonn_jt12_jetpack.iff", "object/mobile/vehicle/shared_tcg_hk47_jetpack.iff"]


def make_jetpack_hover():
    # The elite jetpacks' client templates name an empty customization variable mapping, which hides the one the stock jetpack
    # inherits from its base template. Without it the client ignores the hover height the server sets, and the rider stays in
    # the ground. Marking the mapping as not overridden lets them inherit it, like the stock jetpack.
    for name in JETPACK_HOVER:
        root = P.S.parse(find_latest(name))
        dropped = []

        def clean(nodes):
            for n in nodes:
                if n.children:
                    for c in n.children:
                        if c.tag == b"XXXX" and c.data.startswith(b"customizationVariableMapping\x00"):
                            c.data = b"customizationVariableMapping\x00\x00"   # not overridden: inherit from the base template
                            dropped.append(1)
                    clean(n.children)

        clean(root)
        assert dropped, name
        out = os.path.join(STAGE, name)
        os.makedirs(os.path.dirname(out), exist_ok=True)
        open(out, "wb").write(P.S.dump(root))
        print("wrote", name)


STATION_HOPPER = "object/tangible/hopper/shared_crafting_station_ingredient_hopper_1.iff"
STATION_HOPPER_LIMIT = 1000


def make_station_hopper():
    # A crafting station's ingredient hopper held 100 items; it holds 1000 now (the house item limit still applies). The
    # capacity is the template's containerVolumeLimit, a 4 byte integer; the client and the server both read it from here.
    data = find_latest(STATION_HOPPER)
    key = b"containerVolumeLimit\x00\x01\x20"
    i = data.find(key)
    assert i >= 0 and data[i + len(key):i + len(key) + 4] == (100).to_bytes(4, "little")
    out = os.path.join(STAGE, STATION_HOPPER)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    open(out, "wb").write(data[:i + len(key)] + STATION_HOPPER_LIMIT.to_bytes(4, "little") + data[i + len(key) + 4:])
    print("wrote", STATION_HOPPER, "capacity", STATION_HOPPER_LIMIT)


# Gen 5 sabers hold 6 crystals and Gen 6 sabers 7 (the stock lightsaber_inventory_4 holds 5). The client takes the capacity from the
# container's own client template, so each size needs a client template of its own (copies of _4 with the limit changed).
INV_SRC = "object/tangible/inventory/shared_lightsaber_inventory_4.iff"
INVENTORIES = {"object/tangible/inventory/shared_lightsaber_inventory_5.iff": 6,
               "object/tangible/inventory/shared_lightsaber_inventory_6.iff": 7}


def make_saber_inventories():
    data = find_latest(INV_SRC)
    key = b"containerVolumeLimit\x00\x01\x20"
    i = data.find(key)
    assert i >= 0 and data[i + len(key)] == 5
    for name, limit in INVENTORIES.items():
        out = os.path.join(STAGE, name)
        os.makedirs(os.path.dirname(out), exist_ok=True)
        open(out, "wb").write(data[:i + len(key)] + bytes([limit]) + data[i + len(key) + 1:])
        print("wrote", name, "capacity", limit)


def vehicle_files():
    """The vehicle client templates make_vehicle_speeds staged (relative to STAGE)."""
    d = os.path.join(STAGE, "object", "mobile", "vehicle")
    return ["object/mobile/vehicle/" + f for f in sorted(os.listdir(d)) if f.startswith("shared_") and f.endswith(".iff")] if os.path.isdir(d) else []


ORIGINAL_VEHICLES = ["speederbike", "speederbike_flash", "speederbike_swoop", "landspeeder_av21", "landspeeder_x31",
                     "landspeeder_x34", "landspeeder_xp38", "jetpack"]


def make_vehicle_speeds():
    """The client moves a rider at the speed in the vehicle's own client template, not the one the server sends. The stock
    vehicles are patched in holocron.tre (tools/vehicle_template_speeds.py); every other vehicle template (the looted
    ones) gets at least CUSTOM_VEHICLE_RUN_SPEED here, 25% above the stock ones (keep in step with MovementSpeedScale.h),
    and at least the stock run acceleration."""
    import re
    import vehicle_template_speeds as V
    orig_speed = (76.0 * 0.5 + 76.0) * 0.5
    run_speed = orig_speed * 1.25
    run_accel = 8.0
    names = set()
    for t in glob.glob(os.path.join(P.CLIENT, "*.tre")):
        if os.path.basename(t) == "holocron3.tre":
            continue
        for r in T.open_tre(t):
            if re.fullmatch(r"object/mobile/vehicle/shared_[a-z0-9_]+\.iff", r.name):
                names.add(r.name)
    done = 0
    for name in sorted(names):
        if name[len("object/mobile/vehicle/shared_"):-4] in ORIGINAL_VEHICLES:
            continue
        staged = os.path.join(STAGE, name)
        data = open(staged, "rb").read() if os.path.exists(staged) else find_latest(name)
        try:
            old_speed = V.patch_param(data, "speed", 0)[1]
            new_speed = max(old_speed, run_speed)
            data = V.patch_param(data, "speed", new_speed)[0]
            old_accel = V.patch_param(data, "acceleration", 0)[1]
            data = V.patch_param(data, "acceleration", max(old_accel, run_accel))[0]
        except ValueError:
            continue
        out = os.path.join(STAGE, name)
        os.makedirs(os.path.dirname(out), exist_ok=True)
        open(out, "wb").write(data)
        done += 1
        print("%-60s speed %.1f -> %.1f  accel %.1f -> %.1f" % (name, old_speed, new_speed, old_accel, max(old_accel, run_accel)))
    print("vehicle templates patched:", done)


if __name__ == "__main__":
    make_obj_attr()
    make_barc()
    make_exar_polearm()
    make_gen4_blades()
    make_jetpack_hover()
    make_station_hopper()
    make_white_blade()
    make_coruscant_map()
    make_saber_inventories()
    make_vehicle_speeds()
    make_resist_bleeding_text()
    make_monster_names()
    make_missing_strings()
    make_atat_skeleton()
    make_modifiers()
    make_template()
    make_stf()
    # the staged CRC table already holds the pup entries; add the horn to it
    P.CRC_SRC = os.path.join(STAGE, "misc", "object_template_crc_string_table.iff")
    P.add_crc_entries([NEW, *INVENTORIES])
