#!/usr/bin/env python3
"""Keeps the stat migration limits (datatables/creation/attribute_limits.iff) in line with the starting stats.

A character starts with profession_mods + racial_mods. If any of those starting stats is below its species minimum or
above its species maximum, the stat migration window can't produce a valid layout and the player is stuck. That
happens whenever a species' racial mods change (or a species is added) without its limits being updated.

  attribute_limits.py verify   check the tables the server and client will load next (TRE/pending/ archives first,
                               then the installed ones, in search order); exit 1 if any species/profession start is
                               outside its limits or its total doesn't match
  attribute_limits.py fix      widen each species' min/max just enough to hold every profession's start (limits are
                               never narrowed, so no existing character ends up outside them), write the table to
                               TRE_src/holocron and TRE_src/holocron3, then rebuild TRE/pending/holocron3.tre
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import crafters_guild as G
import skills_table as ST
import tre_tool as T

LIMITS = "datatables/creation/attribute_limits.iff"
RACIAL = "datatables/creation/racial_mods.iff"
PROFESSION = "datatables/creation/profession_mods.iff"
STATS = ["health", "strength", "constitution", "action", "quickness", "stamina", "mind", "focus", "willpower"]

# What the server will load next, highest priority first (config.lua TreFiles order, pending archives replacing
# the installed ones they will be deployed over).
SEARCH = ["TRE/pending/holocron3.tre", "TRE/holocron3.tre", "TRE/pending/holocron_server.tre", "TRE/holocron.tre",
          "TRE/species.tre"]


def from_archives(name):
    for tre in SEARCH:
        path = os.path.join(G.ROOT, tre)
        if not os.path.exists(path):
            continue
        for r in T.open_tre(path):
            if r.name == name:
                tmp = os.path.join(G.ROOT, "TRE", ".tmp_attribute_limits")
                T.extract(path, r, tmp)
                data = open(tmp, "rb").read()
                os.remove(tmp)
                return data, tre
    sys.exit("%s not found in %s" % (name, ", ".join(SEARCH)))


def starts(racial, profession):
    """species template -> list of (profession, starting stats)"""
    out = {}
    for r in racial.rows:
        out[r[0]] = [(p[0], [a + b for a, b in zip(p[1:10], r[2:11])]) for p in profession.rows]
    return out


def problems(limits, racial, profession):
    found = []
    species_starts = starts(racial, profession)
    for row in limits.rows:
        if row[0] not in species_starts:
            continue
        mins, maxs, total = row[2:20:2], row[3:20:2], row[20]
        for prof, stats in species_starts[row[0]]:
            if sum(stats) != total:
                found.append("%s %s: starting total %d, limit total %d" % (row[0], prof, sum(stats), total))
            for i, name in enumerate(STATS):
                if not mins[i] <= stats[i] <= maxs[i]:
                    found.append("%s %s: %s starts at %d, limits %d-%d" % (row[0], prof, name, stats[i], mins[i], maxs[i]))
    return found


def verify():
    tables = {}
    for name in (LIMITS, RACIAL, PROFESSION):
        data, src = from_archives(name)
        tables[name] = ST.Table(data)
    found = problems(tables[LIMITS], tables[RACIAL], tables[PROFESSION])
    for line in found:
        print("BAD  " + line)
    if found:
        print("stat migration limits: %d problem(s); run tools/attribute_limits.py fix" % len(found))
        return 1
    print("ok   stat migration limits hold every species/profession starting layout")
    return 0


def fix():
    src = lambda name: os.path.join(G.SRC, name)
    limits = ST.Table(open(src(LIMITS), "rb").read())
    racial = ST.Table(open(src(RACIAL), "rb").read())
    profession = ST.Table(open(src(PROFESSION), "rb").read())
    species_starts = starts(racial, profession)

    changed = 0
    for row in limits.rows:
        if row[0] not in species_starts:
            continue
        for i, name in enumerate(STATS):
            values = [stats[i] for _, stats in species_starts[row[0]]]
            lo, hi = min(values), max(values)
            if lo < row[2 + 2 * i] or hi > row[3 + 2 * i]:
                print("%-18s %-12s %4d-%-4d -> %4d-%-4d" % (row[0], name, row[2 + 2 * i], row[3 + 2 * i],
                                                         min(lo, row[2 + 2 * i]), max(hi, row[3 + 2 * i])))
                row[2 + 2 * i] = min(lo, row[2 + 2 * i])
                row[3 + 2 * i] = max(hi, row[3 + 2 * i])
                changed += 1

    left = problems(limits, racial, profession)
    if left:
        for line in left:
            print("BAD  " + line)
        sys.exit("limits still wrong after widening (a total mismatch needs a hand fix)")

    data = limits.serialize()
    G.write(src(LIMITS), data)
    G.write(os.path.join(G.STAGE, LIMITS), data)
    print("widened %d stat range(s); wrote %s and %s" % (changed, src(LIMITS), os.path.join(G.STAGE, LIMITS)))

    n, size = T.build_tre(T.collect_from_dir(G.STAGE), G.OUT_TRE)
    print("wrote %s: %d records, %d bytes" % (G.OUT_TRE, n, size))


if __name__ == "__main__":
    if len(sys.argv) == 2 and sys.argv[1] == "verify":
        sys.exit(verify())
    if len(sys.argv) == 2 and sys.argv[1] == "fix":
        fix()
        sys.exit(0)
    print(__doc__)
    sys.exit(2)
