#!/usr/bin/env python3
"""Grey Jedi skill box layout (combat_jedi_* and force_rank_gray_*) in datatables/skill/skills.iff.

  grey_jedi_layout.py apply <skills.iff>    rewrite the previous layout into the current one (refuses if it is not the previous one)
  grey_jedi_layout.py verify <file>         check a skills.iff, or the skills.iff inside a .tre, has the current layout

The current layout (revamp of 2026-12-10, tiers 1 and 2; the Force Ranking is untouched):
  - tier 1 is a complete starter kit in either order. Force Speed comes with the first box; Light Side is the blade
    (area attack at Light I, gen 1 sabers at Light II, self heals, Saber Throw, Force Armor); Dark Side is the Force
    striker (Force Throw at Dark I, Mind Blast, Knockdown, the lightning bolt at Dark IV). No dead boxes.
  - the saber generations are on a ramp: gen 1 at Light II, gen 2 at the Initiate, gen 3 at Jensaarai II and gen 4 at
    Jensaarai IV; the Master keeps its signature moves and the Master saber schematic
  - Dark Side Techniques climb cone > blast > bolt > wide cone; Mystic keeps the buffs; Light Side Techniques the healing
  - no ability is granted by two Grey Jedi boxes
  - Light and Dark Side give the same defenses, toughness, Force pool and combat level, and the Initiate's defense
    bonuses are spread over the eight branch boxes
Every ability, schematic and skill mod of the previous layout is still there: only where it arrives changed (the apply
step checks that). Existing characters get the new abilities and lose the moved ones at login (GreyJedi::syncAbilities);
their skill box mods are corrected by SkillModManager::verifySkillBoxSkillMods.
"""
import os
import sys
from collections import Counter, OrderedDict

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import skills_table as ST

E = "combat_jedi_elder_"
NOV, INI = "combat_jedi_novice", "combat_jedi_master"
ENOV, EMAS = E + "novice", E + "master"
L = ["combat_jedi_light_0%d" % i for i in range(1, 5)]
D = ["combat_jedi_dark_0%d" % i for i in range(1, 5)]
MY = [E + "lightning_0%d" % i for i in range(1, 5)]
DS = [E + "mental_0%d" % i for i in range(1, 5)]
LS = [E + "debuff_0%d" % i for i in range(1, 5)]
JE = [E + "push_0%d" % i for i in range(1, 5)]
REVAMPED = [NOV] + L + D + [INI, ENOV] + MY + DS + LS + JE + [EMAS]
FORMS = ("onehandlightsaber", "twohandlightsaber", "polearmlightsaber")


def is_grey(name):
    return name.startswith("combat_jedi") or name.startswith("force_rank_gray")


