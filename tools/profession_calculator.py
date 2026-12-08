#!/usr/bin/env python3
"""Builds the data for the website's profession calculator (professions.html in the project-holocron-website repo).

Everything comes from the same files core3 loads, in the same order (first archive holding a file wins):
  datatables/skill/skills.iff              professions, boxes, points, prerequisites, mods, commands, schematic groups
  datatables/crafting/schematic_group.iff  schematic group -> draft schematics
  string/en/skl_n, skl_d, skl_t, stat_n, cmd_n, exp_n
  MMOCoreORB/bin/scripts/object/draft_schematic/**.lua   customObjectName of each schematic

  profession_calculator.py build <professions.html> [--holocron-dir DIR]

--holocron-dir reads holocron3/holocron/holocron2.tre from DIR instead of TRE/ (for building from copies of the
Live server's archives). The data is written between the PROFCALC_DATA markers in the page.
"""
import argparse
import datetime
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build_client_tre as B
import skills_table as T
import tre_tool

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SCRIPTS = os.path.join(ROOT, "MMOCoreORB", "bin", "scripts")
POINT_LIMIT = 250

# Shown as groups in the calculator, in this order. A profession goes in the first group whose test matches.
GROUPS = [
    ("Gray Jedi", lambda n: n.startswith("combat_jedi") or n == "force_rank_gray"),
    ("Crafting Guild", lambda n: n.startswith("crafting_guild_")),
    ("Combat", lambda n: n.startswith("combat_")),
    ("Crafting", lambda n: n.startswith("crafting_")),
    ("Outdoors", lambda n: n.startswith("outdoors_")),
    ("Medical", lambda n: n.startswith("science_")),
    ("Social", lambda n: n.startswith("social_")),
    ("Pilot", lambda n: n.startswith("pilot_")),
    ("Force Sensitive", lambda n: n.startswith("force_sensitive_")),
    ("Village Jedi", lambda n: n.startswith("force_")),
]
GROUP_ORDER = ["Combat", "Crafting", "Outdoors", "Medical", "Social", "Pilot", "Force Sensitive", "Village Jedi",
               "Gray Jedi", "Crafting Guild"]

GROUP_NOTES = {
    "Force Sensitive": "Needs the Force Sensitive unlock in game. Every box costs 0 skill points.",
    "Village Jedi": "Needs the Jedi unlock in game.",
    "Gray Jedi": "Needs the Gray Jedi unlock in game. Novice costs all 250 points and can't be combined with "
                 "Jack of All Trades.",
    "Crafting Guild": "Novice Jack of All Trades is first taught after the Tradesmaster sees Master Merchant. "
                      "It costs all 250 points and can't be combined with Gray Jedi.",
    "Pilot": "Pick one pilot faction; the three exclude each other.",
}

ROMAN = re.compile(r"\s+(I|II|III|IV|V|VI|VII|VIII|IX|X)$")


def column_name(first_box):
    """In-game column heading from its first box: "Engineering I: Tinkering" -> "Engineering"."""
    name = ROMAN.sub("", first_box.split(":")[0].strip())
    return re.sub(r"^(Intermediate|Basic)\s+", "", name)


def tre_order(holocron_dir):
    tre = os.path.join(ROOT, "TRE")
    hd = holocron_dir or tre
    mtg = sorted(f for f in os.listdir(tre) if f.startswith("mtg_") and f.endswith(".tre"))
    return ([os.path.join(hd, "holocron3.tre"), os.path.join(hd, "holocron.tre"), os.path.join(tre, "species.tre")]
            + [os.path.join(tre, f) for f in mtg] + [os.path.join(hd, "holocron2.tre")])


class Files:
    def __init__(self, archives):
        self.index = {}
        for path in archives:
            if os.path.exists(path):
                for r in tre_tool.open_tre(path):
                    self.index.setdefault(r.name, (path, r))

    def get(self, name):
        path, r = self.index[name]
        with open(path, "rb") as f:
            f.seek(r.file_offset)
            return tre_tool._uncompress_block(f, r.compression_type, r.compressed_size, r.uncompressed_size)

    def stf(self, table):
        return B.stf_map(self.get("string/en/%s.stf" % table))


def split(s):
    return [x for x in s.split(",") if x]


def schematic_name(iff):
    lua = os.path.join(SCRIPTS, iff[:-4] + ".lua")
    if os.path.exists(lua):
        m = re.search(r'customObjectName\s*=\s*"([^"]+)"', open(lua, encoding="latin1").read())
        if m:
            return m.group(1)
    base = os.path.basename(iff)[:-4]
    return " ".join(w.capitalize() for w in base.split("_"))


def schematic_category(iff):
    parts = iff.split("/")[2:-1]          # object/draft_schematic/<category>/.../x.iff
    return parts[0].replace("_", " ").title() if parts else "Other"


