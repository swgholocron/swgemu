#!/usr/bin/env python3
"""Grey Jedi skill box layout (combat_jedi_* and force_rank_gray_*) in datatables/skill/skills.iff.

  grey_jedi_layout.py apply <skills.iff>    rewrite the old layout into the new one (refuses if it is not the old one)
  grey_jedi_layout.py verify <file>         check a skills.iff, or the skills.iff inside a .tre, has the new layout

The new layout:
  - no ability is granted by two Grey Jedi boxes (forceThrow1, healHealthSelf1, stopBleeding, forceArmor2 and a
    repeated healActionWoundOther2 were removed)
  - Saber Throw is learned 1 > 2 > 3; the 2h and polearm basic attacks come with their certifications; the saber
    attacks are spread over Jensaarai I-III
  - new Grey Jedi survive longer: self heal and a little saber block at Gray Force Sensitive, Light and Dark Side
    give the same jedi_toughness, damage mitigation 1 in Light Side II / Dark Side II
  - all lightsaber accuracy/speed is in Jensaarai, saber crafting mods in Mystic
Skill mod totals over the whole path are unchanged. Existing characters get the new abilities and lose the moved ones
at login (GreyJedi::syncAbilities); their skill box mods are corrected by SkillModManager::verifySkillBoxSkillMods.
"""
import os
import sys
from collections import Counter, OrderedDict

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import skills_table as ST

E = "combat_jedi_elder_"
TIERS = ["01", "02", "03", "04"]


def is_grey(name):
    return name.startswith("combat_jedi") or name.startswith("force_rank_gray")


def get_cmds(row):
    return [c for c in row["COMMANDS"].split(",") if c]


def get_mods(row):
    out = OrderedDict()
    for p in row["SKILL_MODS"].split(","):
        if "=" in p:
            k, v = p.split("=")
            out[k] = out.get(k, 0) + int(v)
    return out