def split(text):
    return [c for c in text.split(",") if c]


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
        self.cmds = {n: split(self.rows[n]["COMMANDS"]) for n in self.path}
        self.sch = {n: split(self.rows[n]["SCHEMATICS_GRANTED"]) for n in self.path}
        self.mods = {n: get_mods(self.rows[n]) for n in self.path}

    # The previous layout still has Force Throw 1 in Dark Side IV and Force Speed 1 in Mystic I.
    def is_previous(self):
        return "forceThrow1" in self.cmds[D[3]] and "forceSpeed1" in self.cmds[MY[0]]

    def mv(self, cmd, src, dst, kind="c"):
        store = self.cmds if kind == "c" else self.sch
        store[src].remove(cmd)
        store[dst].append(cmd)

    def setmod(self, box, key, val):
        if val:
            self.mods[box][key] = val
        else:
            self.mods[box].pop(key, None)

    def mvmod(self, key, src, dst):
        self.setmod(dst, key, self.mods[dst].get(key, 0) + self.mods[src][key])
        self.setmod(src, key, 0)

    def apply(self):
        # ---- tier 1 ----
        self.mv("forceSpeed1", MY[0], NOV)
        # Light Side: blade and mend
        self.mv("saberPolearmSpinAttack1", JE[0], L[0])
        self.mv("healMindSelf1", LS[0], L[2])
        self.mv("saberThrow1", INI, L[3])
        self.mv("forceArmor1", MY[1], L[3])
        for c in ["cert_onehandlightsaber_gen1", "cert_polearmlightsaber_gen1", "cert_twohandlightsaber_gen1",
                  "cert_onehandlightsaber", "cert_twohandlightsaber", "cert_polearmlightsaber"]:
            self.mv(c, ENOV, L[1])
        self.mv("craftSaberNovice", ENOV, L[1], "s")
        # Dark Side: Force striker
        self.mv("forceThrow1", D[3], D[0])
        self.cmds[D[0]].remove("animalScare")
        self.cmds[MY[0]].append("animalScare")
        self.mv("mindBlast1", DS[0], D[1])
        self.mv("forceWeaken1", D[1], DS[0])
        self.cmds[D[2]].remove("animalCalm")
        self.cmds[MY[1]].append("animalCalm")
        self.mv("forceKnockdown1", DS[1], D[2])
        self.mv("forceFeedback1", MY[0], D[2])
        self.mv("forceLightningSingle1", DS[1], D[3])
        self.mvmod("forcethrow_accuracy", D[3], D[0])
        self.mvmod("mindblast_accuracy", DS[0], D[1])
        self.mvmod("forceweaken_accuracy", D[1], DS[0])
        self.mvmod("forceknockdown_accuracy", D[3], D[2])
        self.mvmod("forcelightning_accuracy", DS[1], D[3])
        self.mvmod("private_force_lightning_single_power", DS[1], D[3])
        # Initiate: next saber generation
        for c in ["cert_onehandlightsaber_gen2", "cert_polearmlightsaber_gen2", "cert_twohandlightsaber_gen2"]:
            self.mv(c, JE[2], INI)
        for c in ["craftSaberPoleArm2", "craftSaberTwoHand2", "craftSaberOneHand2"]:
            self.mv(c, JE[2], INI, "s")
        # defenses mirrored across the branches
        for i, (k, light, dark) in enumerate([("melee_defense", 25, 25), ("ranged_defense", 20, 20),
                                               ("force_defense", 25, 25), ("jedi_state_defense", 17, 18)]):
            self.setmod(L[i], k, light)
            self.setmod(D[i], k, dark)
        # ... and the Initiate's own defense bonuses spread over the eight branch boxes
        for k, per_box in [("melee_defense", [3] * 8), ("ranged_defense", [2] * 8), ("force_defense", [3] * 8),
                           ("jedi_state_defense", [2, 2, 2, 2, 2, 2, 2, 1]), ("jedi_toughness", [1] * 8)]:
            for box, v in zip(L + D, per_box):
                self.mods[box][k] = self.mods[box].get(k, 0) + v
                self.mods[INI][k] -= v
                if self.mods[INI][k] == 0:
                    del self.mods[INI][k]
        # Force pool, regen and combat level evened out between the branches
        for box, f, rg, df in zip(L + D, [550, 550, 550, 575] * 2, [6, 6, 6, 7] * 2, [425, 425, 450, 450] * 2):
            self.mods[box]["jedi_force_power_max"] = f
            self.mods[box]["jedi_force_power_regen"] = rg
            self.mods[box]["private_jedi_difficulty"] = df
        # saber accuracy and speed arrive with Light I-IV instead of all at the Gray Jedi Novice
        for box in L:
            for form in FORMS:
                for suf in ("_accuracy", "_speed"):
                    self.mods[box][form + suf] = self.mods[box].get(form + suf, 0) + 5
        for form in FORMS:
            for suf in ("_accuracy", "_speed"):
                self.mods[ENOV][form + suf] -= 20
        # ---- tier 2 ----
        self.mv("forceLightningCone1", DS[2], DS[0])
        self.mv("mindBlast2", DS[2], DS[1])
        self.mv("forceLightningSingle2", DS[3], DS[2])
        self.mv("forceKnockdown2", DS[3], DS[2])
        self.mv("forceLightningCone2", EMAS, DS[3])
        for c in ["cert_onehandlightsaber_gen3", "cert_polearmlightsaber_gen3", "cert_twohandlightsaber_gen3"]:
            self.mv(c, JE[3], JE[1])
        for c in ["craftSaberPoleArm3", "craftSaberTwoHand3", "craftSaberOneHand3"]:
            self.mv(c, JE[3], JE[1], "s")
        for c in ["cert_onehandlightsaber_gen4", "cert_polearmlightsaber_gen4", "cert_twohandlightsaber_gen4"]:
            self.mv(c, EMAS, JE[3])

    def write_back(self):
        for n in self.path:
            self.rows[n]["COMMANDS"] = ",".join(self.cmds[n])
            self.rows[n]["SCHEMATICS_GRANTED"] = ",".join(self.sch[n])
            self.rows[n]["SKILL_MODS"] = ",".join("%s=%d" % kv for kv in self.mods[n].items())
        self.table.rows = [[self.rows[r[0]][c] for c in self.table.cols] for r in self.table.rows]
        return self.table.serialize()

    def problems(self):
        out = []
        every = [c.lower() for n in self.path for c in self.cmds[n]]
        dups = sorted(c for c, k in Counter(every).items() if k > 1)
        if dups:
            out.append("abilities granted by more than one Grey Jedi box: %s" % dups)
        # where the revamp puts the abilities that make each stage playable
        expect = {
            NOV: ["forceSpeed1", "healHealthSelf1", "saber1hHit1"],
            L[0]: ["saber1hComboHit1", "saberPolearmSpinAttack1"],
            L[1]: ["cert_onehandlightsaber_gen1", "cert_twohandlightsaber_gen1", "cert_polearmlightsaber_gen1", "melee_damage_mitigation_1"],
            L[2]: ["healActionSelf1", "healMindSelf1"],
            L[3]: ["saberSlash2", "saberThrow1", "forceArmor1"],
            D[0]: ["forceThrow1"],
            D[1]: ["mindBlast1", "ranged_damage_mitigation_1"],
            D[2]: ["forceKnockdown1", "forceFeedback1"],
            D[3]: ["forceLightningSingle1"],
            INI: ["cert_onehandlightsaber_gen2", "cert_twohandlightsaber_gen2", "cert_polearmlightsaber_gen2"],
            DS[0]: ["forceLightningCone1", "forceWeaken1"],
            DS[1]: ["mindBlast2"],
            DS[2]: ["forceLightningSingle2"],
            DS[3]: ["forceLightningCone2"],
            JE[1]: ["cert_onehandlightsaber_gen3", "cert_twohandlightsaber_gen3", "cert_polearmlightsaber_gen3"],
            JE[3]: ["cert_onehandlightsaber_gen4", "cert_twohandlightsaber_gen4", "cert_polearmlightsaber_gen4"],
        }
        for box, cmds in expect.items():
            missing = [c for c in cmds if c not in self.cmds[box]]
            if missing:
                out.append("%s is missing %s" % (box, missing))
        for box, groups in {L[1]: ["craftSaberNovice"], INI: ["craftSaberOneHand2", "craftSaberTwoHand2", "craftSaberPoleArm2"],
                            JE[1]: ["craftSaberOneHand3", "craftSaberTwoHand3", "craftSaberPoleArm3"], EMAS: ["craftSaberMaster"]}.items():
            missing = [g for g in groups if g not in self.sch[box]]
            if missing:
                out.append("%s is missing schematics %s" % (box, missing))
        for box in REVAMPED:
            if not self.cmds[box] and not self.sch[box]:
                out.append("%s grants nothing (every box in the first two stages must)" % box)
        # Light and Dark Side stay even: either order gives the same survivability
        for i in range(4):
            for k in ("jedi_toughness", "jedi_force_power_max", "jedi_force_power_regen", "private_jedi_difficulty", "melee_defense",
                      "ranged_defense", "force_defense", "jedi_state_defense"):
                a, b = self.mods[L[i]].get(k, 0), self.mods[D[i]].get(k, 0)
                if a != b:
                    out.append("Light/Dark Side 0%d %s differ (%d/%d)" % (i + 1, k, a, b))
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

    if not layout.is_previous():
        sys.exit("%s does not have the previous Grey Jedi layout; nothing changed" % path)
    before_cmds = Counter(c.lower() for n in layout.path for c in layout.cmds[n])
    before_sch = Counter(c.lower() for n in layout.path for c in layout.sch[n])
    before_mods = total(layout.mods)
    layout.apply()
    assert total(layout.mods) == before_mods, "skill mod totals changed"
    assert Counter(c.lower() for n in layout.path for c in layout.cmds[n]) == before_cmds, "an ability was lost or added"
    assert Counter(c.lower() for n in layout.path for c in layout.sch[n]) == before_sch, "a schematic was lost or added"
    assert all(v >= 0 for n in layout.path for v in layout.mods[n].values()), "a mod went negative"
    data = layout.write_back()
    problems = Layout(ST.Table(data)).problems()
    assert not problems, problems
    open(path, "wb").write(data)
    print("%s: Grey Jedi layout applied" % path)


if __name__ == "__main__":
    main()
