#!/usr/bin/env python3
"""Builds the item pool for the Hydian Crossroads auctioneer (custom_scripts/screenplays/hydian_crossroads/auction.lua).

  hydian_auction_pool.py     write custom_scripts/screenplays/hydian_crossroads/auction_pool.lua

The pool is every item in the rarest boss-only loot groups (GROUPS below). Each entry keeps the loot item template, which
the auctioneer hands to createLoot when a winner collects, and the name players see in the lot list. Items with no
weapon or robe takes its name from the game's string tables, read from the TREs in the server's
load order. Edit GROUPS and rerun; do not hand-edit the generated file.
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import profession_calculator as P  # noqa: E402  (TRE file access in load order)

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SCRIPTS = os.path.join(ROOT, "MMOCoreORB/bin/scripts")
OUT = os.path.join(SCRIPTS, "custom_scripts/screenplays/hydian_crossroads/auction_pool.lua")

# (loot group, label shown with the lot). Each new lot picks a group at random first, so the 52 robes do not crowd out
# the 8 walker deeds.
GROUPS = [
    ("eliteWeaponsLegendary", "Legendary weapon"),
    ("eliteLightsabers", "Elite lightsaber schematic"),
    ("eliteWalkerDeeds", "Walker deed"),
    ("g_jedi_robes", "Jedi robe"),
    ("g_named_crystals", "Named crystal"),
    ("g_resource_crate_blackmarket", "Resource deed"),
]

# Left out of the pool: the ten standard Jedi and Dark Jedi rank robes (robe1-robe10) are not rare.
EXCLUDE = {"robe%d" % i for i in range(1, 11)}

# Names for items with no customObjectName and no string table entry (as the Loot Codex page names them).
NAME_OVERRIDES = {
    "robe11": "Exar Kun Cultist Robe (hood down)",
    "robe12": "Exar Kun Cultist Robe (hood up)",
    "loot_robe_revan": "Revan's Battle Robes",
    "loot_robe_starforge": "Star Forge Armored Robes",
    "loot_robe_atris": "Atris's Robes",
    "loot_robe_swtor": "Old Republic Battle Robes",
    "elite_mw_2h_sword_maul_legendary": "Legendary Two-Handed Maul",
    "elite_mw_baton_stun_legendary": "Legendary Stun Baton",
    "elite_mw_ep3_loot_pestilence_wod": "Pestilence (Dathomir)",
    "elite_mw_ep3_loot_ripper_wod": "Bloodshot Ripper (Dathomir)",
    "elite_mw_ep3_loot_sickle_wod": "Darstai'is Sickle (Dathomir)",
    "elite_mw_lance_nightsister_legendary": "Legendary Nightsister Lance",
    "elite_mw_mando_mytho_claw": "Mandalorian Mythosaur Claw",
    "elite_rw_heat_lava_cannon": "Lava Cannon",
    "elite_rw_rifle_tusken_berserker": "Tusken Berserker Rifle",
}

# String table for an item with no customObjectName, by the folder of its object template.
NAME_TABLES = {
    "object/tangible/wearables/robe/": "wearables_name",
    "object/weapon/": "weapon_name",
}


def find_file(pattern):
    for base in ("loot", "custom_scripts"):
        for dirpath, _, files in os.walk(os.path.join(SCRIPTS, base)):
            for f in files:
                if f.endswith(".lua"):
                    path = os.path.join(dirpath, f)
                    text = open(path, encoding="latin1").read()
                    if pattern in text:
                        return path, text
    return None, None


def group_items(group):
    _, text = find_file('addLootGroupTemplate("%s"' % group)
    if text is None:
        sys.exit("no loot group %s" % group)
    return re.findall(r'itemTemplate = "([^"]+)"', text)


def item_name(template, files, tables):
    if template in NAME_OVERRIDES:
        return NAME_OVERRIDES[template]
    _, text = find_file('addLootItemTemplate("%s"' % template)
    if text is None:
        return None
    # The game's own name from its string table wins: many customObjectNames are just the template name.
    obj = re.search(r'directObjectTemplate = "([^"]+)"', text)
    if obj:
        path = obj.group(1)
        for folder, table in NAME_TABLES.items():
            if path.startswith(folder):
                if table not in tables:
                    tables[table] = files.stf(table)
                key = os.path.basename(path)[:-4]
                if tables[table].get(key, "").strip():
                    return tables[table][key].strip()
    m = re.search(r'customObjectName = "([^"]*)"', text)
    if m and m.group(1).strip():
        name = m.group(1).strip()
        return name[0].upper() + name[1:]
    return template.replace("_", " ").capitalize()


def lua_str(text):
    return '"' + text.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n") + '"'


def number(value):
    value = float(value)
    return str(int(value)) if value == int(value) else ("%g" % value)


def thousands(value):
    return "{:,}".format(int(round(float(value))))


def object_template(path):
    """The server object template block (as text) registered for this client-facing template path, or None."""
    for base in ("object", "custom_scripts/object"):
        for dirpath, _, names in os.walk(os.path.join(SCRIPTS, base)):
            for f in names:
                if not f.endswith(".lua"):
                    continue
                text = open(os.path.join(dirpath, f), encoding="latin1").read()
                m = re.search(r'ObjectTemplates:addTemplate\((\w+),\s*"%s"\)' % re.escape(path), text)
                if m:
                    b = re.search(r"%s\s*=\s*\w+:new\s*\{(.*?)\n\}" % m.group(1), text, re.S)
                    return b.group(1) if b else None
    return None


def field(block, name):
    m = re.search(r"^\s*%s\s*=\s*([^,\n]+),?" % name, block, re.M)
    return m.group(1).strip().strip('"') if m else None


def crafting_values(text):
    out = {}
    for m in re.finditer(r'\{"(\w+)",\s*(-?[\d.]+),\s*(-?[\d.]+),\s*[-\d.]+(?:,\s*true)?\}', text):
        out[m.group(1)] = (float(m.group(2)), float(m.group(3)))
    return out


def span(lo, hi, fmt=number):
    lo, hi = sorted((lo, hi))
    return fmt(lo) if lo == hi else "%s to %s" % (fmt(lo), fmt(hi))


COSTS = (("health", "healthAttackCost", "attackhealthcost"), ("action", "actionAttackCost", "attackactioncost"),
         ("mind", "mindAttackCost", "attackmindcost"))
DAMAGE_TYPES = {"KINETIC": "Kinetic", "ENERGY": "Energy", "HEAT": "Heat", "COLD": "Cold", "ACID": "Acid", "ELECTRICITY": "Electricity",
                "BLAST": "Blast", "STUN": "Stun", "LIGHTSABER": "Lightsaber", "RESTRAINT": "Restraint"}
PIERCING = {"NONE": "None", "LIGHT": "Light", "MEDIUM": "Medium", "HEAVY": "Heavy"}


SCHEMATIC_NAMES = {
    "lightsaber_mandalorian": "Mandalorian lightsaber",
    "sword_lightsaber_one_handed_gen5": "one-handed Gen 5 lightsaber",
    "lightsaber_polearm_gen6": "polearm Gen 6 lightsaber",
    "lightsaber_two_hand_gen5": "two-handed Gen 5 lightsaber",
}


# The weapon class, from the folder of a ranged weapon's template or the speed skill of a melee weapon.
RANGED_FOLDERS = {"rifle": "Rifle", "pistol": "Pistol", "carbine": "Carbine", "heavy": "Heavy weapon"}
SPEED_KINDS = {
    "onehandmelee_speed": "One-handed melee weapon", "twohandmelee_speed": "Two-handed melee weapon", "polearm_speed": "Polearm",
    "unarmed_speed": "Unarmed weapon", "onehandlightsaber_speed": "One-handed lightsaber",
    "twohandlightsaber_speed": "Two-handed lightsaber", "polearmlightsaber_speed": "Polearm lightsaber",
}


# What the weapon actually is, from the name of the model the client draws for it (wp_mle_sword_junti_mace.apt is a mace).
MODEL_KINDS = (
    ("lightsaber", "Lightsaber"), ("baton_stun", "Stun baton"), ("baton", "Baton"), ("knuckler", "Vibro-knuckler"),
    ("mace", "Mace"), ("maul", "Maul"), ("axe", "Axe"), ("pike", "Pike"), ("lance", "Lance"), ("sword", "Sword"), ("knife", "Knife"), ("dagger", "Dagger"), ("hvy_", "Heavy weapon"), ("rifle", "Rifle"),
    ("pistol", "Pistol"), ("carbine", "Carbine"),
)


def model_kind(path):
    shared = path.replace(os.path.basename(path), "shared_" + os.path.basename(path))
    try:
        data = FILES.get(shared)
    except KeyError:
        return None
    model = re.search(rb"appearance/(wp_[\w/]+)\.\w+", data)
    if not model:
        return None
    name = model.group(1).decode()
    for key, label in MODEL_KINDS:
        if key in name:
            return label
    return None


def weapon_kind(path, block):
    folder = re.search(r"object/weapon/ranged/(\w+)/", path)
    if folder and folder.group(1) in RANGED_FOLDERS:
        group = RANGED_FOLDERS[folder.group(1)]
    else:
        speed = re.search(r'speedModifiers\s*=\s*\{\s*"(\w+)"', block)
        group = SPEED_KINDS.get(speed.group(1)) if speed else None
    return model_kind(path) or group, group


def item_details(template, name):
    """(description, stat lines) read from the item's loot template, its server object template and the game's string tables."""
    _, text = find_file('addLootItemTemplate("%s"' % template)
    obj = re.search(r'directObjectTemplate = "([^"]+)"', text)
    path = obj.group(1) if obj else ""
    cv = crafting_values(text)
    block = object_template(path) or ""
    stats = []

    if "namedcrystal" in cv:
        stats.append("A named Force crystal with fixed bonuses for a lightsaber")
        for key, label in (("mindamage", "Min damage bonus"), ("maxdamage", "Max damage bonus"), ("attackspeed", "Attack speed change"),
                           ("woundchance", "Wound chance bonus"), ("hitpoints", "Crystal hit points")):
            if key in cv:
                stats.append("%s: %s" % (label, span(cv[key][0], cv[key][1])))
        for label, key in (("Force cost", "forcecost"), ("Health cost", "attackhealthcost"), ("Action cost", "attackactioncost"), ("Mind cost", "attackmindcost")):
            if key in cv and cv[key] != (0.0, 0.0):
                stats.append("%s change: %s" % (label, span(cv[key][0], cv[key][1])))
    elif "minDamage" in block or "mindamage" in cv:
        kind, group = weapon_kind(path, block)
        if kind:
            stats.append("Weapon type: %s" % kind)
        if group and group != kind:
            stats.append("Fighting style: %s" % group)
        if "mindamage" in cv:
            stats.append("Damage: %s min, %s max" % (span(cv["mindamage"][0], cv["mindamage"][1]), span(cv["maxdamage"][0], cv["maxdamage"][1])))
        else:
            stats.append("Damage: %s to %s" % (field(block, "minDamage"), field(block, "maxDamage")))

        speed = cv["attackspeed"] if "attackspeed" in cv else ((float(field(block, "attackSpeed")),) * 2 if field(block, "attackSpeed") else None)
        if speed:
            stats.append("Attack speed: %s" % span(speed[0], speed[1]))

        dtype = field(block, "damageType")
        if dtype:
            stats.append("Damage type: %s, armor piercing %s" % (DAMAGE_TYPES.get(dtype, dtype.title()), PIERCING.get(field(block, "armorPiercing"), "None")))

        wounds = cv["woundchance"] if "woundchance" in cv else ((float(field(block, "woundsRatio")),) * 2 if field(block, "woundsRatio") else None)
        if wounds:
            stats.append("Wound chance: %s%%" % span(wounds[0], wounds[1]))

        if field(block, "maxRange"):
            stats.append("Range: ideal %sm, maximum %sm" % (field(block, "idealRange"), field(block, "maxRange")))

        costs = []
        for label, tag, cvname in COSTS:
            v = cv[cvname] if cvname in cv else ((float(field(block, tag)),) * 2 if field(block, tag) else None)
            if v and v != (0.0, 0.0):
                costs.append("%s %s" % (label, span(v[0], v[1])))
        if costs:
            stats.append("Attack cost: " + ", ".join(costs))

        force = cv["forcecost"] if "forcecost" in cv else ((float(field(block, "forceCost")),) * 2 if field(block, "forceCost") else None)
        if force and force != (0.0, 0.0):
            stats.append("Force cost: %s" % span(force[0], force[1]))
    elif "targetDraftSchematic" in block:
        target = field(block, "targetDraftSchematic") or ""
        stats.append("Teaches crafting of: %s" % SCHEMATIC_NAMES.get(os.path.basename(target)[:-4], os.path.basename(target)[:-4].replace("_", " ")))
        stats.append("Uses: %s" % (field(block, "targetUseCount") or "1"))
    elif "generatedObjectTemplate" in block:
        lo = re.search(r"experimentalMin\s*=\s*\{([^}]*)\}", block)
        hi = re.search(r"experimentalMax\s*=\s*\{([^}]*)\}", block)
        nums_lo, nums_hi = re.findall(r"\d+", lo.group(1) if lo else ""), re.findall(r"\d+", hi.group(1) if hi else "")
        if nums_lo and nums_hi and int(nums_hi[-1]) > 0:
            stats.append("Hit points: %s to %s" % (thousands(nums_lo[-1]), thousands(nums_hi[-1])))
        stats.append("A rideable war walker (summoned from a vehicle control device)")
    if "noTrade = 1" in block.replace("\t", " "):
        stats.append("Not tradeable")
    m = re.search(r"veteran_reward/resource_(\d+)\.iff", path)
    if m:
        stats = ["Use it to pick any resource currently spawned: you get %s units of it" % thousands(m.group(1))]
    elif not stats or stats == ["Not tradeable"]:
        stats.insert(0, "No fixed combat stats")

    desc = ""
    if path:
        key = os.path.basename(path)[:-4].replace("shared_", "")
        for table in ("weapon_detail", "wearables_detail", "deed_detail", "item_d"):
            try:
                if table not in DETAIL_CACHE:
                    DETAIL_CACHE[table] = FILES.stf(table)
            except Exception:
                DETAIL_CACHE[table] = {}
            d = DETAIL_CACHE[table].get(key, "").strip()
            if d:
                desc = d
                break
    return desc, stats


DETAIL_CACHE = {}
FILES = None


def main():
    global FILES
    files = P.Files(P.tre_order(None))
    FILES = files
    tables = {}
    lines = ["-- Generated by tools/hydian_auction_pool.py: the auctioneer's item pool, by loot group.", "",
             "HydianAuctionPool = {"]
    total = 0
    for group, label in GROUPS:
        lines.append('\t{ label = "%s", items = {' % label)
        for template in group_items(group):
            if template in EXCLUDE:
                continue
            name = item_name(template, files, tables)
            if name is None:
                continue
            desc, stats = item_details(template, name)
            lines.append('\t\t{ "%s", "%s", desc = %s, stats = { %s } },' % (template, name.replace('"', "'"), lua_str(desc),
                                                                              ", ".join(lua_str(x) for x in stats)))
            total += 1
        lines.append("\t} },")
    lines.append("}")
    open(OUT, "w").write("\n".join(lines) + "\n")
    print("wrote %d items in %d groups to %s" % (total, len(GROUPS), OUT))


if __name__ == "__main__":
    main()