def build(files):
    table = T.Table(files.get("datatables/skill/skills.iff"))
    rows = {r[0]: dict(zip(table.cols, r)) for r in table.rows}
    order = [r[0] for r in table.rows]
    skl_n, skl_d, skl_t = files.stf("skl_n"), files.stf("skl_d"), files.stf("skl_t")
    stat_n, exp_n = files.stf("stat_n"), files.stf("exp_n")
    cmd_n = {k.lower(): v for k, v in files.stf("cmd_n").items()}

    children = {}
    for n in order:
        children.setdefault(rows[n]["PARENT"], []).append(n)

    def points(r):
        return 0 if r["NAME"].startswith("force_sensitive") else r["POINTS_REQUIRED"]   # Skill.h does the same

    profs, groups, skills = {}, {g: [] for g in GROUP_ORDER}, {}
    mods_used, cmds_used, xp_used, groups_used = set(), set(), set(), set()

    for pname in order:
        p = rows[pname]
        if not p["IS_PROFESSION"] or p["GOD_ONLY"] or p["IS_HIDDEN"]:
            continue
        group = next((g for g, test in GROUPS if test(pname)), None)
        if group is None:
            continue

        # The profession's own boxes: its descendants down chains of branch boxes, stopping at nested professions.
        boxes, stack = [], list(children.get(pname, []))
        while stack:
            n = stack.pop(0)
            if rows[n]["IS_PROFESSION"]:
                continue
            boxes.append(n)
            stack[0:0] = children.get(n, [])
        if not boxes:
            continue

        novice = master = None
        branches, other = {}, []
        for n in boxes:
            if n == pname + "_novice":
                novice = n
            elif n == pname + "_master":
                master = n
            else:
                m = re.match(re.escape(pname) + r"_(.+)_(\d\d)$", n)
                if m:
                    branches.setdefault(m.group(1), []).append((int(m.group(2)), n))
                else:
                    other.append(n)
        assert not other, "%s has boxes outside the novice/branch/master layout: %s" % (pname, other)

        cols = []
        for key, tiers in branches.items():
            tiers.sort()
            first = skl_n.get(tiers[0][1], key.replace("_", " ").title())
            cols.append({"name": column_name(first), "skills": [n for _, n in tiers]})

        profs[pname] = {"name": skl_n.get(pname, pname), "desc": skl_d.get(pname, ""),
                        "novice": novice, "master": master, "cols": cols}
        groups[group].append(pname)

        for n in boxes:
            r = rows[n]
            mods = {}
            for m in split(r["SKILL_MODS"]):
                # Split at the first "=" and read the leading number, as Skill::parseSkillMods does
                # (stock combat_commando_heavyweapon_speed_01 is missing a comma between two mods).
                k, v = m.split("=", 1)
                if not k.startswith("private_"):
                    mods[k] = int(re.match(r"-?\d+", v).group())
                    mods_used.add(k)
            cmds = [c for c in split(r["COMMANDS"]) if not c.startswith("private_")]
            cmds_used.update(cmds)
            sch = split(r["SCHEMATICS_GRANTED"])
            groups_used.update(sch)
            if r["XP_TYPE"] and r["XP_COST"]:
                xp_used.add(r["XP_TYPE"])
            s = {"n": skl_n.get(n, n), "prof": pname, "p": points(r)}
            for key, val in (("d", skl_d.get(n, "")), ("t", skl_t.get(n, "") if r["IS_TITLE"] else ""),
                             ("req", split(r["SKILLS_REQUIRED"])), ("excl", split(r["PRECLUSION_SKILLS"])),
                             ("xp", [r["XP_TYPE"], r["XP_COST"]] if r["XP_TYPE"] and r["XP_COST"] else None),
                             ("cr", r["MONEY_REQUIRED"]), ("mods", mods), ("cmds", cmds), ("sch", sch),
                             ("rev", split(r["SCHEMATICS_REVOKED"]))):
                if val:
                    s[key] = val
            skills[n] = s

    # Prerequisites that point outside the included professions (god-only boxes) can't be learned here; drop them.
    for s in skills.values():
        if "req" in s:
            s["req"] = [x for x in s["req"] if x in skills]
            if not s["req"]:
                del s["req"]

    sg = T.Table(files.get("datatables/crafting/schematic_group.iff"))
    schem_groups, schem_index, schematics = {}, {}, []
    for gid, iff in sg.rows:
        if gid not in groups_used:
            continue
        if iff not in schem_index:
            schem_index[iff] = len(schematics)
            schematics.append([schematic_name(iff), schematic_category(iff)])
        schem_groups.setdefault(gid, []).append(schem_index[iff])

    def cmd_name(c):
        if c.lower() in cmd_n:
            return cmd_n[c.lower()]
        return re.sub(r"(?<=[a-z])(?=[A-Z0-9])", " ", c).replace("_", " ").title()

    return {
        "generated": datetime.date.today().isoformat(),
        "pointLimit": POINT_LIMIT,
        "groups": [{"name": g, "note": GROUP_NOTES.get(g, ""), "profs": groups[g]} for g in GROUP_ORDER if groups[g]],
        "profs": profs,
        "skills": skills,
        "modNames": {k: stat_n.get(k, k.replace("_", " ").title()) for k in sorted(mods_used)},
        "cmdNames": {c: cmd_name(c) for c in sorted(cmds_used)},
        "xpNames": {x: exp_n.get(x, x.replace("_", " ").title()) for x in sorted(xp_used)},
        "schematicGroups": schem_groups,
        "schematics": schematics,
    }


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    b = sub.add_parser("build")
    b.add_argument("page")
    b.add_argument("--holocron-dir")
    args = ap.parse_args()

    data = build(Files(tre_order(args.holocron_dir)))
    blob = json.dumps(data, separators=(",", ":"), ensure_ascii=False).replace("</", "<\\/")
    page = open(args.page, encoding="utf-8").read()
    start, end = "<!--PROFCALC_DATA-->", "<!--/PROFCALC_DATA-->"
    i, j = page.index(start) + len(start), page.index(end)
    page = page[:i] + '<script type="application/json" class="profcalc-data">' + blob + "</script>" + page[j:]
    open(args.page, "w", encoding="utf-8").write(page)
    print("%s: %d professions, %d skills, %d schematics, %d bytes of data" % (
        args.page, len(data["profs"]), len(data["skills"]), len(data["schematics"]), len(blob)))


if __name__ == "__main__":
    main()
