#!/usr/bin/env python3
"""Rewrites the ATTRIBUTES list and adds a SPECIES BONUSES section to every character creation species description
(string/en/player_species.stf), so both always match what the species really gets:

  ATTRIBUTES       the species' starting stat bonuses, from TRE_src/holocron/datatables/creation/racial_mods.iff
  SPECIES BONUSES  the skill mods of its species_* skill, from TRE_src/holocron/datatables/skill/skills.iff, named
                   with the client's own skill mod names (string/en/stat_n.stf)

Run it again after changing any species bonus or racial mod; both sections are regenerated, never duplicated.

  species_descriptions.py build [client_dir]   write TRE_src/holocron3/string/en/player_species.stf, then rebuild
                                                TRE/pending/holocron3.tre (holocron3 is the highest priority archive
                                                for both the server and the client)
"""
import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import crafters_guild as G
import skills_table as ST
import tre_tool as T

STF = "string/en/player_species.stf"
HEADER = "\n\n  SPECIES BONUSES\n\n"
ATTRIBUTES = "ATTRIBUTES"
STAT_NAMES = ["Health", "Strength", "Constitution", "Action", "Quickness", "Stamina", "Mind", "Focus", "Willpower"]
LINE = "\\>024%s: \\>128%s\\>000"


def stf_entries(data):
    """key -> text for a .stf file."""
    p = 9
    n = struct.unpack_from("<I", data, p)[0]
    p += 4
    values = {}
    for _ in range(n):
        i, _crc, length = struct.unpack_from("<III", data, p)
        p += 12
        values[i] = data[p:p + length * 2].decode("utf-16-le")
        p += length * 2
    out = {}
    for _ in range(n):
        i, length = struct.unpack_from("<II", data, p)
        p += 8
        out[data[p:p + length].decode()] = values[i]
        p += length
    return out


def bonus_section(mods, names):
    lines = []
    innate = []
    for pair in mods.split(","):
        if "=" not in pair:
            continue
        mod, value = pair.split("=")
        name = names.get(mod)
        if name is None:
            sys.exit("no display name for skill mod %s in stat_n.stf" % mod)
        if mod.startswith("private_innate_"):
            innate.append(name.strip())
        else:
            lines.append(LINE % (name.strip(), "+" + value))
    lines += [LINE % ("Innate Ability", name) for name in innate]
    return HEADER + "\n".join(lines)


def attribute_section(racial_row):
    return "\n\n  " + ATTRIBUTES + "\n\n" + "\n".join(
        LINE % (name, "+%d" % value) for name, value in zip(STAT_NAMES, racial_row[2:11]))


def main():
    if len(sys.argv) not in (2, 3) or sys.argv[1] != "build":
        print(__doc__)
        sys.exit(2)
    client_dir = sys.argv[2] if len(sys.argv) == 3 else G.DEFAULT_CLIENT

    base = G.client_effective(client_dir, STF)
    names = stf_entries(G.client_effective(client_dir, "string/en/stat_n.stf"))
    descriptions = stf_entries(base)

    table = ST.Table(open(os.path.join(G.SRC, "datatables/skill/skills.iff"), "rb").read())
    mods_col = table.index("SKILL_MODS")
    racial = {r[0]: r for r in ST.Table(open(os.path.join(G.SRC, "datatables/creation/racial_mods.iff"), "rb").read()).rows}

    entries = {}
    for row in table.rows:
        if not row[0].startswith("species_"):
            continue
        key = "desc_" + row[0][len("species_"):]
        text = descriptions.get(key)
        if text is None:
            print("skip %s: no %s in the client's %s" % (row[0], key, STF))
            continue
        species = row[0][len("species_"):]
        racial_row = racial.get(species + "_male")
        if racial_row is None:
            sys.exit("no racial_mods row for %s_male" % species)
        cut = text.find(ATTRIBUTES)
        if cut < 0:
            sys.exit("%s has no %s block to replace" % (key, ATTRIBUTES))
        lore = text[:cut].rstrip()
        entries[key] = lore + attribute_section(racial_row) + bonus_section(row[mods_col], names)

    G.write(os.path.join(G.STAGE, STF), G.stf_with(base, entries))
    print("wrote %s (%d species descriptions)" % (STF, len(entries)))

    n, size = T.build_tre(T.collect_from_dir(G.STAGE), G.OUT_TRE)
    print("wrote %s: %d records, %d bytes" % (G.OUT_TRE, n, size))


if __name__ == "__main__":
    main()