class Layout:
    def __init__(self, table):
        self.table = table
        self.rows = {r[0]: dict(zip(table.cols, r)) for r in table.rows}
        self.path = [n for n in self.rows if is_grey(n)]
        self.cmds = {n: get_cmds(self.rows[n]) for n in self.path}
        self.mods = {n: get_mods(self.rows[n]) for n in self.path}

    def is_old(self):
        return "forceThrow1" in self.cmds[E + "mental_01"] and "saberThrow2" in self.cmds["combat_jedi_master"]

    def remove(self, box, cmd):
        self.cmds[box].remove(cmd)

    def move(self, cmd, src, dst):
        self.cmds[src].remove(cmd)
        self.cmds[dst].append(cmd)

    def rename(self, box, old, new):
        self.cmds[box][self.cmds[box].index(old)] = new

    def shift_mod(self, key, value, src, dst):
        self.mods[src][key] -= value
        if self.mods[src][key] == 0:
            del self.mods[src][key]
        self.mods[dst][key] = self.mods[dst].get(key, 0) + value

    def apply(self):
        # Duplicates: keep the copy in the box a player reaches first, or the one that fits the tree.
        self.remove(E + "mental_01", "forceThrow1")           # Dark Side IV
        self.remove(E + "debuff_01", "healHealthSelf1")       # Light Side III (moved to the novice below)
        self.remove(E + "push_01", "stopBleeding")            # Light Side Techniques I
        self.remove(E + "master", "forceArmor2")              # Mystic IV
        self.remove(E + "debuff_03", "healActionWoundOther2")  # listed twice in the box

        self.rename(E + "debuff_01", "HealMindWoundOther1", "healMindWoundOther1")
        self.rename(E + "debuff_02", "HealAllOther1", "healAllOther1")

        self.move("forceThrow2", E + "mental_03", E + "mental_01")
        self.move("saberThrow1", E + "push_03", "combat_jedi_master")
        self.move("saberThrow2", "combat_jedi_master", E + "push_03")
        self.move("saber2hHit1", E + "push_02", E + "novice")
        self.move("saberPolearmHit1", E + "push_02", E + "novice")
        for c in ["saber1hHeadHit1", "saber2hBodyHit1", "saber2hSweep1", "saberPolearmLegHit1", "saberPolearmSpinAttack1"]:
            self.move(c, E + "push_02", E + "push_01")
        for c in ["saber1hHit2", "saber1hHeadHit2", "saber2hHit2", "saber2hBodyHit2", "saberPolearmHit2", "saberPolearmLegHit2"]:
            self.move(c, E + "push_03", E + "push_02")

        # Survival for new Grey Jedi.
        self.move("healHealthSelf1", "combat_jedi_light_03", "combat_jedi_novice")
        self.move("healActionSelf1", E + "debuff_01", "combat_jedi_light_03")
        self.move("melee_damage_mitigation_1", E + "novice", "combat_jedi_light_02")
        self.move("ranged_damage_mitigation_1", E + "novice", "combat_jedi_dark_02")
        self.shift_mod("saber_block", 5, E + "novice", "combat_jedi_novice")
        for t in TIERS:
            self.shift_mod("jedi_toughness", 4, "combat_jedi_light_" + t, "combat_jedi_dark_" + t)

        # Lightsaber mods into the lightsaber tree (Jensaarai), saber crafting mods into Mystic.
        for t in TIERS:
            push = E + "push_" + t
            for branch, form in [("lightning", "onehandlightsaber"), ("mental", "twohandlightsaber"), ("debuff", "polearmlightsaber")]:
                for key in [form + "_accuracy", form + "_speed", "private_" + form + "_combat_difficulty"]:
                    self.shift_mod(key, self.mods[E + branch + "_" + t][key], E + branch + "_" + t, push)
            for key in ["jedi_saber_assembly", "jedi_saber_experimentation"]:
                self.shift_mod(key, self.mods[push][key], push, E + "lightning_" + t)

    def write_back(self):
        for n in self.path:
            self.rows[n]["COMMANDS"] = ",".join(self.cmds[n])
            self.rows[n]["SKILL_MODS"] = ",".join("%s=%d" % kv for kv in self.mods[n].items())
        self.table.rows = [[self.rows[r[0]][c] for c in self.table.cols] for r in self.table.rows]
        return self.table.serialize()

    def problems(self):
        out = []
        every = [c.lower() for n in self.path for c in self.cmds[n]]
        dups = sorted(c for c, k in Counter(every).items() if k > 1)
        if dups:
            out.append("abilities granted by more than one Grey Jedi box: %s" % dups)
        expect = {
            "combat_jedi_novice": ["healHealthSelf1"],
            "combat_jedi_master": ["saberThrow1"],
            "combat_jedi_light_02": ["melee_damage_mitigation_1"],
            "combat_jedi_dark_02": ["ranged_damage_mitigation_1"],
            E + "novice": ["saber2hHit1", "saberPolearmHit1"],
            E + "mental_01": ["forceThrow2"],
            E + "push_03": ["saberThrow2"],
        }
        for box, cmds in expect.items():
            missing = [c for c in cmds if c not in self.cmds[box]]
            if missing:
                out.append("%s is missing %s" % (box, missing))
        for t in TIERS:
            light = self.mods["combat_jedi_light_" + t].get("jedi_toughness", 0)
            dark = self.mods["combat_jedi_dark_" + t].get("jedi_toughness", 0)
            if light != dark:
                out.append("Light/Dark Side %s jedi_toughness differ (%d/%d)" % (t, light, dark))
        for n in self.path:
            if ",," in self.rows[n]["SKILL_MODS"] or self.rows[n]["COMMANDS"].endswith(","):
                out.append("%s has an empty entry" % n)
        return out


def total(mods):
    c = Counter()
    for m in mods.values():
        c.update(m)
    return c


def load(path):
    if path.endswith(".tre"):
        import tre_tool as T
        import tempfile
        for r in T.open_tre(path):
            if r.name == "datatables/skill/skills.iff":
                with tempfile.TemporaryDirectory() as d:
                    tmp = os.path.join(d, "skills.iff")
                    T.extract(path, r, tmp)
                    return open(tmp, "rb").read()
        sys.exit("%s has no datatables/skill/skills.iff" % path)
    return open(path, "rb").read()


def main():
    if len(sys.argv) != 3 or sys.argv[1] not in ("apply", "verify"):
        print(__doc__)
        sys.exit(2)
    cmd, path = sys.argv[1], sys.argv[2]
    layout = Layout(ST.Table(load(path)))

    if cmd == "verify":
        problems = layout.problems()
        for p in problems:
            print("%s: %s" % (path, p))
        print("%s: Grey Jedi layout %s" % (path, "BAD" if problems else "ok"))
        sys.exit(1 if problems else 0)

    if not layout.is_old():
        sys.exit("%s does not have the old Grey Jedi layout; nothing changed" % path)
    before_cmds = set(c.lower() for n in layout.path for c in layout.cmds[n])
    before_mods = total(layout.mods)
    layout.apply()
    assert total(layout.mods) == before_mods, "skill mod totals changed"
    assert set(c.lower() for n in layout.path for c in layout.cmds[n]) == before_cmds, "an ability was lost or added"
    data = layout.write_back()
    problems = Layout(ST.Table(data)).problems()
    assert not problems, problems
    open(path, "wb").write(data)
    print("%s: Grey Jedi layout applied" % path)


if __name__ == "__main__":
    main()
