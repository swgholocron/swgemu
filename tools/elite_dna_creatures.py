#!/usr/bin/env python3
"""Builds the elite DNA creatures: 13 rare, tough versions of Bio-Engineer pet species whose DNA carries the elite genome.

  elite_dna_creatures.py     write custom_scripts/mobile/elite_dna/*.lua (one creature template each, built from the
                             stock species template) and custom_scripts/mobile/elite_dna/serverobjects.lua

Templates are named elite_dna_<key>; the server treats any creature template with that prefix as an elite DNA source
(DnaManager) and lets it wander 200 m (AiAgent::generatePatrol). Spawns and respawns are in
custom_scripts/screenplays/elite_dna_spawns.lua. Edit the table below, not the generated files.
"""
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SCRIPTS = os.path.join(ROOT, "MMOCoreORB/bin/scripts")
OUT = os.path.join(SCRIPTS, "custom_scripts/mobile/elite_dna")

# Resists: kinetic, energy, blast, heat, cold, electricity, acid, stun, lightsaber. 100 + value marks special protection.
# (key, displayed name, base template file, level, HAM min, HAM max, damage min, damage max, hit, resists, specials)
CREATURES = [
    ("rancor", "Primeval Rancor", "mobile/dathomir/rancor.lua", 300, 600000, 750000, 3000, 4500, 0.90,
     [170, 45, 170, 40, 40, 40, 40, 60, -1], ["creatureareaknockdown", "intimidationattack"]),
    ("kimogila", "Venomshade Kimogila", "mobile/lok/kimogila.lua", 280, 500000, 650000, 2800, 4200, 0.88,
     [55, 55, 55, 50, 50, 50, 180, 50, -1], ["strongpoison", "creatureareapoison"]),
    ("graul", "Bloodmaw Graul", "mobile/dantooine/graul.lua", 280, 500000, 650000, 2800, 4200, 0.88,
     [165, 50, 60, 45, 45, 45, 45, 50, -1], ["creatureareacombo", "creatureareableeding"]),
    ("sharnaff", "Spinesplitter Sharnaff", "mobile/corellia/sharnaff.lua", 280, 500000, 650000, 2800, 4200, 0.86,
     [170, 45, 165, 45, 45, 45, 45, 50, -1], ["creatureareaattack", "knockdownattack"]),
    ("torton", "Frostback Torton", "mobile/event/event_torton.lua", 270, 550000, 700000, 2400, 3600, 0.86,
     [60, 40, 60, 30, 180, 40, 40, 170, -1], ["stunattack", "posturedownattack"]),
    ("dewback", "Duneshrike Dewback Alpha", "mobile/tatooine/dewback.lua", 270, 550000, 700000, 2400, 3600, 0.86,
     [60, 40, 55, 175, 35, 40, 40, 50, -1], ["creatureareaknockdown", "creatureareableeding"]),
    ("bocatt", "Ghostfang Bocatt", "mobile/tatooine/bocatt.lua", 260, 400000, 500000, 2600, 4000, 0.95,
     [50, 50, 40, 170, 30, 40, 40, 40, -1], ["blindattack", "dizzyattack"]),
    ("narglatch", "Shadowstalker Narglatch", "mobile/naboo/narglatch.lua", 260, 400000, 500000, 2600, 4000, 0.92,
     [50, 165, 40, 40, 50, 40, 40, 40, -1], ["dizzyattack", "creatureareaattack"]),
    ("woolamander", "Elder Woolamander Seer", "mobile/yavin4/woolamander.lua", 260, 400000, 500000, 2600, 4000, 0.90,
     [45, 55, 45, 45, 45, 45, 45, 175, -1], ["intimidationattack", "dizzyattack"]),
    ("kliknik", "Plaguebearer Kliknik Matriarch", "mobile/yavin4/kliknik_dark_queen.lua", 250, 350000, 450000, 2200, 3400,
     0.88, [45, 45, 45, 45, 45, 45, 175, 45, -1], ["strongdisease", "creatureareadisease"]),
    ("vesp", "Stormwing Vesp", "mobile/lok/vesp.lua", 250, 350000, 450000, 2200, 3400, 0.95,
     [40, 40, 40, 40, 40, 175, 40, 40, -1], ["mediumpoison", "blindattack"]),
    ("kusak", "Ironjaw Kusak", "mobile/lok/kusak.lua", 250, 350000, 450000, 2200, 3400, 0.88,
     [160, 40, 50, 40, 40, 40, 40, 50, -1], ["posturedownattack", "knockdownattack"]),
    ("bolle_bol", "Thunderhoof Bolle Bol", "mobile/endor/bolle_bol_male.lua", 250, 350000, 450000, 2200, 3400, 0.85,
     [55, 45, 170, 40, 40, 40, 40, 55, -1], ["knockdownattack", "stunattack"]),
]


def field(base, name):
    m = re.search(r"^\t%s = (.*?),?\n" % re.escape(name), base, re.M)
    return m.group(1).rstrip(",") if m else None


def block(base, name):
    """A multi-line table field such as lootGroups = { ... }."""
    m = re.search(r"^\t%s = \{" % re.escape(name), base, re.M)

    if not m:
        return None

    depth, i = 0, m.end() - 1

    for j in range(i, len(base)):
        if base[j] == "{":
            depth += 1
        elif base[j] == "}":
            depth -= 1
            if depth == 0:
                return base[i:j + 1]

    return None


def build(c):
    key, name, basefile, level, hmin, hmax, dmin, dmax, hit, resists, specials = c
    base = open(os.path.join(SCRIPTS, basefile)).read()
    var = "elite_dna_" + key

    keep = ["objectName", "socialGroup", "faction", "mobType", "meatType", "meatAmount", "hideType", "hideAmount",
            "boneType", "boneAmount", "milk", "diet", "templates", "hues", "controlDeviceTemplate", "scale"]

    lines = ["%s = Creature:new {" % var, '\tcustomName = "%s",' % name]

    for k in keep:
        v = field(base, k)
        if v is not None:
            lines.append("\t%s = %s," % (k, v))

    lines += [
        "\tlevel = %d," % level,
        "\tchanceHit = %.2f," % hit,
        "\tdamageMin = %d," % dmin,
        "\tdamageMax = %d," % dmax,
        "\tbaseXp = %d," % (level * 250),
        "\tbaseHAM = %d," % hmin,
        "\tbaseHAMmax = %d," % hmax,
        "\tarmor = 2,",
        "\tresists = {%s}," % ",".join(str(r) for r in resists),
        "\ttamingChance = 0,",
        "\tferocity = 20,",
        "\tpvpBitmask = AGGRESSIVE + ATTACKABLE + ENEMY,",
        "\tcreatureBitmask = KILLER,",
        "\toptionsBitmask = AIENABLED,",
    ]

    loot = block(base, "lootGroups")
    lines.append("\tlootGroups = %s," % (loot if loot else "{}"))

    lines += [
        '\tprimaryWeapon = "unarmed",',
        '\tsecondaryWeapon = "none",',
        '\tconversationTemplate = "",',
        "\t-- The first two primary attacks become the specials of DNA sampled from this creature.",
        "\tprimaryAttacks = { %s }," % ", ".join('{"%s",""}' % s for s in specials),
        "\tsecondaryAttacks = { }",
        "}",
        "",
        'CreatureTemplates:addCreatureTemplate(%s, "%s")' % (var, var),
        "",
    ]

    header = "-- Generated by tools/elite_dna_creatures.py (elite DNA creature, built from %s).\n\n" % basefile
    open(os.path.join(OUT, var + ".lua"), "w").write(header + "\n".join(lines))

    return var


def main():
    os.makedirs(OUT, exist_ok=True)
    names = [build(c) for c in CREATURES]

    with open(os.path.join(OUT, "serverobjects.lua"), "w") as f:
        f.write("-- Generated by tools/elite_dna_creatures.py\n\n")
        for n in names:
            f.write('includeFile("../custom_scripts/mobile/elite_dna/%s.lua")\n' % n)

    print("wrote %d elite DNA creatures to %s" % (len(names), OUT))


if __name__ == "__main__":
    main()
